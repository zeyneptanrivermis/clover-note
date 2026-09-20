using System;

namespace CleanArchitecture.Core.DTOs.Social;

public class FollowUserDto
{
    public Guid UserId { get; set; }
    public string FullName { get; set; } = null!;
    public string? UserName { get; set; }
    public string? AvatarUrl { get; set; }
    public bool IsFollowing { get; set; }
    public bool IsPending { get; set; }
}
