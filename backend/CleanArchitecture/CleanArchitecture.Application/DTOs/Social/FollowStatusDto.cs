using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.DTOs.Social;

public class FollowStatusDto
{
    public Guid UserId { get; set; }
    public bool IsFollowing { get; set; }
    public FollowStatus Status { get; set; }
    public int FollowerCount { get; set; }
    public int FollowingCount { get; set; }
}
