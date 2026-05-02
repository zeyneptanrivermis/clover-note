using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Interfaces.Notes;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class NotesController : ControllerBase
{
    private readonly INoteService _noteService;

    public NotesController(INoteService noteService)
    {
        _noteService = noteService;
    }

    [HttpGet]
    public async Task<IActionResult> GetMyNotes([FromQuery] Guid? repositoryId)
    {
        return Ok(await _noteService.GetMyNotesAsync(repositoryId));
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromForm] CreateNoteDto dto)
    {
        try
        {
            var result = await _noteService.CreateNoteAsync(dto);

            if (!result.Succeeded)
                return BadRequest(result);

            return Ok(result);
        }
        catch (Exception ex)
        {
            Console.WriteLine("CONTROLLER ERROR: " + ex.Message);
            return StatusCode(500, ex.Message);
        }
    }
    
    [HttpGet("{id}/open")]
    [Authorize]
    public async Task<IActionResult> GetById(Guid id)
    {
        var result = await _noteService.OpenNoteByIdAsync(id);

        if (!result.Succeeded)
            return BadRequest(result.Message);

        return Ok(result.Data);
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> Update(Guid id, [FromForm] UpdateNoteDto dto)
    {
        try
        {
            var result = await _noteService.UpdateNoteAsync(id, dto);

            if (!result.Succeeded)
                return BadRequest(result);

            return Ok(result);
        }
        catch (Exception ex)
        {
            Console.WriteLine("CONTROLLER ERROR: " + ex.Message);
            return StatusCode(500, ex.Message);
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var result = await _noteService.DeleteNoteAsync(id);

        if (!result.Succeeded)
        {
            // Community koruması mesajını 409 Conflict ile döndür
            if (result.Message?.Contains("community") == true)
                return Conflict(result);

            return BadRequest(result);
        }

        return Ok(result);
    }

    [HttpPost("{id}/share")]
    public async Task<IActionResult> ShareNote(Guid id, [FromBody] ShareNoteDto dto)
    {
        try
        {
            var result = await _noteService.ShareNoteAsync(id, dto);

            if (!result.Succeeded)
                return BadRequest(result);

            return Ok(result);
        }
        catch (Exception ex)
        {
            Console.WriteLine("CONTROLLER ERROR: " + ex.Message);
            return StatusCode(500, ex.Message);
        }
    }
    [HttpGet("user/{userId}")]
    public async Task<IActionResult> GetUserNotes(Guid userId)
    {
        return Ok(await _noteService.GetUserNotesAsync(userId));
    }

    [HttpPost("{id}/like")]
    public async Task<IActionResult> ToggleLike(Guid id)
    {
        return Ok(await _noteService.ToggleLikeAsync(id));
    }

    [HttpPost("{id}/view")]
    public async Task<IActionResult> RecordView(Guid id)
    {
        return Ok(await _noteService.RecordViewAsync(id));
    }

    [HttpGet("liked")]
    public async Task<IActionResult> GetLikedNotes()
    {
        return Ok(await _noteService.GetLikedNotesAsync());
    }

    [HttpGet("repository/{repositoryId}")]
    public async Task<IActionResult> GetRepositoryNotes(Guid repositoryId)
    {
        var result = await _noteService.GetRepositoryNotesAsync(repositoryId);
        if (!result.Succeeded)
            return BadRequest(result);
        return Ok(result);
    }

    [HttpGet("community/{communityId}")]
    public async Task<IActionResult> GetCommunityNotes(Guid communityId)
    {
        var result = await _noteService.GetCommunityNotesAsync(communityId);
        if (!result.Succeeded)
            return BadRequest(result);
        return Ok(result);
    }

    [HttpGet("search")]
    public async Task<IActionResult> Search([FromQuery] string query, [FromQuery] int pageNumber = 1, [FromQuery] int pageSize = 10)
    {
        var result = await _noteService.SearchNotesAsync(query, pageNumber, pageSize);
        return Ok(result);
    }
}
