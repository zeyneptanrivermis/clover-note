using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Community;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

using CleanArchitecture.Core.DTOs.Community;

namespace CleanArchitecture.Infrastructure.Services.Community
{
    public class CommunityMemberService : ICommunityMemberService
    {
        private readonly ApplicationDbContext _dbContext;
        private readonly IUserContext _userContext;

        public CommunityMemberService(ApplicationDbContext dbContext, IUserContext userContext)
        {
            _dbContext = dbContext;
            _userContext = userContext;
        }

        public async Task<Response<IEnumerable<CommunityMemberDto>>> GetCommunityMembersAsync(Guid communityId)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities.FindAsync(communityId);
            if (community == null) return new Response<IEnumerable<CommunityMemberDto>>("Community not found.");

            if (community.Visibility == VisibilityType.Private)
            {
                var isMember = await _dbContext.CommunityMembers.AnyAsync(m => m.CommunityId == communityId && m.UserId == userId);
                if (!isMember) return new Response<IEnumerable<CommunityMemberDto>>("Unauthorized. This community is private.");
            }

            var members = await _dbContext.CommunityMembers
                .Include(m => m.User)
                    .ThenInclude(u => u.Profile)
                .Where(m => m.CommunityId == communityId)
                .Select(m => new CommunityMemberDto
                {
                    UserId = m.UserId,
                    UserName = m.User.Name, // Using Name as fallback for UserName
                    FullName = $"{m.User.Name} {m.User.Surname}",
                    AvatarUrl = m.User.Profile != null ? m.User.Profile.AvatarUrl : null,
                    Role = (int)m.Role,
                    JoinedAt = m.JoinedAt,
                    IsBanned = m.IsBanned,
                    BanReason = m.BanReason
                })
                .ToListAsync();

            // Self-healing: Sync member count if mismatch detected
            if (community.MemberCount != members.Count)
            {
                community.MemberCount = members.Count;
                _dbContext.Communities.Update(community);
                await _dbContext.SaveChangesAsync();
            }

            return new Response<IEnumerable<CommunityMemberDto>>(members);
        }

        public async Task<Response<bool>> ChangeMemberRoleAsync(Guid communityId, Guid userId, CommunityMemberRole newRole)
        {
            var currentUserId = _userContext.UserId;

            // Check if current user is admin or owner
            var currentUserMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == currentUserId);

            if (currentUserMember == null || (currentUserMember.Role != CommunityMemberRole.Admin && currentUserMember.Role != CommunityMemberRole.Owner))
            {
                return new Response<bool>("Unauthorized. Only Admins or Owners can change roles.");
            }

            var targetMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == userId);

            if (targetMember == null)
            {
                return new Response<bool>("Member not found.");
            }

            if (targetMember.Role == CommunityMemberRole.Owner)
            {
                return new Response<bool>("Owner role cannot be changed. Transfer ownership instead.");
            }

            targetMember.Role = newRole;
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Role updated successfully.");
        }

        public async Task<Response<bool>> RemoveMemberAsync(Guid communityId, Guid userId)
        {
            var currentUserId = _userContext.UserId;

            var currentUserMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == currentUserId);

            if (currentUserMember == null || (currentUserMember.Role != CommunityMemberRole.Admin && currentUserMember.Role != CommunityMemberRole.Owner && currentUserId != userId))
            {
                return new Response<bool>("Unauthorized.");
            }

            var targetMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == userId);

            if (targetMember == null)
            {
                return new Response<bool>("Member not found.");
            }

            if (targetMember.Role == CommunityMemberRole.Owner)
            {
                return new Response<bool>("Owner cannot be removed.");
            }

            _dbContext.CommunityMembers.Remove(targetMember);
            
            var community = await _dbContext.Communities.FindAsync(communityId);
            if (community != null)
            {
                community.MemberCount--;
            }

            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Member removed successfully.");
        }

        public async Task<Response<bool>> BanMemberAsync(Guid communityId, Guid userId, string reason)
        {
            var currentUserId = _userContext.UserId;

            var currentUserMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == currentUserId);

            if (currentUserMember == null || (currentUserMember.Role != CommunityMemberRole.Admin && currentUserMember.Role != CommunityMemberRole.Owner))
            {
                return new Response<bool>("Unauthorized.");
            }

            var targetMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == userId);

            if (targetMember == null)
            {
                return new Response<bool>("Member not found.");
            }

            if (targetMember.Role == CommunityMemberRole.Owner)
            {
                return new Response<bool>("Owner cannot be banned.");
            }

            targetMember.IsBanned = true;
            targetMember.BanReason = reason;
            targetMember.BannedAt = DateTime.UtcNow;

            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Member banned successfully.");
        }

        public async Task<Response<bool>> UnbanMemberAsync(Guid communityId, Guid userId)
        {
            var currentUserId = _userContext.UserId;

            var currentUserMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == currentUserId);

            if (currentUserMember == null || (currentUserMember.Role != CommunityMemberRole.Admin && currentUserMember.Role != CommunityMemberRole.Owner))
            {
                return new Response<bool>("Unauthorized.");
            }

            var targetMember = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == userId);

            if (targetMember == null)
            {
                return new Response<bool>("Member not found.");
            }

            targetMember.IsBanned = false;
            targetMember.BanReason = null;
            targetMember.BannedAt = null;

            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true, "Member unbanned successfully.");
        }
    }
}
