using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces;

public interface IFollowService
{
    Task<Response<object>> FollowAsync(Guid targetUserId);
    Task<Response<object>> UnfollowAsync(Guid targetUserId);
    Task<Response<List<object>>> GetFollowersAsync(Guid userId);
    Task<Response<List<object>>> GetFollowingAsync(Guid userId);
    Task<Response<object>> GetFollowStatusAsync(Guid targetUserId);
    Task<Response<object>> RemoveFollowerAsync(Guid followerId);
    Task<Response<List<object>>> GetPendingRequestsAsync();
    Task<Response<object>> AcceptFollowRequestAsync(Guid requesterId);
    Task<Response<object>> RejectFollowRequestAsync(Guid requesterId);
}
