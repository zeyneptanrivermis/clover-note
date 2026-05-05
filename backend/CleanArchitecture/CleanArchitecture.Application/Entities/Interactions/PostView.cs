using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Posts;
using System;

namespace CleanArchitecture.Core.Entities.Interactions;

public class PostView : BaseEntity
{
    public Guid PostId { get; set; }

    public Guid UserId { get; set; }

    public DateTime ViewedAt { get; set; }

    public Post Post { get; set; } = null!;

    public User User { get; set; } = null!;
}
