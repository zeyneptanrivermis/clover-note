using CleanArchitecture.Core.DTOs.Community;
using CleanArchitecture.Core.Wrappers;
using System.Collections.Generic;
using System.Threading.Tasks;
using System;

namespace CleanArchitecture.Core.Interfaces.Community
{
    public interface ICommunityService
{
    Task<Response<CommunityDto>> CreateCommunityAsync(CreateCommunityRequest request);
    Task<Response<IEnumerable<CommunityDto>>> GetAllCommunitiesAsync();
    Task<Response<CommunityDto>> GetCommunityByIdAsync(Guid id);
    Task<Response<bool>> JoinCommunityAsync(Guid communityId);
    Task<Response<bool>> LeaveCommunityAsync(Guid communityId);
    Task<Response<bool>> DeleteCommunityAsync(Guid id);
}
}