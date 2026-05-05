using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Wrappers;

using CleanArchitecture.Core.DTOs.Community;

namespace CleanArchitecture.Core.Interfaces.Community
{
    public interface ICommunityMemberService
    {
        Task<Response<IEnumerable<CommunityMemberDto>>> GetCommunityMembersAsync(Guid communityId);
        Task<Response<bool>> ChangeMemberRoleAsync(Guid communityId, Guid userId, CommunityMemberRole newRole);
        Task<Response<bool>> RemoveMemberAsync(Guid communityId, Guid userId);
        Task<Response<bool>> BanMemberAsync(Guid communityId, Guid userId, string reason);
        Task<Response<bool>> UnbanMemberAsync(Guid communityId, Guid userId);
    }
}
