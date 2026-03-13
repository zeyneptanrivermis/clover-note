using System;

namespace CleanArchitecture.Core.Entities.Posts;

public class PostCommentLike
{
    public int UserId { get; set; }

    public int PostCommentId { get; set; }

    public DateTime CreatedAt { get; set; }
}
