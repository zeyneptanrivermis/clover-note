using System;
using System.Collections.Generic;
using CleanArchitecture.Core.DTOs.Payment;

namespace CleanArchitecture.Core.DTOs.Notes;

public class NoteListDto
{
    public Guid Id { get; set; }
    public string Title { get; set; } = null!;
    public string FileUrl { get; set; } = null!;
    public string FileType { get; set; } = null!;
    public string Visibility { get; set; } = null!;
    public Guid? RepositoryId { get; set; }
    public string? RepositoryName { get; set; }
    public Guid CreatorId { get; set; }
    public string? CreatorName { get; set; }
    public string? CreatorAvatarUrl { get; set; }
    public string? Description { get; set; }
    public DateTime CreatedAt { get; set; }
    public List<string> Tags { get; set; } = new();

    // Interaction stats
    public int LikeCount { get; set; }
    public int ViewCount { get; set; }
    public int CommentCount { get; set; }
    public bool IsLikedByMe { get; set; }
    public bool IsBookmarkedByMe { get; set; }

    // ── Ücretli Erişim ────────────────────────────────────────────────

    /// <summary>Bu not ücretli mi? True ise içerik kilitli olabilir.</summary>
    public bool IsPaid { get; set; }

    /// <summary>Mevcut kullanıcının bu nota erişimi var mı? (sahip, satın almış veya izin verilmiş)</summary>
    public bool HasAccess { get; set; }

    /// <summary>Fiyat bilgisi; IsPaid == true ise dolu olur.</summary>
    public ResourcePricingDto? Pricing { get; set; }
}
