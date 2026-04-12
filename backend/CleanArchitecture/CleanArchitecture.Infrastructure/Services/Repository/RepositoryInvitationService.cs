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
using CleanArchitecture.Infrastructure.Services;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Application.Services;

public class RepositoryInvitationService : IRepositoryInvitationService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly INotificationService _notificationService;
    private readonly IUserContext _userContext;

    public RepositoryInvitationService(
        ApplicationDbContext dbContext,
        INotificationService notificationService,
        IUserContext userContext)
    {
        _dbContext = dbContext;
        _notificationService = notificationService;
        _userContext = userContext;
    }

    public async Task<bool> InviteUserAsync(
        Guid repositoryId,
        Guid invitedUserId,
        Guid invitedBy,
        RepositoryMemberRole role)
    {
        // Repository var mı?
        var repository = await _dbContext.Repositories
            .FirstOrDefaultAsync(r => r.Id == repositoryId && r.DeletedAt == null);

        if (repository == null)
            return false;

        // Sadece Owner ve Admin davet edebilir
        var requester = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == invitedBy);

        if (requester == null)
            return false;

        if (requester.Role != RepositoryMemberRole.Owner &&
            requester.Role != RepositoryMemberRole.Admin)
            return false;

        // Davet edilen kullanıcı zaten üye mi?
        var isAlreadyMember = await _dbContext.RepositoryMembers
            .AnyAsync(m => m.RepositoryId == repositoryId && m.UserId == invitedUserId);

        if (isAlreadyMember)
            return false;

        // Bekleyen davet zaten var mı?
        var existingInvitation = await _dbContext.RepositoryInvitations
            .AnyAsync(i => i.RepositoryId == repositoryId
                        && i.InvitedUserId == invitedUserId
                        && i.Status == InvitationStatus.Pending);

        if (existingInvitation)
            return false;

        var invitation = new RepositoryInvitation
        {
            Id = Guid.NewGuid(),
            RepositoryId = repositoryId,
            InvitedUserId = invitedUserId,
            InvitedBy = invitedBy,
            Role = role,
            Status = InvitationStatus.Pending,
            ExpiresAt = DateTime.UtcNow.AddDays(7)
        };

        _dbContext.RepositoryInvitations.Add(invitation);
        await _dbContext.SaveChangesAsync();
        // 🔔 Bildirim gönder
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
            referenceType: "Repository",
            referenceId: repositoryId
        );
        return true;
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
                .Where(i => i.InvitedUserId == userId && i.Status == InvitationStatus.Pending)
                .Select(i => new RepositoryInvitationDto
                {
                    Id = i.Id,
                    RepositoryId = i.RepositoryId,
                    RepositoryName = i.Repository.Name,
                    InvitedUserId = i.InvitedUserId,
                    InvitedUserName = i.InvitedUser.Name + " " + i.InvitedUser.Surname,
                    InvitedBy = i.InvitedBy,
                    Role = i.Role,
                    Status = i.Status,
                    ExpiresAt = i.ExpiresAt
                })
                .ToListAsync();
        }
}