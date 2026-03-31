using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.DTOs.User;

public class UserSearchResultDto
{
    public Guid Id { get; set; }
    public string FullName { get; set; } = null!;
    public string UserName { get; set; } = null!;
    public string? AvatarUrl { get; set; }
    public FollowStatus FollowStatus { get; set; }
}
