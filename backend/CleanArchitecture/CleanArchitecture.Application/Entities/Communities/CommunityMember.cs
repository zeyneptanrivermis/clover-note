using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Communities;

public class CommunityMember
{
    public Guid CommunityId { get; set; }

    public Guid UserId { get; set; }

    public CommunityMemberRole Role { get; set; } = CommunityMemberRole.Member;

    public bool IsBanned { get; set; }

    public DateTime? BannedAt { get; set; }

    public string? BanReason { get; set; }

    public DateTime JoinedAt { get; set; }

    // Navigation properties
    public Auth.User User { get; set; } = null!;
    public Community Community { get; set; } = null!;
}
