using Microsoft.AspNetCore.Http;
using CleanArchitecture.Core.DTOs.Community;
using CleanArchitecture.Core.Wrappers;
using System.Collections.Generic;
using System.Threading.Tasks;
using System;

namespace CleanArchitecture.Core.Interfaces.Community
{
    public interface ICommunityService
{
    Task<Response<Guid>> CreateCommunityAsync(CreateCommunityRequest request);
    Task<Response<IEnumerable<CommunityDto>>> GetAllCommunitiesAsync();
    Task<Response<CommunityDto>> GetCommunityByIdAsync(Guid id);
    Task<Response<bool>> JoinCommunityAsync(Guid communityId);
    Task<Response<bool>> LeaveCommunityAsync(Guid communityId);
    Task<Response<bool>> DeleteCommunityAsync(Guid id);
    Task<Response<string>> UploadImageAsync(IFormFile file);
    Task<Response<bool>> UpdateCommunityStoryAsync(Guid communityId, string storyUrl);
    Task<Response<bool>> UpdateCommunityAsync(Guid id, UpdateCommunityRequest request);
    Task<PagedResponse<CommunityDto>> SearchCommunitiesAsync(string query, int pageNumber, int pageSize);
    Task<Response<List<CommunityRuleDto>>> GetCommunityRulesAsync(Guid communityId);
    Task<Response<bool>> UpdateCommunityRulesAsync(Guid communityId, UpdateCommunityRulesDto dto);
}
}