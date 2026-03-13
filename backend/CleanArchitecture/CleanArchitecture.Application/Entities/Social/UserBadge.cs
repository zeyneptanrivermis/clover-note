using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Social;

public class UserBadge
{
    public int UserId { get; set; }

    public int BadgeId { get; set; }

    public User User { get; set; } = null!;

    public Badge Badge { get; set; } = null!;
}
