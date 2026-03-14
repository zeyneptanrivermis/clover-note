using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Communities;

public class CommunityMember
{
    public Guid CommunityId { get; set; }

    public Guid UserId { get; set; }

    public string Role { get; set; } = "member";

    public bool IsBanned { get; set; }

    public DateTime? BannedAt { get; set; }

    public string? BanReason { get; set; }

    public DateTime JoinedAt { get; set; }
}
