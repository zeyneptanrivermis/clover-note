using System;

namespace CleanArchitecture.Core.Entities.Posts;

public class PostCommentLike
{
    public Guid UserId { get; set; }

    public Guid PostCommentId { get; set; }

    public DateTime CreatedAt { get; set; }

    // Navigation properties
    public Auth.User User { get; set; } = null!;
    public PostComment PostComment { get; set; } = null!;
}
