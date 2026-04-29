using System.Threading.Tasks;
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
}
