using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Repositories;

public class Repository : AuditableEntity
{
    public Guid OwnerId { get; set; }

    public string Name { get; set; } = null!;

    public string? Description { get; set; }

    public string Visibility { get; set; } = "private";

    public DateTime? DeletedAt { get; set; }

    public User Owner { get; set; } = null!;

    public ICollection<RepositoryMember> Members { get; set; }
        = new List<RepositoryMember>();

    public ICollection<RepositoryInvitation> Invitations { get; set; }
        = new List<RepositoryInvitation>();
}
