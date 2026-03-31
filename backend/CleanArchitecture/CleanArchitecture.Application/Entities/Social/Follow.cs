using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.Entities.Social;

public class Follow
{
    public Guid FollowerId { get; set; }

    public Guid FollowingId { get; set; }

    public User Follower { get; set; } = null!;

    public User Following { get; set; } = null!;

    public FollowStatus Status { get; set; } = FollowStatus.Following;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
