using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Notes;

namespace CleanArchitecture.Core.Entities.Comments;

public class Comment : AuditableEntity
{
    public int NoteId { get; set; }

    public int UserId { get; set; }

    public int? ParentCommentId { get; set; }

    public string Content { get; set; } = null!;

    public bool IsAnswer { get; set; }

    public bool IsAccepted { get; set; }

    public bool IsDeleted { get; set; }

    public Note Note { get; set; } = null!;

    public User User { get; set; } = null!;
}
