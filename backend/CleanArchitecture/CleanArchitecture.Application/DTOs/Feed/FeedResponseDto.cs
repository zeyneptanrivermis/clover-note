using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.DTOs.Feed;

/// <summary>
/// Cursor-based paginated feed response.
/// Frontend, bir sonraki batch için <see cref="NextCursor"/> değerini
/// query string'e ekleyerek gönderir.
/// </summary>
public class FeedResponseDto
{
    public List<FeedNoteDto> Items { get; set; } = new();
    public List<FeedPostDto> Posts { get; set; } = new();

    /// <summary>
    /// Bir sonraki sayfayı çekmek için kullanılacak opaque cursor.
    /// Null ise daha fazla not yok demektir (son sayfa).
    /// </summary>
    public string? NextCursor { get; set; }

    /// <summary>Dönen eleman sayısı.</summary>
    public int Count => Items.Count;

    /// <summary>Daha fazla veri var mı?</summary>
    public bool HasMore => NextCursor != null;
}
