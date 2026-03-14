using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Repositories;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Notes;

public class Note : AuditableEntity
{
    public Guid RepositoryId { get; set; }

    public Guid CreatorId { get; set; }

    public string Title { get; set; } = null!;

    public string FileUrl { get; set; } = null!;

    public string FileType { get; set; } = null!;

    public string Visibility { get; set; } = "private";

    public int ShareCount { get; set; }

    public DateTime? DeletedAt { get; set; }

    public Repository Repository { get; set; } = null!;

    public User Creator { get; set; } = null!;

    public ICollection<NoteVersion> Versions { get; set; }
        = new List<NoteVersion>();

    public ICollection<NoteTag> Tags { get; set; }
        = new List<NoteTag>();
}
