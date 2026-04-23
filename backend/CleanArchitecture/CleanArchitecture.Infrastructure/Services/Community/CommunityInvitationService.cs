using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Community;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Community;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Core.Interfaces;
using Microsoft.EntityFrameworkCore;


namespace CleanArchitecture.Infrastructure.Services.Community
{
    public class CommunityInvitationService : ICommunityInvitationService
    {
        private readonly ApplicationDbContext _dbContext;
        private readonly IUserContext _userContext;
        private readonly INotificationService _notificationService;

        public CommunityInvitationService(ApplicationDbContext dbContext, IUserContext userContext, INotificationService notificationService)
        {
            _dbContext = dbContext;
            _userContext = userContext;
            _notificationService = notificationService;
        }

        public async Task<Response<bool>> InviteUserAsync(Guid communityId, Guid invitedUserId, CommunityMemberRole role)
        {
            var currentUserId = _userContext.UserId;

            // Check if community exists
            var community = await _dbContext.Communities.FindAsync(communityId);
            if (community == null)
            {
                return new Response<bool>("Community not found.");
            }

            // Check if current user is admin/owner
            var inviterMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == currentUserId);

            if (inviterMember == null || (inviterMember.Role != CommunityMemberRole.Admin && inviterMember.Role != CommunityMemberRole.Owner))
            {
                return new Response<bool>("Unauthorized to invite members.");
            }

            // Check if already a member
            var existingMember = await _dbContext.CommunityMembers
                .AnyAsync(m => m.CommunityId == communityId && m.UserId == invitedUserId);

            if (existingMember)
            {
                return new Response<bool>("User is already a member of this community.");
            }

            // Check if already invited
            var existingInvitation = await _dbContext.CommunityInvitations
                .AnyAsync(i => i.CommunityId == communityId && i.InvitedUserId == invitedUserId && i.Status == InvitationStatus.Pending);

            if (existingInvitation)
            {
                return new Response<bool>("Invitation already sent.");
            }

            var invitation = new CommunityInvitation
            {
                Id = Guid.NewGuid(),
                CommunityId = communityId,
                InvitedUserId = invitedUserId,
                InvitedBy = currentUserId,
                Status = InvitationStatus.Pending,
                ExpiresAt = DateTime.UtcNow.AddDays(7)
            };

            await _dbContext.CommunityInvitations.AddAsync(invitation);
            await _dbContext.SaveChangesAsync();

            // Send Notification
            var inviter = await _dbContext.AppUsers.FindAsync(currentUserId);
            var inviterName = inviter != null ? $"{inviter.Name} {inviter.Surname}" : "Bir kullanıcı";

            await _notificationService.CreateNotificationAsync(
                userId: invitedUserId,
                actorId: currentUserId,
                type: "CommunityInvitation",
                title: "Topluluk Daveti",
                message: $"{inviterName}, sizi '{community.Name}' topluluğuna davet etti.",
                referenceType: "Community",
                referenceId: communityId
            );

            return new Response<bool>(true, "Invitation sent successfully.");
        }

