using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Communities;

public class Community : AuditableEntity, ISoftDeletable
{
    public Guid OwnerId { get; set; }

    public string Name { get; set; } = null!;

    public string Description { get; set; } = null!;

    public string? AvatarUrl { get; set; }
    public string? BannerUrl { get; set; }
    public string? StoryUrl { get; set; }

    public VisibilityType Visibility { get; set; } = VisibilityType.Public;

    public CommunityCategory Category { get; set; }

    public int MemberCount { get; set; }

    public bool IsActive { get; set; }

    public DateTime? DeletedAt { get; set; }

    public User Owner { get; set; } = null!;
    
    public ICollection<CommunityRule> Rules { get; set; }
        = new List<CommunityRule>();
}
