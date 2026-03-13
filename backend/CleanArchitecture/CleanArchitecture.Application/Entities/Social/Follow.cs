using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Social;

public class Follow
{
    public int FollowerId { get; set; }

    public int FollowingId { get; set; }

    public User Follower { get; set; } = null!;

    public User Following { get; set; } = null!;
}
