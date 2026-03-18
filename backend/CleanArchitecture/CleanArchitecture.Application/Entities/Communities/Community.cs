using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Communities;

public class Community : AuditableEntity
{
    public Guid OwnerId { get; set; }

    public string Name { get; set; } = null!;

    public string Description { get; set; } = null!;

    public string? AvatarUrl { get; set; }

    public string Visibility { get; set; } = "public";

    public string Category { get; set; } = null!;

    public int MemberCount { get; set; }

    public bool IsActive { get; set; }

    public DateTime? DeletedAt { get; set; }

    public User Owner { get; set; } = null!;
}
