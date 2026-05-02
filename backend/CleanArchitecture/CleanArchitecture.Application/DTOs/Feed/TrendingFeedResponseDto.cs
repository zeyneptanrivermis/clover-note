using System.Collections.Generic;

namespace CleanArchitecture.Core.DTOs.Feed;

/// <summary>
/// Global trending feed response (offset-based pagination).
/// </summary>
public class TrendingFeedResponseDto
{
    public List<FeedNoteDto> Items { get; set; } = new();
    public List<FeedPostDto> Posts { get; set; } = new();

    /// <summary>Toplam eşleşen not sayısı (UI'da "X sonuç" göstermek için).</summary>
    public int TotalCount { get; set; }

    /// <summary>Mevcut sayfa numarası (1-indexed).</summary>
    public int Page { get; set; }

    /// <summary>Sayfa boyutu.</summary>
    public int PageSize { get; set; }

    /// <summary>Toplam sayfa sayısı.</summary>
    public int TotalPages => PageSize > 0 ? (TotalCount + PageSize - 1) / PageSize : 0;

    /// <summary>Daha fazla sayfa var mı?</summary>
    public bool HasMore => Page < TotalPages;
}
