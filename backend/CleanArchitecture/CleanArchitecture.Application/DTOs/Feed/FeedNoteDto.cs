using System;
using System.Collections.Generic;
using CleanArchitecture.Core.DTOs.Payment;

namespace CleanArchitecture.Core.DTOs.Feed;

public class FeedNoteDto
{
    public Guid Id { get; set; }
    public string Title { get; set; } = null!;
    public string FileUrl { get; set; } = null!;
    public string FileType { get; set; } = null!;
    public string Visibility { get; set; } = null!;
    public Guid? RepositoryId { get; set; }
    public string? RepositoryName { get; set; }
    public string? Description { get; set; }
    public DateTime CreatedAt { get; set; }
    public List<string> Tags { get; set; } = new();

    // Creator info
    public Guid CreatorId { get; set; }
    public string? CreatorName { get; set; }
    public string? CreatorUsername { get; set; }
    public string? CreatorAvatarUrl { get; set; }

    // Interaction stats
    public int LikeCount { get; set; }
    public int ViewCount { get; set; }
    public int CommentCount { get; set; }
    public bool IsLikedByMe { get; set; }

    // Paid access
    /// <summary>Bu not ücretli mi?</summary>
    public bool IsPaid { get; set; }

    /// <summary>Mevcut kullanıcının bu nota erişimi var mı?</summary>
    public bool HasAccess { get; set; }

    /// <summary>Fiyat bilgisi; IsPaid == true ise dolu olur.</summary>
    public ResourcePricingDto? Pricing { get; set; }
}
