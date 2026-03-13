using CleanArchitecture.Core.Entities.Common;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Social;

public class Badge : BaseEntity
{
    public string Name { get; set; } = null!;

    public string Description { get; set; } = null!;

    public string IconUrl { get; set; } = null!;

    public string Type { get; set; } = null!;

    public ICollection<UserBadge> UserBadges { get; set; }
        = new List<UserBadge>();
}
