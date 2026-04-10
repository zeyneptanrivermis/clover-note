using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers;

[Authorize]
[Route("api/[controller]")]
[ApiController]
public class FollowController : ControllerBase
{
    private readonly IFollowService _followService;

    public FollowController(IFollowService followService)
    {
        _followService = followService;
    }

    [HttpPost("{userId}")]
    public async Task<IActionResult> Follow(Guid userId)
    {
        return Ok(await _followService.FollowAsync(userId));
    }

    [HttpDelete("{userId}")]
    public async Task<IActionResult> Unfollow(Guid userId)
    {
        return Ok(await _followService.UnfollowAsync(userId));
    }

    [HttpGet("{userId}/followers")]
    public async Task<IActionResult> GetFollowers(Guid userId)
    {
        return Ok(await _followService.GetFollowersAsync(userId));
    }

    [HttpGet("{userId}/following")]
    public async Task<IActionResult> GetFollowing(Guid userId)
    {
        return Ok(await _followService.GetFollowingAsync(userId));
    }

    [HttpGet("{userId}/status")]
    public async Task<IActionResult> GetFollowStatus(Guid userId)
    {
        return Ok(await _followService.GetFollowStatusAsync(userId));
    }

    [HttpDelete("follower/{followerId}")]
    public async Task<IActionResult> RemoveFollower(Guid followerId)
    {
        return Ok(await _followService.RemoveFollowerAsync(followerId));
    }

    [HttpGet("pending")]
    public async Task<IActionResult> GetPendingRequests()
    {
        return Ok(await _followService.GetPendingRequestsAsync());
    }

    [HttpPut("{userId}/accept")]
    public async Task<IActionResult> AcceptFollowRequest(Guid userId)
    {
        return Ok(await _followService.AcceptFollowRequestAsync(userId));
    }

    [HttpDelete("{userId}/reject")]
    public async Task<IActionResult> RejectFollowRequest(Guid userId)
    {
        return Ok(await _followService.RejectFollowRequestAsync(userId));
    }
}
