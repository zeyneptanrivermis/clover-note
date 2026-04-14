using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Repositories;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Infrastructure.Models;
using CleanArchitecture.Infrastructure.Services;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Application.Services;

public class RepositoryInvitationService : IRepositoryInvitationService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly INotificationService _notificationService;
    private readonly IUserContext _userContext;
    private readonly UserManager<ApplicationUser> _userManager;

    public RepositoryInvitationService(
        ApplicationDbContext dbContext,
        INotificationService notificationService,
        IUserContext userContext,
        UserManager<ApplicationUser> userManager)
    {
        _dbContext = dbContext;
        _notificationService = notificationService;
        _userContext = userContext;
        _userManager = userManager;
    }

    public async Task<Response<bool>> InviteUserAsync(
        Guid repositoryId,
        string invitedUserName,
        Guid invitedBy,
        RepositoryMemberRole role)
    {
        // Repository var mı?
        var repository = await _dbContext.Repositories
            .FirstOrDefaultAsync(r => r.Id == repositoryId && r.DeletedAt == null);

        if (repository == null)
        {
            Console.WriteLine($"[INVITE_DEBUG] Repository not found: {repositoryId}");
            return new Response<bool>("Repository bulunamadı.");
        }

        // Sadece Owner ve Admin davet edebilir
        var requester = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == invitedBy);

        if (requester == null)
        {
            Console.WriteLine($"[INVITE_DEBUG] Requester {invitedBy} is not a member of repo {repositoryId}");
            return new Response<bool>("Sadece depo üyeleri davet gönderebilir.");
        }

        if (requester.Role != RepositoryMemberRole.Owner &&
            requester.Role != RepositoryMemberRole.Admin)
        {
            Console.WriteLine($"[INVITE_DEBUG] Requester {invitedBy} has insufficient role: {requester.Role}");
            return new Response<bool>("Davet göndermek için Owner veya Admin yetkisine sahip olmalısınız.");
        }

        // Username ile kullanıcıyı bul (UserManager üzerinden, case-insensitive)
        var identityUser = await _userManager.FindByNameAsync(invitedUserName.Trim());
        
        // Eğer username ile bulunamazsa e-posta ile ara
        if (identityUser == null && invitedUserName.Contains("@"))
        {
            identityUser = await _userManager.FindByEmailAsync(invitedUserName.Trim());
        }

        if (identityUser == null)
        {
            Console.WriteLine($"[INVITE_DEBUG] Identity user not found for name/email: {invitedUserName}");
            return new Response<bool>($"{invitedUserName} isimli (veya e-postalı) kullanıcı bulunamadı.");
        }

        var invitedUser = await _dbContext.AppUsers
            .FirstOrDefaultAsync(u => u.IdentityId == identityUser.Id);
        if (invitedUser == null)
        {
            Console.WriteLine($"[INVITE_DEBUG] Invited user not found: {invitedUserName}");
            return new Response<bool>("Kullanıcı sistemde kayıtlı ancak uygulama profili eksik.");
        }

        return await CreateInvitationInternalAsync(repository, invitedBy, invitedUser.Id, role);
    }

    public async Task<bool> InviteUserAsync(Guid repositoryId, Guid invitedUserId, Guid invitedBy, RepositoryMemberRole role)
    {
        var repository = await _dbContext.Repositories
            .FirstOrDefaultAsync(r => r.Id == repositoryId && r.DeletedAt == null);

        if (repository == null) return false;

        // Requester check
        var requester = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == invitedBy);

        if (requester == null || (requester.Role != RepositoryMemberRole.Owner && requester.Role != RepositoryMemberRole.Admin))
            return false;

        var result = await CreateInvitationInternalAsync(repository, invitedBy, invitedUserId, role);
        return result.Succeeded;
    }

    private async Task<Response<bool>> CreateInvitationInternalAsync(
        Repository repository,
        Guid invitedBy,
        Guid invitedUserId,
        RepositoryMemberRole role)
    {
        // Davet edilen kullanıcı zaten üye mi?
        var isAlreadyMember = await _dbContext.RepositoryMembers
            .AnyAsync(m => m.RepositoryId == repository.Id && m.UserId == invitedUserId);

        if (isAlreadyMember)
        {
            Console.WriteLine($"[INVITE_DEBUG] User is already a member: {invitedUserId}");
            return new Response<bool>("Bu kullanıcı zaten reponun bir üyesi.");
        }

        var existingInvitation = await _dbContext.RepositoryInvitations
            .AnyAsync(i => i.RepositoryId == repository.Id
                        && i.InvitedUserId == invitedUserId
                        && i.Status == InvitationStatus.Pending
                        && i.ExpiresAt > DateTime.UtcNow);

        if (existingInvitation)
        {
            Console.WriteLine($"[INVITE_DEBUG] Duplicate pending invitation found for user {invitedUserId} in repo {repository.Id}");
            return new Response<bool>("Bu kullanıcı için zaten bekleyen bir davet mevcut.");
        }

        var invitation = new RepositoryInvitation
        {
            Id = Guid.NewGuid(),
            RepositoryId = repository.Id,
            InvitedUserId = invitedUserId,
            InvitedBy = invitedBy,
            Role = role,
            Status = InvitationStatus.Pending,
            ExpiresAt = DateTime.UtcNow.AddDays(7)
        };

        _dbContext.RepositoryInvitations.Add(invitation);
        await _dbContext.SaveChangesAsync();

        // 🔔 Bildirim gönder
        try 
        {
            var inviter = await _dbContext.AppUsers
                .FirstOrDefaultAsync(u => u.Id == invitedBy);

            var inviterName = inviter != null
                ? $"{inviter.Name} {inviter.Surname}"
                : "Bir kullanıcı";

            await _notificationService.CreateNotificationAsync(
                userId: invitedUserId,
                actorId: invitedBy,
                type: "RepositoryInvitation",
                title: "Repo daveti aldınız!",
                message: $"{inviterName}, sizi \"{repository.Name}\" reposuna davet etti.",
                referenceType: "RepositoryInvitation",
                referenceId: invitation.Id
            );
        }
        catch (Exception ex)
        {
            Console.WriteLine($"[INVITE_DEBUG] Notification failed: {ex.Message}");
        }

        return new Response<bool>(true, "Davet başarıyla gönderildi.");
    }


    public async Task<bool> AcceptInvitationAsync(Guid invitationId, Guid userId)
    {
        var invitation = await _dbContext.RepositoryInvitations
            .FirstOrDefaultAsync(i => i.Id == invitationId);

        if (invitation == null)
            return false;

        // Sadece davet edilen kişi kabul edebilir
        if (invitation.InvitedUserId != userId)
            return false;

        if (invitation.Status != InvitationStatus.Pending)
            return false;

        // Süresi dolmuş mu?
        if (invitation.ExpiresAt < DateTime.UtcNow)
        {
            invitation.Status = InvitationStatus.Expired;
            await _dbContext.SaveChangesAsync();
            return false;
        }

        invitation.Status = InvitationStatus.Accepted;

        var member = new RepositoryMember
        {
            RepositoryId = invitation.RepositoryId,
            UserId = invitation.InvitedUserId,
            Role = invitation.Role,
            JoinedAt = DateTime.UtcNow
        };

        _dbContext.RepositoryMembers.Add(member);
        await _dbContext.SaveChangesAsync();

        return true;
    }

    public async Task<bool> RejectInvitationAsync(Guid invitationId, Guid userId)
    {
        var invitation = await _dbContext.RepositoryInvitations
            .FirstOrDefaultAsync(i => i.Id == invitationId);

        if (invitation == null)
            return false;

        // Sadece davet edilen kişi reddedebilir
        if (invitation.InvitedUserId != userId)
            return false;

        if (invitation.Status != InvitationStatus.Pending)
            return false;

        invitation.Status = InvitationStatus.Declined;

        await _dbContext.SaveChangesAsync();

        return true;
    }

    // RepositoryInvitationService.cs
    public async Task<IEnumerable<RepositoryInvitationDto>> GetUserInvitationsAsync(Guid userId)
        {
            return await _dbContext.RepositoryInvitations
                .Where(i => i.InvitedUserId == userId)
                .Select(i => new RepositoryInvitationDto
                {
                    Id = i.Id,
                    RepositoryId = i.RepositoryId,
                    RepositoryName = i.Repository.Name,
                    InvitedUserId = i.InvitedUserId,
                    InvitedUserName = i.InvitedUser.Name + " " + i.InvitedUser.Surname,
                    InvitedBy = i.InvitedBy,
                    InvitedByName = i.Inviter.Name + " " + i.Inviter.Surname,
                    Role = i.Role,
                    Status = i.Status,
                    ExpiresAt = i.ExpiresAt
                })
                .ToListAsync();
        }

        public async Task<IEnumerable<RepositoryInvitationDto>> GetSentInvitationsAsync(Guid userId)
        {
            return await _dbContext.RepositoryInvitations
                .Where(i => i.InvitedBy == userId && i.Status == InvitationStatus.Pending)
                .Select(i => new RepositoryInvitationDto
                {
                    Id = i.Id,
                    RepositoryId = i.RepositoryId,
                    RepositoryName = i.Repository.Name,
                    InvitedUserId = i.InvitedUserId,
                    InvitedUserName = i.InvitedUser.Name + " " + i.InvitedUser.Surname,
                    InvitedBy = i.InvitedBy,
                    InvitedByName = i.Inviter.Name + " " + i.Inviter.Surname,
                    Role = i.Role,
                    Status = i.Status,
                    ExpiresAt = i.ExpiresAt
                })
                .ToListAsync();
        }

        public async Task<bool> RevokeInvitationAsync(Guid invitationId, Guid userId)
        {
            var invitation = await _dbContext.RepositoryInvitations
                .FirstOrDefaultAsync(i => i.Id == invitationId && i.InvitedBy == userId);

            if (invitation == null || invitation.Status != InvitationStatus.Pending)
                return false;

            _dbContext.RepositoryInvitations.Remove(invitation);
            await _dbContext.SaveChangesAsync();

            return true;
        }
    }
