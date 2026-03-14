using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Collections;

public class Collection : AuditableEntity
{
    public Guid UserId { get; set; }

    public string Name { get; set; } = null!;

    public bool IsPublic { get; set; }

    public User User { get; set; } = null!;

    public ICollection<CollectionNote> Notes { get; set; }
        = new List<CollectionNote>();
}
