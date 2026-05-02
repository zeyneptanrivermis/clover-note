// RepositoryController.cs
using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Service;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.API.Controllers;

[ApiController]
[Route("api/repositories")]
[Authorize]
public class RepositoryController : ControllerBase
{
    private readonly IRepositoryService _repositoryService;

    public RepositoryController(IRepositoryService repositoryService)
    {
        _repositoryService = repositoryService;
    }

    // GET api/repositories
    [HttpGet]
    public async Task<IActionResult> GetMyRepositories()
    {
        var repos = await _repositoryService.GetUserRepositoriesAsync();
        return Ok(repos);
    }

    // GET api/repositories/user/{userId}
    [HttpGet("user/{userId:guid}")]
    public async Task<IActionResult> GetUserRepositories(Guid userId)
    {
        var repos = await _repositoryService.GetOtherUserRepositoriesAsync(userId);
        return Ok(repos);
    }

    // GET api/repositories/{repositoryId}
    [HttpGet("{repositoryId:guid}")]
    public async Task<IActionResult> GetById(Guid repositoryId)
    {
        var repo = await _repositoryService.GetRepositoryByIdAsync(repositoryId);

        if (repo == null)
            return NotFound("Repository bulunamadı veya erişim yetkiniz yok.");

        return Ok(repo);
    }

    // POST api/repositories
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CreateRepositoryRequest request){
        var repo = await _repositoryService.CreateRepositoryAsync(
            request.Name,
            request.Description,
            request.Visibility,
            request.Color);

        return CreatedAtAction(nameof(GetById), new { repositoryId = repo.Id }, repo);
    }

    // PUT api/repositories/{repositoryId}
    [HttpPut("{repositoryId:guid}")]
    public async Task<IActionResult> Update(
        Guid repositoryId,
        [FromBody] UpdateRepositoryRequest request)
    {
        var result = await _repositoryService.UpdateRepositoryAsync(
            repositoryId,
            request.Name,
            request.Description,
            request.Visibility,
            request.Color);

        if (!result)
            return BadRequest("Güncelleme yapılamadı. Yetkiniz olmayabilir.");

        return Ok(new { message = "Repository başarıyla güncellendi." });
    }

    // DELETE api/repositories/{repositoryId}
    [HttpDelete("{repositoryId:guid}")]
    public async Task<IActionResult> Delete(Guid repositoryId)
    {
        var result = await _repositoryService.DeleteRepositoryAsync(repositoryId);

        if (!result)
            return BadRequest("Silme işlemi yapılamadı. Sadece Owner silebilir.");

        return Ok(new { message = "Repository başarıyla silindi." });
    }
    
    // GET api/repositories/community/{communityId}
    [HttpGet("community/{communityId:guid}")]
    public async Task<IActionResult> GetCommunityRepositories(Guid communityId)
    {
        var repos = await _repositoryService.GetCommunityRepositoriesAsync(communityId);
        return Ok(repos);
    }

    [HttpPost("{repositoryId:guid}/notes/{noteId:guid}")]
    public async Task<IActionResult> AddNote(Guid repositoryId, Guid noteId)
    {
        var result = await _repositoryService.AddNoteToRepositoryAsync(repositoryId, noteId);

        if (!result)
            return BadRequest("Not eklenemedi. Yetkiniz olmayabilir veya not zaten bu repoda olabilir.");

        return Ok(new { message = "Not başarıyla eklendi." });
    }
}

public record CreateRepositoryRequest(
    string Name,
    string? Description,
    VisibilityType Visibility,
    string? Color);

public record UpdateRepositoryRequest(
    string Name,
    string? Description,
    VisibilityType Visibility,
    string? Color);