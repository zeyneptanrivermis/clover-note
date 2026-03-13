using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Posts;

public class PostComment : AuditableEntity
{
    public int PostId { get; set; }

    public int UserId { get; set; }

    public int? ParentCommentId { get; set; }

    public string Content { get; set; } = null!;

    public bool IsAnswer { get; set; }

    public bool IsAccepted { get; set; }

    public bool IsDeleted { get; set; }

    public Post Post { get; set; } = null!;

    public User User { get; set; } = null!;
}