        public async Task<Response<bool>> AcceptInvitationAsync(Guid invitationId)
        {
            Console.WriteLine($"=== AcceptInvitationAsync STARTED: {invitationId} ===");
            
            var userId = _userContext.UserId;
            Console.WriteLine($"Current User ID: {userId}");

            using var transaction = await _dbContext.Database.BeginTransactionAsync();
            
            try
            {
                // 1. Invitation çek
                var invitation = await _dbContext.CommunityInvitations.FindAsync(invitationId);
                Console.WriteLine($"Invitation Found: {invitation != null}");
                
                if (invitation != null)
                {
                    Console.WriteLine($"Invitation Status: {invitation.Status}");
                    Console.WriteLine($"Invitation CommunityId: {invitation.CommunityId}");
                    Console.WriteLine($"Invitation InvitedUserId: {invitation.InvitedUserId}");
                    Console.WriteLine($"Current UserId: {userId}");
                    Console.WriteLine($"Match: {invitation.InvitedUserId == userId}");
                }

                if (invitation == null || invitation.InvitedUserId != userId || invitation.Status != InvitationStatus.Pending)
                {
                    Console.WriteLine("❌ VALIDATION FAILED");
                    Console.WriteLine($"- Invitation null: {invitation == null}");
                    Console.WriteLine($"- User mismatch: {invitation?.InvitedUserId != userId}");
                    Console.WriteLine($"- Status not pending: {invitation?.Status != InvitationStatus.Pending}");
                    
                    return new Response<bool>("Invitation not found or invalid.");
                }

                if (invitation.ExpiresAt < DateTime.UtcNow)
                {
                    Console.WriteLine("❌ INVITATION EXPIRED");
                    invitation.Status = InvitationStatus.Expired;
                    await _dbContext.SaveChangesAsync();
                    await transaction.CommitAsync();
                    return new Response<bool>("Invitation has expired.");
                }

                // 2. Member kontrolü
                Console.WriteLine("Checking existing member...");
                var existingMember = await _dbContext.CommunityMembers
                    .AnyAsync(m => m.CommunityId == invitation.CommunityId && m.UserId == userId);
                
                Console.WriteLine($"Existing Member: {existingMember}");

                if (existingMember)
                {
                    Console.WriteLine("✅ User is already a member");
                    invitation.Status = InvitationStatus.Accepted;
                    await _dbContext.SaveChangesAsync();
                    await transaction.CommitAsync();
                    
                    return new Response<bool>(true, "You are already a member of this community.");
                }

                // 3. Community kontrol et
                Console.WriteLine("Fetching community...");
                var community = await _dbContext.Communities.FindAsync(invitation.CommunityId);
                Console.WriteLine($"Community Found: {community != null}");
                
                if (community == null)
                {
                    Console.WriteLine("❌ COMMUNITY NOT FOUND");
                    return new Response<bool>("Community not found or deleted.");
                }

                Console.WriteLine($"Community MemberCount Before: {community.MemberCount}");

                // 4. Invitation durumunu güncelle
                Console.WriteLine("Updating invitation status...");
                invitation.Status = InvitationStatus.Accepted;

                // 5. Member ekle
                Console.WriteLine("Adding member...");
                var member = new CommunityMember
                {
                    CommunityId = invitation.CommunityId,
                    UserId = userId,
                    Role = CommunityMemberRole.Member,
                    JoinedAt = DateTime.UtcNow
                };
                await _dbContext.CommunityMembers.AddAsync(member);

                // 6. MemberCount artır
                Console.WriteLine("Incrementing member count...");
                community.MemberCount++;
                Console.WriteLine($"Community MemberCount After: {community.MemberCount}");

                // 7. Tümünü kaydet
                Console.WriteLine("Saving changes...");
                await _dbContext.SaveChangesAsync();
                
                Console.WriteLine("Committing transaction...");
                await transaction.CommitAsync();
                
                Console.WriteLine("✅ ACCEPT SUCCESSFUL");

                // 8. Bildirim gönder
                try
                {
                    Console.WriteLine("Sending notification...");
                    var acceptedUser = await _dbContext.AppUsers.FindAsync(userId);
                    var acceptedUserName = acceptedUser != null 
                        ? $"{acceptedUser.Name} {acceptedUser.Surname}".Trim() 
                        : "Bir kullanıcı";

                    await _notificationService.CreateNotificationAsync(
                        userId: invitation.InvitedBy,
                        actorId: userId,
                        type: "CommunityInvitationAccepted",
                        title: "Davet Kabul Edildi",
                        message: $"{acceptedUserName}, '{community.Name}' topluluğuna katıldı.",
                        referenceType: "Community",
                        referenceId: community.Id
                    );
                    
                    Console.WriteLine("✅ Notification sent");
                }
                catch (Exception notificationEx)
                {
                    Console.WriteLine($"⚠️ Notification error: {notificationEx.Message}");
                }

                return new Response<bool>(true, "Invitation accepted successfully.");
            }
            catch (DbUpdateException dbEx) when (dbEx.InnerException?.Message.Contains("duplicate key") == true)
            {
                Console.WriteLine("❌ DUPLICATE KEY ERROR");
                await transaction.RollbackAsync();
                
                var inv = await _dbContext.CommunityInvitations.FindAsync(invitationId);
                if (inv != null && inv.Status == InvitationStatus.Pending)
                {
                    inv.Status = InvitationStatus.Accepted;
                    await _dbContext.SaveChangesAsync();
                }
                
                return new Response<bool>(true, "You are already a member of this community.");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"❌ EXCEPTION: {ex.Message}");
                Console.WriteLine($"Inner: {ex.InnerException?.Message}");
                Console.WriteLine($"Stack: {ex.StackTrace}");
                
                await transaction.RollbackAsync();
                
                return new Response<bool>($"Error accepting invitation: {ex.InnerException?.Message ?? ex.Message}");
            }
        }

        public async Task<Response<bool>> DeclineInvitationAsync(Guid invitationId)
        {
            var userId = _userContext.UserId;

            var invitation = await _dbContext.CommunityInvitations.FindAsync(invitationId);

            if (invitation == null || invitation.InvitedUserId != userId || invitation.Status != InvitationStatus.Pending)
            {
                return new Response<bool>("Invitation not found or invalid.");
            }

            invitation.Status = InvitationStatus.Declined;
            _dbContext.Update(invitation);
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Invitation declined.");
        }

        public async Task<Response<IEnumerable<CommunityInvitationDto>>> GetUserInvitationsAsync()
        {
            var userId = _userContext.UserId;

            var invitations = await (
                from invitation in _dbContext.CommunityInvitations
                join community in _dbContext.Communities on invitation.CommunityId equals community.Id
                join inviter in _dbContext.AppUsers on invitation.InvitedBy equals inviter.Id
                where invitation.InvitedUserId == userId 
                && invitation.Status == InvitationStatus.Pending
                && community.DeletedAt == null
                select new CommunityInvitationDto
                {
                    Id = invitation.Id,
                    CommunityId = invitation.CommunityId,
                    CommunityName = community.Name,
                    InvitedUserId = invitation.InvitedUserId,
                    InvitedBy = invitation.InvitedBy,
                    Status = invitation.Status,
                    ExpiresAt = invitation.ExpiresAt
                }
            ).ToListAsync();


            return new Response<IEnumerable<CommunityInvitationDto>>(invitations);
        }

        public async Task<Response<bool>> CancelInvitationAsync(Guid invitationId)
        {
            var currentUserId = _userContext.UserId;

            var invitation = await _dbContext.CommunityInvitations.FindAsync(invitationId);

            if (invitation == null)
            {
                return new Response<bool>("Invitation not found.");
            }

            if (invitation.InvitedBy != currentUserId)
            {
                // Also allow admins of the community to cancel?
                var inviterMember = await _dbContext.CommunityMembers
                    .FirstOrDefaultAsync(m => m.CommunityId == invitation.CommunityId && m.UserId == currentUserId);

                if (inviterMember == null || (inviterMember.Role != CommunityMemberRole.Admin && inviterMember.Role != CommunityMemberRole.Owner))
                {
                    return new Response<bool>("Unauthorized.");
                }
            }

            _dbContext.Remove(invitation);
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Invitation canceled.");
        }
    }
}
