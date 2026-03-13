using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Comments;

public class CommentLike
{
    public int UserId { get; set; }

    public int CommentId { get; set; }

    public DateTime CreatedAt { get; set; }
}
