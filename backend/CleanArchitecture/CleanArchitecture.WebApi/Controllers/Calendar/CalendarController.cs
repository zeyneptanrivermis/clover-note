using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Calendar;
using CleanArchitecture.Core.Interfaces.Calendar;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Calendar;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class CalendarController : ControllerBase
{
    private readonly ICalendarService _calendarService;

    public CalendarController(ICalendarService calendarService)
    {
        _calendarService = calendarService;
    }

    [HttpPost("events")]
    public async Task<IActionResult> CreateEvent([FromBody] CreateCalendarEventDto dto)
    {
        var result = await _calendarService.CreateEventAsync(dto);
        return Ok(result);
    }

    [HttpGet("events")]
    public async Task<IActionResult> GetEvents([FromQuery] DateTime? startDate, [FromQuery] DateTime? endDate, [FromQuery] Guid? communityId)
    {
        var result = await _calendarService.GetEventsAsync(startDate, endDate, communityId);
        return Ok(result);
    }

    [HttpGet("events/{id}")]
    public async Task<IActionResult> GetEventById(Guid id)
    {
        var result = await _calendarService.GetEventByIdAsync(id);
        return Ok(result);
    }

    [HttpPut("events/{id}")]
    public async Task<IActionResult> UpdateEvent(Guid id, [FromBody] UpdateCalendarEventDto dto)
    {
        var result = await _calendarService.UpdateEventAsync(id, dto);
        return Ok(result);
    }

    [HttpDelete("events/{id}")]
    public async Task<IActionResult> DeleteEvent(Guid id)
    {
        var result = await _calendarService.DeleteEventAsync(id);
        return Ok(result);
    }

    [HttpPost("reminders")]
    public async Task<IActionResult> AddReminder([FromBody] CreateCalendarReminderDto dto)
    {
        var result = await _calendarService.AddReminderAsync(dto);
        return Ok(result);
    }

    [HttpDelete("reminders/{id}")]
    public async Task<IActionResult> DeleteReminder(Guid id)
    {
        var result = await _calendarService.DeleteReminderAsync(id);
        return Ok(result);
    }

    [HttpGet("reminders/upcoming")]
    public async Task<IActionResult> GetUpcomingReminders()
    {
        var result = await _calendarService.GetUpcomingRemindersAsync();
        return Ok(result);
    }
}
