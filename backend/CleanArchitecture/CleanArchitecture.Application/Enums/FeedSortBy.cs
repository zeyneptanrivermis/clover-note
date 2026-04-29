namespace CleanArchitecture.Core.Enums;

public enum FeedSortBy
{
    /// <summary>Son N günün en çok beğenilen notları.</summary>
    MostLiked,

    /// <summary>Son N günün en çok görüntülenen notları.</summary>
    MostViewed,

    /// <summary>Ağırlıklı skor: (beğeni × 2) + görüntüleme</summary>
    Trending
}
