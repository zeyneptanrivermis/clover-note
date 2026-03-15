using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.Entities.Social;

public class UserBadge : BaseEntity
{
    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
    public SystemBadge? SystemBadge { get; set; }

    public Guid? BadgeId { get; set; }
    public Badge? Badge { get; set; }

    public DateTime AwardedAt { get; set; } = DateTime.UtcNow;

    public Guid? AwardedBy { get; set; }
}
