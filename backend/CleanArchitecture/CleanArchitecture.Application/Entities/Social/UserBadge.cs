using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Social;

public class UserBadge
{
    public Guid UserId { get; set; }

    public Guid BadgeId { get; set; }

    public User User { get; set; } = null!;

    public Badge Badge { get; set; } = null!;
}
