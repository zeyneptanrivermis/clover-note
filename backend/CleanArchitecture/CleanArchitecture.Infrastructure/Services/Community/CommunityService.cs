using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Community;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Community;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Community
{
    public class CommunityService : ICommunityService
    {
        private readonly ApplicationDbContext _dbContext;
        private readonly IUserContext _userContext;

        public CommunityService(ApplicationDbContext dbContext, IUserContext userContext)
        {
            _dbContext = dbContext;
            _userContext = userContext;
        }

        public async Task<Response<CommunityDto>> CreateCommunityAsync(CreateCommunityRequest request)
        {
            var userId = _userContext.UserId;

            if (request.Visibility == VisibilityType.FollowersOnly)
            {
                return new Response<CommunityDto>("Communities cannot be set to 'Followers Only' visibility. Please choose Public, Private, or Shared.");
            }

            var community = new CleanArchitecture.Core.Entities.Communities.Community
            {
                Id = Guid.NewGuid(),
                Name = request.Name,
                Description = request.Description,
                Category = request.Category,
                Visibility = request.Visibility,
                OwnerId = userId,
                IsActive = true,
                MemberCount = 1
            };

            var member = new CommunityMember
            {
                CommunityId = community.Id,
                UserId = userId,
                Role = CommunityMemberRole.Owner,
                JoinedAt = DateTime.UtcNow
            };

            await _dbContext.Communities.AddAsync(community);
            await _dbContext.CommunityMembers.AddAsync(member);
            await _dbContext.SaveChangesAsync();

            var dto = new CommunityDto
            {
                Id = community.Id,
                Name = community.Name,
                Description = community.Description,
                Category = community.Category,
                Visibility = community.Visibility.ToString(),
                OwnerId = community.OwnerId,
                MemberCount = community.MemberCount,
                IsJoined = true
            };

            return new Response<CommunityDto>(dto);
        }

        public async Task<Response<IEnumerable<CommunityDto>>> GetAllCommunitiesAsync()
        {
            var userId = _userContext.UserId;

            var communities = await _dbContext.Communities
                .Where(c => c.IsActive && c.DeletedAt == null)
                .Where(c => c.Visibility != VisibilityType.Private || 
                           _dbContext.CommunityMembers.Any(m => m.CommunityId == c.Id && m.UserId == userId))
                .Select(c => new CommunityDto
                {
                    Id = c.Id,
                    Name = c.Name,
                    Description = c.Description,
                    AvatarUrl = c.AvatarUrl,
                    Category = c.Category,
                    Visibility = c.Visibility.ToString(),
                    MemberCount = c.MemberCount,
                    OwnerId = c.OwnerId,
                    OwnerName = (c.Owner != null) ? c.Owner.Name + " " + c.Owner.Surname : null,
                    IsJoined = _dbContext.CommunityMembers.Any(m => m.CommunityId == c.Id && m.UserId == userId)
                })
                .ToListAsync();

            return new Response<IEnumerable<CommunityDto>>(communities);
        }

        public async Task<Response<CommunityDto>> GetCommunityByIdAsync(Guid id)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .Include(c => c.Owner)
                .FirstOrDefaultAsync(c => c.Id == id && c.IsActive && c.DeletedAt == null);

            if (community == null)
            {
                return new Response<CommunityDto>("Community not found.");
            }

            // Check privacy
            if (community.Visibility == VisibilityType.Private)
            {
                var isMember = await _dbContext.CommunityMembers.AnyAsync(m => m.CommunityId == id && m.UserId == userId);
                if (!isMember)
                {
                    return new Response<CommunityDto>("This community is private.");
                }
            }

            var dto = new CommunityDto
            {
                Id = community.Id,
                Name = community.Name,
                Description = community.Description,
                AvatarUrl = community.AvatarUrl,
                Category = community.Category,
                Visibility = community.Visibility.ToString(),
                MemberCount = community.MemberCount,
                OwnerId = community.OwnerId,
                OwnerName = community.Owner != null ? community.Owner.Name + " " + community.Owner.Surname : null,
                IsJoined = await _dbContext.CommunityMembers.AnyAsync(m => m.CommunityId == community.Id && m.UserId == userId)
            };

            return new Response<CommunityDto>(dto);
        }

        public async Task<Response<bool>> JoinCommunityAsync(Guid communityId)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .FirstOrDefaultAsync(c => c.Id == communityId && c.IsActive && c.DeletedAt == null);

            if (community == null)
            {
                return new Response<bool>("Community not found.");
            }

            var isMember = await _dbContext.CommunityMembers.AnyAsync(m => m.CommunityId == communityId && m.UserId == userId);
            if (isMember)
            {
                return new Response<bool>("Already a member.");
            }

            if (community.Visibility == VisibilityType.Private)
            {
                return new Response<bool>("This community is private. Joining requires an invitation or request.");
            }

            var member = new CommunityMember
            {
                CommunityId = communityId,
                UserId = userId,
                Role = CommunityMemberRole.Member,
                JoinedAt = DateTime.UtcNow
            };

            await _dbContext.CommunityMembers.AddAsync(member);
            community.MemberCount++;
            
            _dbContext.Communities.Update(community);
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true);
        }

        public async Task<Response<bool>> LeaveCommunityAsync(Guid communityId)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .FirstOrDefaultAsync(c => c.Id == communityId && c.IsActive && c.DeletedAt == null);

            if (community == null)
            {
                return new Response<bool>("Community not found.");
            }

            var member = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == userId);

            if (member == null)
            {
                return new Response<bool>("Not a member.");
            }

            if (member.Role == CommunityMemberRole.Owner)
            {
                return new Response<bool>("Owner cannot leave the community. Delete it instead or transfer ownership.");
            }

            _dbContext.CommunityMembers.Remove(member);
            community.MemberCount--;
            
            _dbContext.Communities.Update(community);
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true);
        }

        public async Task<Response<bool>> DeleteCommunityAsync(Guid id)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .FirstOrDefaultAsync(c => c.Id == id && c.DeletedAt == null);

            if (community == null)
            {
                return new Response<bool>("Community not found.");
            }

            if (community.OwnerId != userId)
            {
                return new Response<bool>("Only the owner can delete the community.");
            }

            community.DeletedAt = DateTime.UtcNow;
            community.IsActive = false;
            
            _dbContext.Communities.Update(community);
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true);
        }
    }
}
