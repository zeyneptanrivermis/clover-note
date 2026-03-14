using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Comments;

public class CommentLike
{
    public Guid UserId { get; set; }

    public Guid CommentId { get; set; }

    public DateTime CreatedAt { get; set; }
}
