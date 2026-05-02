using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Feed;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Feed;

public interface IFeedService
{
    /// <summary>
    /// Takip edilen kullanıcıların notlarını en yeniden eskiye, batch'ler halinde döner.
    /// </summary>
    /// <param name="cursor">
    /// Önceki yanıttan gelen opaque cursor değeri.
    /// İlk istek için null bırakılır.
    /// </param>
    /// <param name="pageSize">Bir batch'te kaç not döneceği (varsayılan: 15, maks: 50).</param>
    Task<Response<FeedResponseDto>> GetFollowingFeedAsync(string? cursor, int pageSize = 15);

    /// <summary>
    /// Son <paramref name="withinDays"/> gün içindeki herkese açık notları,
    /// seçilen sıralamaya göre sayfalı olarak döner.
    /// </summary>
    Task<Response<TrendingFeedResponseDto>> GetTrendingFeedAsync(
        FeedSortBy sortBy = FeedSortBy.Trending,
        int? withinDays = 7,
        int? minLikeCount = null,
        int? minViewCount = null,
        int page = 1,
        int pageSize = 20);

    /// <summary>
    /// "For You" feed: kullanıcının geçmiş beğenilerine dayalı kişisel öneriler.
    /// Üç sinyal: ortak tag'ler, sevilen creator'lar, co-liker'ların beğenileri.
    /// </summary>
    Task<Response<TrendingFeedResponseDto>> GetForYouFeedAsync(
        int page = 1,
        int pageSize = 20);

    /// <summary>
    /// Kullanıcının üye olduğu toplulukların içeriklerini döner.
    /// Topluluk paylaşımları ve topluluk repolarındaki notlar dahil edilir.
    /// </summary>
    Task<Response<TrendingFeedResponseDto>> GetCommunityFeedAsync(
        int page = 1,
        int pageSize = 20);
}
