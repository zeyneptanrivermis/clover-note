using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Posts;
using CleanArchitecture.Core.Interfaces.Posts;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Posts;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class PollsController : ControllerBase
{
    private readonly IPollService _pollService;

    public PollsController(IPollService pollService)
    {
        _pollService = pollService;
    }

    /// <summary>
    /// Yeni bir anket oluşturur.
    /// CommunityId null bırakılırsa kişisel anket olur.
    /// EndsAt null bırakılırsa anket süresiz açık kalır.
    /// </summary>
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreatePollStandaloneDto dto)
    {
        var result = await _pollService.CreatePollAsync(dto);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Tek bir anketi tüm seçenek ve oy bilgileriyle döner.</summary>
    [HttpGet("{postId}")]
    public async Task<IActionResult> GetById(Guid postId)
    {
        var result = await _pollService.GetPollByPostIdAsync(postId);
        return result.Succeeded ? Ok(result) : NotFound(result);
    }

    /// <summary>Bir community'nin anketlerini sayfalı döner.</summary>
    [HttpGet("community/{communityId}")]
    public async Task<IActionResult> GetCommunityPolls(
        Guid communityId,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        return Ok(await _pollService.GetCommunityPollsAsync(communityId, page, pageSize));
    }

    /// <summary>Bir kullanıcının oluşturduğu kişisel anketleri döner.</summary>
    [HttpGet("user/{userId}")]
    public async Task<IActionResult> GetUserPolls(
        Guid userId,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        return Ok(await _pollService.GetUserPollsAsync(userId, page, pageSize));
    }

    /// <summary>
    /// Ankete oy kullan ya da mevcut oyunu geri al (toggle).
    /// IsMultipleChoice = false ise OptionIds tek eleman içermeli.
    /// Kapalı (EndsAt geçmiş) ankete oy verilemez.
    /// </summary>
    [HttpPost("{postId}/vote")]
    public async Task<IActionResult> Vote(Guid postId, [FromBody] VotePollDto dto)
    {
        var result = await _pollService.VoteAsync(postId, dto);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>
    /// Anketi erken kapat (EndsAt = şimdi).
    /// Sadece anket sahibi veya community admin/moderatör yapabilir.
    /// </summary>
    [HttpPut("{postId}/close")]
    public async Task<IActionResult> Close(Guid postId)
    {
        var result = await _pollService.ClosePollAsync(postId);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }

    /// <summary>Anketi ve bağlı postunu siler.</summary>
    [HttpDelete("{postId}")]
    public async Task<IActionResult> Delete(Guid postId)
    {
        var result = await _pollService.DeletePollAsync(postId);
        return result.Succeeded ? Ok(result) : BadRequest(result);
    }
}
