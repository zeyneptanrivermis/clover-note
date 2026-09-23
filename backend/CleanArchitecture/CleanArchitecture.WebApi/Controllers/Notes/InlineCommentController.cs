using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Comments;
using CleanArchitecture.Core.Interfaces.Notes;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Notes;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class InlineCommentController : ControllerBase
{
    private readonly IInlineCommentService _inlineCommentService;

    public InlineCommentController(IInlineCommentService inlineCommentService)
    {
        _inlineCommentService = inlineCommentService;
    }

    [HttpPost]
    public async Task<IActionResult> AddInlineComment([FromBody] CreateInlineCommentDto dto)
    {
        var result = await _inlineCommentService.AddInlineCommentAsync(dto);
        return Ok(result);
    }

    [HttpGet("note/{noteId}")]
    public async Task<IActionResult> GetInlineComments(Guid noteId, [FromQuery] int? lineNumber)
    {
        var result = await _inlineCommentService.GetInlineCommentsByNoteIdAsync(noteId, lineNumber);
        return Ok(result);
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateInlineComment(Guid id, [FromBody] UpdateInlineCommentDto dto)
    {
        var result = await _inlineCommentService.UpdateInlineCommentAsync(id, dto);
        return Ok(result);
    }

    [HttpPut("{id}/resolve")]
    public async Task<IActionResult> ResolveInlineComment(Guid id)
    {
        var result = await _inlineCommentService.ResolveInlineCommentAsync(id);
        return Ok(result);
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteInlineComment(Guid id)
    {
        var result = await _inlineCommentService.DeleteInlineCommentAsync(id);
        return Ok(result);
    }
}
