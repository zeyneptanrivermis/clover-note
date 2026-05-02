using System;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Interfaces.Activity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Activity;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class ActivityController : ControllerBase
{
    private readonly IActivityService _activityService;
    private readonly IUserContext _userContext;

    public ActivityController(IActivityService activityService, IUserContext userContext)
    {
        _activityService = activityService;
        _userContext = userContext;
    }

    /// <summary>Oturum açmış kullanıcının son aktivitelerini döner.</summary>
    [HttpGet("recent")]
    public async Task<IActionResult> GetRecent([FromQuery] int limit = 5)
    {
        var userId = _userContext.UserId;
        var activities = await _activityService.GetRecentActivitiesAsync(userId, limit);
        return Ok(new { data = activities });
    }

    /// <summary>Belirli bir kullanıcının son aktivitelerini döner (profil sayfası için).</summary>
    [HttpGet("user/{userId:guid}")]
    public async Task<IActionResult> GetUserActivity(Guid userId, [FromQuery] int limit = 5)
    {
        var activities = await _activityService.GetRecentActivitiesAsync(userId, limit);
        return Ok(new { data = activities });
    }
}
