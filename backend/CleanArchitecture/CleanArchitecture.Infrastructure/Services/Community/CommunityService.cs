using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.IO;
using Microsoft.AspNetCore.Http;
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
        private readonly IBlobService _blobService;

        public CommunityService(ApplicationDbContext dbContext, IUserContext userContext, IBlobService blobService)
        {
            _dbContext = dbContext;
            _userContext = userContext;
            _blobService = blobService;
        }

        private async Task<string> SignUrl(string url)
        {
            if (string.IsNullOrEmpty(url)) return url;
            try
            {
                var uri = new Uri(url);
                // Container name is the first segment after the host
                var containerName = uri.Segments[1].Trim('/');
                // Blob name is the rest of the path
                var blobName = string.Join("", uri.Segments.Skip(2));
                
                return await _blobService.GenerateSasUrlAsync(containerName, blobName, TimeSpan.FromHours(1));
            }
            catch
            {
                return url;
            }
        }

        public async Task<Response<Guid>> CreateCommunityAsync(CreateCommunityRequest request)
        {
            var userId = _userContext.UserId;

            // 0 (FollowersOnly) is not applicable for communities, default to Public (1)
            if (request.Visibility == VisibilityType.FollowersOnly)
            {
                request.Visibility = VisibilityType.Public;
            }

            var community = new CleanArchitecture.Core.Entities.Communities.Community
            {
                Id = Guid.NewGuid(),
                Name = request.Name,
                Description = request.Description,
                Category = request.Category,
                Visibility = request.Visibility,
                AvatarUrl = request.AvatarUrl,
                BannerUrl = request.BannerUrl,
                StoryUrl = request.StoryUrl,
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
                CategoryId = (int)community.Category,
                Category = community.Category.ToString(),
                Visibility = community.Visibility.ToString(),
                AvatarUrl = community.AvatarUrl,
                BannerUrl = community.BannerUrl,
                StoryUrl = community.StoryUrl,
                OwnerId = community.OwnerId,
                MemberCount = community.MemberCount,
                IsJoined = true
            };

            dto.AvatarUrl = await SignUrl(dto.AvatarUrl);
            dto.BannerUrl = await SignUrl(dto.BannerUrl);
            dto.StoryUrl = await SignUrl(dto.StoryUrl);

            return new Response<Guid>(community.Id);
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
                    BannerUrl = c.BannerUrl,
                    StoryUrl = c.StoryUrl,
                    CategoryId = (int)c.Category,
                    Category = c.Category.ToString(),
                    Visibility = c.Visibility.ToString(),
                    MemberCount = c.MemberCount,
                    OwnerId = c.OwnerId,
                    OwnerName = (c.Owner != null) ? c.Owner.Name + " " + c.Owner.Surname : null,
                    IsJoined = _dbContext.CommunityMembers.Any(m => m.CommunityId == c.Id && m.UserId == userId),
                    UserRole = (int?)_dbContext.CommunityMembers
                        .Where(m => m.CommunityId == c.Id && m.UserId == userId)
                        .Select(m => m.Role)
                        .FirstOrDefault()
                })
                .ToListAsync();

            var dtos = communities.ToList();
            foreach (var d in dtos)
            {
                d.AvatarUrl = await SignUrl(d.AvatarUrl);
                d.BannerUrl = await SignUrl(d.BannerUrl);
                d.StoryUrl = await SignUrl(d.StoryUrl);
            }

            return new Response<IEnumerable<CommunityDto>>(dtos);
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
                BannerUrl = community.BannerUrl,
                StoryUrl = community.StoryUrl,
                CategoryId = (int)community.Category,
                Category = community.Category.ToString(),
                Visibility = community.Visibility.ToString(),
                MemberCount = community.MemberCount,
                OwnerId = community.OwnerId,
                OwnerName = community.Owner != null ? community.Owner.Name + " " + community.Owner.Surname : null,
                IsJoined = await _dbContext.CommunityMembers.AnyAsync(m => m.CommunityId == community.Id && m.UserId == userId)
            };

            dto.AvatarUrl = await SignUrl(dto.AvatarUrl);
            dto.BannerUrl = await SignUrl(dto.BannerUrl);
            dto.StoryUrl = await SignUrl(dto.StoryUrl);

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

        public async Task<Response<bool>> UpdateCommunityStoryAsync(Guid communityId, string storyUrl)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .FirstOrDefaultAsync(c => c.Id == communityId && c.IsActive && c.DeletedAt == null);

            if (community == null)
                return new Response<bool>("Community not found.");

            var member = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == userId);

            if (member == null ||
                (member.Role != CommunityMemberRole.Owner &&
                 member.Role != CommunityMemberRole.Admin &&
                 member.Role != CommunityMemberRole.Moderator))
                return new Response<bool>("Only the owner, admin, or moderator can post a story.");

            community.StoryUrl = storyUrl;
            community.LastModified = DateTime.UtcNow;

            _dbContext.Communities.Update(community);
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true);
        }

        public async Task<Response<bool>> UpdateCommunityAsync(Guid id, UpdateCommunityRequest request)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .FirstOrDefaultAsync(c => c.Id == id && c.IsActive && c.DeletedAt == null);

            if (community == null)
                return new Response<bool>("Community not found.");

            var member = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == id && m.UserId == userId);

            if (member == null ||
                (member.Role != CommunityMemberRole.Owner && member.Role != CommunityMemberRole.Admin))
                return new Response<bool>("Only the owner or admin can update the community.");

            if (request.Visibility.HasValue)
            {
                if (request.Visibility == VisibilityType.FollowersOnly)
                    community.Visibility = VisibilityType.Public;
                else
                    community.Visibility = request.Visibility.Value;
            }

            if (request.Name != null) community.Name = request.Name;
            if (request.Description != null) community.Description = request.Description;
            if (request.Category.HasValue) community.Category = request.Category.Value;
            if (request.AvatarUrl != null) community.AvatarUrl = request.AvatarUrl;
            if (request.BannerUrl != null) community.BannerUrl = request.BannerUrl;

            community.LastModified = DateTime.UtcNow;
            _dbContext.Communities.Update(community);
            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true);
        }

        public async Task<PagedResponse<CommunityDto>> SearchCommunitiesAsync(string query, int pageNumber, int pageSize)
        {
            var userId = _userContext.UserId;

            if (string.IsNullOrWhiteSpace(query))
                return new PagedResponse<CommunityDto>(new List<CommunityDto>(), pageNumber, pageSize);

            var searchTerm = query.Trim();

            var baseQuery = _dbContext.Communities
                .Where(c => c.IsActive && c.DeletedAt == null)
                .Where(c => c.Visibility != VisibilityType.Private)
                .Where(c => EF.Functions.ILike(c.Name, $"%{searchTerm}%") || 
                            EF.Functions.ILike(c.Description, $"%{searchTerm}%") ||
                            _dbContext.CommunityTags.Any(ct => ct.CommunityId == c.Id && EF.Functions.ILike(ct.Tag.Name, $"%{searchTerm}%")));

            var communities = await baseQuery
                .OrderByDescending(c => c.Created)
                .Skip((pageNumber - 1) * pageSize)
                .Take(pageSize)
                .Select(c => new CommunityDto
                {
                    Id = c.Id,
                    Name = c.Name,
                    Description = c.Description,
                    AvatarUrl = c.AvatarUrl,
                    BannerUrl = c.BannerUrl,
                    StoryUrl = c.StoryUrl,
                    CategoryId = (int)c.Category,
                    Category = c.Category.ToString(),
                    Visibility = c.Visibility.ToString(),
                    MemberCount = c.MemberCount,
                    OwnerId = c.OwnerId,
                    OwnerName = (c.Owner != null) ? c.Owner.Name + " " + c.Owner.Surname : null,
                    IsJoined = _dbContext.CommunityMembers.Any(m => m.CommunityId == c.Id && m.UserId == userId),
                    UserRole = (int?)_dbContext.CommunityMembers
                        .Where(m => m.CommunityId == c.Id && m.UserId == userId)
                        .Select(m => m.Role)
                        .FirstOrDefault()
                })
                .ToListAsync();

            var dtos = communities.ToList();
            foreach (var d in dtos)
            {
                d.AvatarUrl = await SignUrl(d.AvatarUrl);
                d.BannerUrl = await SignUrl(d.BannerUrl);
                d.StoryUrl = await SignUrl(d.StoryUrl);
            }

            return new PagedResponse<CommunityDto>(dtos, pageNumber, pageSize);
        }

        public async Task<Response<string>> UploadImageAsync(IFormFile file)
        {
            try
            {
                var fileName = $"{Guid.NewGuid()}{Path.GetExtension(file.FileName)}";
                // We'll store all community images in a 'communities' container
                var url = await _blobService.UploadAsync("communities", file, fileName);
                
                // Return a signed URL immediately so the mobile app can show it
                var signedUrl = await _blobService.GenerateSasUrlAsync("communities", fileName, TimeSpan.FromHours(1));
                
                return new Response<string>(signedUrl ?? url, null);
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[CommunityService] Upload Error: {ex.Message}");
                Console.WriteLine(ex.StackTrace);
                return new Response<string>($"Image upload failed: {ex.Message}");
            }
        }

        public async Task<Response<List<CommunityRuleDto>>> GetCommunityRulesAsync(Guid communityId)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .Include(c => c.Rules)
                .FirstOrDefaultAsync(c => c.Id == communityId && c.IsActive && c.DeletedAt == null);

            if (community == null)
                return new Response<List<CommunityRuleDto>>("Community not found.");

            // Privacy kontrolü
            if (community.Visibility == VisibilityType.Private)
            {
                var isMember = await _dbContext.CommunityMembers
                    .AnyAsync(m => m.CommunityId == communityId && m.UserId == userId);
                
                if (!isMember)
                    return new Response<List<CommunityRuleDto>>("This community is private.");
            }

            var orderedRules = community.Rules
                .OrderBy(r => r.DisplayOrder)
                .Select(r => new CommunityRuleDto
                {
                    Id = r.Id,
                    RuleName = r.RuleName,
                    RuleDescription = r.RuleDescription,
                    DisplayOrder = r.DisplayOrder
                })
                .ToList();

            return new Response<List<CommunityRuleDto>>(orderedRules);
        }

        public async Task<Response<bool>> UpdateCommunityRulesAsync(Guid communityId, UpdateCommunityRulesDto dto)
        {
            var userId = _userContext.UserId;

            var community = await _dbContext.Communities
                .Include(c => c.Rules)
                .FirstOrDefaultAsync(c => c.Id == communityId && c.IsActive && c.DeletedAt == null);

            if (community == null)
                return new Response<bool>("Community not found.");

            // Yetki kontrolü - sadece Owner, Admin ve Moderator yapabilir
            var member = await _dbContext.CommunityMembers
                .FirstOrDefaultAsync(m => m.CommunityId == communityId && m.UserId == userId);

            if (member == null ||
                (member.Role != CommunityMemberRole.Owner &&
                member.Role != CommunityMemberRole.Admin &&
                member.Role != CommunityMemberRole.Moderator))
                return new Response<bool>("Only the owner, admin, or moderator can update community rules.");

            // Maksimum kural kontrolü
            if (dto.Rules.Count > 5)
                return new Response<bool>("Maksimum 5 kural ekleyebilirsiniz.");

            // Mevcut tüm kuralları sil
            _dbContext.CommunityRules.RemoveRange(community.Rules);

            // Yeni kuralları ekle
            var newRules = new List<CommunityRule>();
            for (int i = 0; i < dto.Rules.Count; i++)
            {
                var ruleRequest = dto.Rules[i];
                newRules.Add(new CommunityRule
                {
                    Id = Guid.NewGuid(),
                    CommunityId = communityId,
                    RuleName = ruleRequest.RuleName.Trim(),
                    RuleDescription = ruleRequest.RuleDescription.Trim(),
                    DisplayOrder = i + 1,
                    Created = DateTime.UtcNow,
                    LastModified = DateTime.UtcNow
                });
            }

            await _dbContext.CommunityRules.AddRangeAsync(newRules);

            // Community güncelleme zamanını kaydet
            community.LastModified = DateTime.UtcNow;
            _dbContext.Communities.Update(community);

            await _dbContext.SaveChangesAsync();

            return new Response<bool>(true);
        }
    }
}
