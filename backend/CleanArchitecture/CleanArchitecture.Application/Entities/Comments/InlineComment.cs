using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Notes;

namespace CleanArchitecture.Core.Entities.Comments;

public class InlineComment : AuditableEntity
{
    public Guid NoteId { get; set; }

    public Guid UserId { get; set; }

    public int LineNumber { get; set; }

    public int OffsetStart { get; set; }

    public int OffsetEnd { get; set; }

    public string Content { get; set; } = null!;

    public bool IsResolved { get; set; }

    public Note Note { get; set; } = null!;

    public User User { get; set; } = null!;
}
