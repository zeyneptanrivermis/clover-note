using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Notes;

public class Note : AuditableEntity, ISoftDeletable
{
    public Guid? RepositoryId { get; set; }

    public Guid CreatorId { get; set; }

    public string Title { get; set; } = null!;

    public string FileUrl { get; set; } = null!;

    public string FileType { get; set; } = null!;

    public VisibilityType Visibility { get; set; } = VisibilityType.Private;

    public int ShareCount { get; set; }

    public DateTime? DeletedAt { get; set; }

    public Repository? Repository { get; set; } = null!;

    public User Creator { get; set; } = null!;

    public ICollection<NoteVersion> Versions { get; set; }
        = new List<NoteVersion>();

    public ICollection<NoteTag> Tags { get; set; }
        = new List<NoteTag>();
}
