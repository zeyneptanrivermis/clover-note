using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Notes;

namespace CleanArchitecture.Core.Entities.Comments;

public class Comment : AuditableEntity, ISoftDeletable
{
    public Guid NoteId { get; set; }

    public Guid UserId { get; set; }

    public Guid? ParentCommentId { get; set; }

    public string Content { get; set; } = null!;

    public bool IsAnswer { get; set; }

    public bool IsAccepted { get; set; }

    public DateTime? DeletedAt { get; set; }

    public Note Note { get; set; } = null!;

    public User User { get; set; } = null!;
}
