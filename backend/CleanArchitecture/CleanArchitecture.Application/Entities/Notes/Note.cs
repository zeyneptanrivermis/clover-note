using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Comments;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Interactions;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Notes;

public class Note : AuditableEntity, ISoftDeletable
{
    public Guid? RepositoryId { get; set; }

    public Guid CreatorId { get; set; }

    public string Title { get; set; } = null!;

    public string? Description { get; set; }

    public string FileUrl { get; set; } = null!;

    public string FileType { get; set; } = null!;

    public VisibilityType Visibility { get; set; } = VisibilityType.Public;

    public int ShareCount { get; set; }

    public DateTime? DeletedAt { get; set; }
    public int ViewCount { get; set; }


    public Repository? Repository { get; set; } = null!;

    public User Creator { get; set; } = null!;

    public ICollection<NoteVersion> Versions { get; set; }
        = new List<NoteVersion>();

    public ICollection<NoteTag> Tags { get; set; }
        = new List<NoteTag>();

    public ICollection<NotePermission> Permissions { get; set; }
        = new List<NotePermission>();

    // Interaction navigations (for EF projection — no migration needed)
    public ICollection<NoteLike> Likes { get; set; }
        = new List<NoteLike>();

    public ICollection<NoteView> Views { get; set; }
        = new List<NoteView>();

    public ICollection<Comment> Comments { get; set; }
        = new List<Comment>();

    public ICollection<NoteBookmark> Bookmarks { get; set; }
        = new List<NoteBookmark>();
}
