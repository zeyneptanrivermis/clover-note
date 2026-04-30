using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.DTOs.Collections;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace CleanArchitecture.WebApi.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class CollectionsController : ControllerBase
{
    private readonly ICollectionService _collectionService;
    private readonly IUserContext _userContext;

    public CollectionsController(ICollectionService collectionService, IUserContext userContext)
    {
        _collectionService = collectionService;
        _userContext = userContext;
    }

    private Guid GetUserId() => _userContext.UserId;

    [HttpGet]
    public async Task<IActionResult> GetMyCollections()
    {
        var collections = await _collectionService.GetUserCollectionsAsync(GetUserId());
        return Ok(collections.Select(c => new
        {
            id = c.Id,
            name = c.Name,
            isPublic = c.IsPublic,
            noteCount = c.Notes.Count,
            previews = c.Notes.Take(4).Select(n => n.Note.FileUrl).ToList()
        }));
    }

    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateCollectionDto dto)
    {
        var id = await _collectionService.CreateCollectionAsync(GetUserId(), dto.Name, dto.IsPublic);
        return Ok(new { id, message = "Collection created successfully" });
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var result = await _collectionService.DeleteCollectionAsync(GetUserId(), id);
        if (!result) return NotFound();
        return Ok(new { message = "Collection deleted successfully" });
    }

    [HttpGet("{id}/notes")]
    public async Task<IActionResult> GetNotes(Guid id)
    {
        var notes = await _collectionService.GetCollectionNotesAsync(id);
        return Ok(notes.Select(cn => new
        {
            id = cn.Note.Id,
            title = cn.Note.Title,
            description = cn.Note.Description,
            fileUrl = cn.Note.FileUrl,
            creator = new
            {
                id = cn.Note.Creator.Id,
                name = cn.Note.Creator.Name,
                surname = cn.Note.Creator.Surname
            },
            addedAt = cn.AddedAt
        }));
    }

    [HttpPost("{id}/notes/{noteId}")]
    public async Task<IActionResult> AddNote(Guid id, Guid noteId)
    {
        var result = await _collectionService.AddNoteToCollectionAsync(GetUserId(), id, noteId);
        if (!result) return BadRequest(new { message = "Failed to add note to collection" });
        return Ok(new { message = "Note added to collection successfully" });
    }

    [HttpDelete("{id}/notes/{noteId}")]
    public async Task<IActionResult> RemoveNote(Guid id, Guid noteId)
    {
        var result = await _collectionService.RemoveNoteFromCollectionAsync(GetUserId(), id, noteId);
        if (!result) return NotFound();
        return Ok(new { message = "Note removed from collection successfully" });
    }
}
