using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Entities.Notes;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.Posts;

public class Post : AuditableEntity
{
    public Guid CommunityId { get; set; }

    public Guid UserId { get; set; }

    public string PostType { get; set; } = null!;

    public string Title { get; set; } = null!;

    public string? Content { get; set; }

    public string? ImageUrl { get; set; }

    public Guid? LinkedNoteId { get; set; }

    public bool IsPinned { get; set; }

    public bool IsDeleted { get; set; }

    public int LikeCount { get; set; }

    public int CommentCount { get; set; }

    public int ViewCount { get; set; }

    public Community Community { get; set; } = null!;

    public User User { get; set; } = null!;

    public Note? LinkedNote { get; set; }

    public ICollection<PostComment> Comments { get; set; }
        = new List<PostComment>();
}
