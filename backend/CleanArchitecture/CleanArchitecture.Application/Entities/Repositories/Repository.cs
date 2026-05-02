using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Repositories;

public class Repository : AuditableEntity, ISoftDeletable
{
    public Guid OwnerId { get; set; }

    /// <summary>Bu depo bir topluluğa bağlıysa dolu olur.</summary>
    public Guid? CommunityId { get; set; }

    public string Name { get; set; } = null!;

    public string? Description { get; set; }

    public VisibilityType Visibility { get; set; } = VisibilityType.Private;

    public string? Color { get; set; }

    public DateTime? DeletedAt { get; set; }

    public User Owner { get; set; } = null!;

    public Community? Community { get; set; }

    public ICollection<RepositoryMember> Members { get; set; }
        = new List<RepositoryMember>();

    public ICollection<RepositoryInvitation> Invitations { get; set; }
        = new List<RepositoryInvitation>();

    public ICollection<Note> Notes { get; set; }
        = new List<Note>();
}
