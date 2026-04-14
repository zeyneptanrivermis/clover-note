using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Application.Services;

public class RepositoryMemberService : IRepositoryMemberService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IUserContext _userContext;

    public RepositoryMemberService(
        ApplicationDbContext dbContext,
        IUserContext userContext)
    {
        _dbContext = dbContext;
        _userContext = userContext;
    }

    // ✅ GET MEMBERS (sadece üyeler görebilir)
    public async Task<IEnumerable<RepositoryMember>> GetRepositoryMembersAsync(Guid repositoryId)
    {
        var userId = _userContext.UserId;

        var isMember = await _dbContext.RepositoryMembers
            .AnyAsync(m => m.RepositoryId == repositoryId && m.UserId == userId);

        if (!isMember)
            return [];

        return await _dbContext.RepositoryMembers
            .Include(m => m.User)
                .ThenInclude(u => u.Profile)
            .Include(m => m.Repository)
            .Where(m => m.RepositoryId == repositoryId)
            .ToListAsync();
    }

    // ✅ CHANGE ROLE (sadece Owner yapabilir, başka Owner atanamaz)
    public async Task<bool> ChangeMemberRoleAsync(
        Guid repositoryId,
        Guid targetUserId,
        RepositoryMemberRole newRole)
    {
        var requesterId = _userContext.UserId;

        // Owner'ı koruma: Owner rolü bu yolla değiştirilemez
        if (newRole == RepositoryMemberRole.Owner)
            return false;

        var requester = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == requesterId);

        if (requester?.Role != RepositoryMemberRole.Owner)
            return false;

        var target = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == targetUserId);

        if (target == null)
            return false;

        // Owner'ın rolü değiştirilemez
        if (target.Role == RepositoryMemberRole.Owner)
            return false;

        target.Role = newRole;

        _dbContext.RepositoryMembers.Update(target);
        await _dbContext.SaveChangesAsync();

        return true;
    }

    // ✅ REMOVE MEMBER (Owner ve Admin yapabilir, Owner kaldırılamaz)
    public async Task<bool> RemoveMemberAsync(Guid repositoryId, Guid targetUserId)
    {
        var requesterId = _userContext.UserId;

        var requester = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == requesterId);

        if (requester == null)
            return false;

        if (requester.Role != RepositoryMemberRole.Owner &&
            requester.Role != RepositoryMemberRole.Admin)
            return false;

        var target = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == targetUserId);

        if (target == null)
            return false;

        // Owner kaldırılamaz
        if (target.Role == RepositoryMemberRole.Owner)
            return false;

        // Admin başka bir Admin'i kaldıramaz, sadece Owner kaldırabilir
        if (target.Role == RepositoryMemberRole.Admin &&
            requester.Role != RepositoryMemberRole.Owner)
            return false;

        _dbContext.RepositoryMembers.Remove(target);
        await _dbContext.SaveChangesAsync();

        return true;
    }

    // ✅ LEAVE REPOSITORY (Owner ayrılamaz)
    public async Task<bool> LeaveRepositoryAsync(Guid repositoryId, Guid userId)
    {
        var member = await _dbContext.RepositoryMembers
            .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == userId);

        if (member == null)
            return false;

        // Owner repoyu silmeden ayrılamaz
        if (member.Role == RepositoryMemberRole.Owner)
            return false;

        _dbContext.RepositoryMembers.Remove(member);
        await _dbContext.SaveChangesAsync();

        return true;
    }
}