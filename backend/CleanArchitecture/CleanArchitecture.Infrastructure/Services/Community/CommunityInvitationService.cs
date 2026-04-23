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
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Community
{
    public class CommunityInvitationService : ICommunityInvitationService
    {
        private readonly ApplicationDbContext _dbContext;
        private readonly IUserContext _userContext;

        public CommunityInvitationService(ApplicationDbContext dbContext, IUserContext userContext)
        {
            _dbContext = dbContext;
            _userContext = userContext;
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

            return new Response<bool>(true, "Invitation sent successfully.");
        }

        public async Task<Response<bool>> AcceptInvitationAsync(Guid invitationId)
        {
            var userId = _userContext.UserId;

            var invitation = await _dbContext.CommunityInvitations.FindAsync(invitationId);

            if (invitation == null || invitation.InvitedUserId != userId || invitation.Status != InvitationStatus.Pending)
            {
                return new Response<bool>("Invitation not found or invalid.");
            }

            if (invitation.ExpiresAt < DateTime.UtcNow)
            {
                invitation.Status = InvitationStatus.Expired;
                await _dbContext.SaveChangesAsync();
                return new Response<bool>("Invitation has expired.");
            }

            invitation.Status = InvitationStatus.Accepted;

            var member = new CommunityMember
            {
                CommunityId = invitation.CommunityId,
                UserId = userId,
                Role = CommunityMemberRole.Member,
                JoinedAt = DateTime.UtcNow
            };

            await _dbContext.CommunityMembers.AddAsync(member);

            var community = await _dbContext.Communities.FindAsync(invitation.CommunityId);
            if (community != null)
            {
                community.MemberCount++;
            }

            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Invitation accepted.");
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
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Invitation declined.");
        }

        public async Task<Response<IEnumerable<CommunityInvitationDto>>> GetUserInvitationsAsync()
        {
            var userId = _userContext.UserId;

            var invitations = await _dbContext.CommunityInvitations
                .Include(i => i.CommunityId) // Wait, I need community name
                .Where(i => i.InvitedUserId == userId && i.Status == InvitationStatus.Pending)
                .Join(_dbContext.Communities,
                    i => i.CommunityId,
                    c => c.Id,
                    (i, c) => new CommunityInvitationDto
                    {
                        Id = i.Id,
                        CommunityId = i.CommunityId,
                        CommunityName = c.Name,
                        InvitedUserId = i.InvitedUserId,
                        InvitedBy = i.InvitedBy,
                        Status = i.Status,
                        ExpiresAt = i.ExpiresAt
                    })
                .ToListAsync();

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
