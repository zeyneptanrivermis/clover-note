using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Interfaces.Notes;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class NotesController : ControllerBase
{
    private readonly INoteService _noteService;

    public NotesController(INoteService noteService)
    {
        _noteService = noteService;
    }
[HttpPost]
[Authorize]
public async Task<IActionResult> Create([FromForm] CreateNoteDto dto)
{
    try
    {
        var result = await _noteService.CreateNoteAsync(dto);

        if (!result.Succeeded)
            return BadRequest(result);

        return Ok(new { message = "test" });
    }
    catch (Exception ex)
    {
        Console.WriteLine("🔥 CONTROLLER ERROR:");
        Console.WriteLine(ex.Message);
        Console.WriteLine(ex.StackTrace);

        return StatusCode(500, ex.Message);
    }
}
}