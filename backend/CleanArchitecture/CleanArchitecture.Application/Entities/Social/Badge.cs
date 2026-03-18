using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Communities;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Social;

public class Badge : BaseEntity
{
    public string Name { get; set; } = null!;
    public string Description { get; set; } = null!;
    public string? IconUrl { get; set; }

    public Guid CommunityId { get; set; }
    public Community Community { get; set; } = null!;

    public ICollection<UserBadge> UserBadges { get; set; } = new List<UserBadge>();
}