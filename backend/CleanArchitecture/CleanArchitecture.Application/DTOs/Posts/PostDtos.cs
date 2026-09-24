using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Posts;

// ── Create ────────────────────────────────────────────────────────────────────

public class CreatePostDto
{
    /// <summary>Post başlığı.</summary>
    public string Title { get; set; } = null!;

    /// <summary>Metin içeriği (PostType.Standard için zorunlu).</summary>
    public string? Content { get; set; }

    /// <summary>Bağlı not (opsiyonel).</summary>
    public Guid? LinkedNoteId { get; set; }

    /// <summary>Community'ye ait post ise community ID. Null ise kullanıcı postu.</summary>
    public Guid? CommunityId { get; set; }

    /// <summary>Post türü (Standard, Poll). Varsayılan: Standard.</summary>
    public PostType PostType { get; set; } = PostType.Standard;

    /// <summary>Poll ise seçenekler ve ayarlar (PostType.Poll zorunlu).</summary>
    public CreatePollDto? Poll { get; set; }
}

public class CreatePollDto
{
    public string Question { get; set; } = null!;
    public bool IsMultipleChoice { get; set; }
    public DateTime? EndsAt { get; set; }
    public List<string> Options { get; set; } = new();
}

// ── Update ────────────────────────────────────────────────────────────────────

public class UpdatePostDto
{
    public string? Title { get; set; }
    public string? Content { get; set; }
}

// ── Response ──────────────────────────────────────────────────────────────────

public class PostDto
{
    public Guid Id { get; set; }
    public string Title { get; set; } = null!;
    public string? Content { get; set; }
    public string? ImageUrl { get; set; }
    public PostType PostType { get; set; }
    public bool IsPinned { get; set; }
    public DateTime CreatedAt { get; set; }

    // Stats
    public int LikeCount { get; set; }
    public int CommentCount { get; set; }
    public int ViewCount { get; set; }
    public bool IsLikedByMe { get; set; }

    // Author
    public Guid AuthorId { get; set; }
    public string? AuthorName { get; set; }
    public string? AuthorUsername { get; set; }
    public string? AuthorAvatarUrl { get; set; }

    // Community (null = kişisel post)
    public Guid? CommunityId { get; set; }
    public string? CommunityName { get; set; }

    // Linked note (opsiyonel)
    public Guid? LinkedNoteId { get; set; }
    public string? LinkedNoteTitle { get; set; }

    // Poll (PostType.Poll ise dolu)
    public PollDto? Poll { get; set; }
}

public class PollDto
{
    public Guid Id { get; set; }
    public string Question { get; set; } = null!;
    public bool IsMultipleChoice { get; set; }
    public DateTime? EndsAt { get; set; }
    public bool IsExpired => EndsAt.HasValue && EndsAt.Value < DateTime.UtcNow;
    public int TotalVotes { get; set; }
    public List<PollOptionDto> Options { get; set; } = new();
    public List<Guid> MyVotedOptionIds { get; set; } = new();
}

public class PollOptionDto
{
    public Guid Id { get; set; }
    public string OptionText { get; set; } = null!;
    public int VoteCount { get; set; }
    public double Percentage { get; set; }
}

public class PostCommentDto
{
    public Guid Id { get; set; }
    public Guid PostId { get; set; }
    public Guid? ParentCommentId { get; set; }
    public string Content { get; set; } = null!;
    public DateTime CreatedAt { get; set; }
    public int LikeCount { get; set; }
    public bool IsLikedByMe { get; set; }
    public Guid AuthorId { get; set; }
    public string? AuthorName { get; set; }
    public string? AuthorUsername { get; set; }
    public string? AuthorAvatarUrl { get; set; }
    public List<PostCommentDto> Replies { get; set; } = new();
}

public class CreatePostCommentDto
{
    public string Content { get; set; } = null!;
    public Guid? ParentCommentId { get; set; }
}

public class VotePollDto
{
    /// <summary>Seçilen option ID'leri. IsMultipleChoice == false ise tek eleman olmalı.</summary>
    public List<Guid> OptionIds { get; set; } = new();
}

public class CreateReportRequest
{
    public string Reason { get; set; } = null!;
}
