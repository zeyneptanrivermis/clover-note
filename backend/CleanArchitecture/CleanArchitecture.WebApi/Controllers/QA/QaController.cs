using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.QA;
using CleanArchitecture.Core.Interfaces.QA;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.QA;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class QaController : ControllerBase
{
    private readonly IQaService _qaService;

    public QaController(IQaService qaService)
    {
        _qaService = qaService;
    }

    [HttpPost("answers")]
    public async Task<IActionResult> AddAnswer([FromBody] CreateQaAnswerDto dto)
    {
        var result = await _qaService.AddAnswerAsync(dto);
        return Ok(result);
    }

    [HttpGet("posts/{postId}/answers")]
    public async Task<IActionResult> GetAnswersByPostId(Guid postId)
    {
        var result = await _qaService.GetAnswersByPostIdAsync(postId);
        return Ok(result);
    }

    [HttpPut("answers/{id}")]
    public async Task<IActionResult> UpdateAnswer(Guid id, [FromBody] UpdateQaAnswerDto dto)
    {
        var result = await _qaService.UpdateAnswerAsync(id, dto);
        return Ok(result);
    }

    [HttpDelete("answers/{id}")]
    public async Task<IActionResult> DeleteAnswer(Guid id)
    {
        var result = await _qaService.DeleteAnswerAsync(id);
        return Ok(result);
    }

    [HttpPost("answers/{id}/vote")]
    public async Task<IActionResult> VoteAnswer(Guid id, [FromBody] VoteQaAnswerDto dto)
    {
        var result = await _qaService.VoteAnswerAsync(id, dto.VoteValue);
        return Ok(result);
    }

    [HttpPost("answers/{id}/accept")]
    public async Task<IActionResult> AcceptAnswer(Guid id)
    {
        var result = await _qaService.AcceptAnswerAsync(id);
        return Ok(result);
    }
}
