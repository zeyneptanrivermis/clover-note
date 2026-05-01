using System;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Contribution;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class ContributionController : ControllerBase
{
    private readonly IContributionService _contributionService;
    private readonly IUserContext _userContext;

    public ContributionController(IContributionService contributionService, IUserContext userContext)
    {
        _contributionService = contributionService;
        _userContext = userContext;
    }

    [HttpGet("streak")]
    public async Task<IActionResult> GetMyStreak([FromQuery] int days = 90)
    {
        var userId = _userContext.UserId;
        var result = await _contributionService.GetStreakAsync(userId, days);
        return Ok(new { succeeded = true, data = result });
    }

    [HttpGet("{userId:guid}/streak")]
    public async Task<IActionResult> GetUserStreak(Guid userId, [FromQuery] int days = 90)
    {
        var result = await _contributionService.GetStreakAsync(userId, days);
        return Ok(new { succeeded = true, data = result });
    }
}
