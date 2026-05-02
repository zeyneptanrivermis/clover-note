using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Entities.Polls;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Posts;

public class Post : AuditableEntity, ISoftDeletable
{
    /// <summary>null ise post bir community'ye değil kullanıcıya aittir.</summary>
    public Guid? CommunityId { get; set; }

    public Guid UserId { get; set; }

    public PostType PostType { get; set; } = PostType.Standard;

    public string Title { get; set; } = null!;

    public string? Content { get; set; }

    public string? ImageUrl { get; set; }

    public Guid? LinkedNoteId { get; set; }

    public bool IsPinned { get; set; }

    public DateTime? DeletedAt { get; set; }

    public int LikeCount { get; set; }

    public int CommentCount { get; set; }

    public int ViewCount { get; set; }

    public Community? Community { get; set; }

    public User User { get; set; } = null!;

    public Note? LinkedNote { get; set; }

    public Poll? Poll { get; set; }
    
    public ICollection<PostComment> Comments { get; set; }
        = new List<PostComment>();
}
