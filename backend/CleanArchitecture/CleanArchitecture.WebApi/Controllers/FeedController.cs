using System.Threading.Tasks;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Feed;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class FeedController : ControllerBase
{
    private readonly IFeedService _feedService;

    public FeedController(IFeedService feedService)
    {
        _feedService = feedService;
    }

    /// <summary>
    /// Takip edilen kullanıcıların notlarını en yeniden eskiye, sayfalı olarak döner.
    /// </summary>
    /// <param name="cursor">
    /// Önceki yanıttan gelen NextCursor değeri.
    /// İlk istek için boş bırakın.
    /// </param>
    /// <param name="pageSize">Batch boyutu (varsayılan: 15, maks: 50).</param>
    [HttpGet]
    public async Task<IActionResult> GetFeed(
        [FromQuery] string? cursor = null,
        [FromQuery] int pageSize = 15)
    {
        var result = await _feedService.GetFollowingFeedAsync(cursor, pageSize);
        return Ok(result);
    }

    /// <summary>
    /// Global trending feed: son N günün en popüler herkese açık notlarını döner.
    /// </summary>
    /// <param name="sortBy">Sıralama türü: Trending (varsayılan), MostLiked, MostViewed.</param>
    /// <param name="withinDays">Kaç günlük veri dahil edilsin (varsayılan: 7, maks: 3650). Boş bırakılırsa tüm zamanlar gösterilir.</param>
    /// <param name="minLikeCount">Minimum beğeni sayısı filtresi. Boş bırakılırsa filtre uygulanmaz.</param>
    /// <param name="minViewCount">Minimum görüntülenme sayısı filtresi. Boş bırakılırsa filtre uygulanmaz.</param>
    /// <param name="page">Sayfa numarası, 1'den başlar.</param>
    /// <param name="pageSize">Sayfa boyutu (varsayılan: 20, maks: 50).</param>
    [HttpGet("trending")]
    public async Task<IActionResult> GetTrending(
        [FromQuery] FeedSortBy sortBy = FeedSortBy.Trending,
        [FromQuery] int? withinDays = 7,
        [FromQuery] int? minLikeCount = null,
        [FromQuery] int? minViewCount = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        var result = await _feedService.GetTrendingFeedAsync(sortBy, withinDays, minLikeCount, minViewCount, page, pageSize);
        return Ok(result);
    }

    /// <summary>
    /// "For You" feed: kullanıcının geçmiş beğenilerine dayalı kişisel öneriler.
    /// Tag benzerliği, sevilen creator'lar ve co-liker sinyalleri birleştirilerek skorlanır.
    /// Hiç beğeni yoksa son 30 günün trending notlarına fallback yapar.
    /// </summary>
    /// <param name="page">Sayfa numarası, 1'den başlar.</param>
    /// <param name="pageSize">Sayfa boyutu (varsayılan: 20, maks: 50).</param>
    [HttpGet("for-you")]
    public async Task<IActionResult> GetForYou(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        var result = await _feedService.GetForYouFeedAsync(page, pageSize);
        return Ok(result);
    }

    /// <summary>
    /// Kullanıcının üye olduğu toplulukların içeriklerini döner.
    /// Topluluk paylaşımları ve topluluk repolarındaki notlar dahil edilir.
    /// </summary>
    /// <param name="page">Sayfa numarası, 1'den başlar.</param>
    /// <param name="pageSize">Sayfa boyutu (varsayılan: 20, maks: 50).</param>
    [HttpGet("community")]
    public async Task<IActionResult> GetCommunityFeed(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        var result = await _feedService.GetCommunityFeedAsync(page, pageSize);
        return Ok(result);
    }
}
