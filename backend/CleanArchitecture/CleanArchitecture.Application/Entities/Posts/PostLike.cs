using CleanArchitecture.Core.Entities.Auth;
using System;

namespace CleanArchitecture.Core.Entities.Posts;

public class PostLike
{
    public Guid UserId { get; set; }

    public Guid PostId { get; set; }

    public DateTime CreatedAt { get; set; }

    public User User { get; set; } = null!;

    public Post Post { get; set; } = null!;
}
