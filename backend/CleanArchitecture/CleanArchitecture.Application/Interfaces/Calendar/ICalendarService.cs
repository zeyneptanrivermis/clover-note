using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Calendar;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Calendar;

public interface ICalendarService
{
    Task<Response<CalendarEventDto>> CreateEventAsync(CreateCalendarEventDto dto);
    Task<Response<CalendarEventDto>> UpdateEventAsync(Guid eventId, UpdateCalendarEventDto dto);
    Task<Response<bool>> DeleteEventAsync(Guid eventId);
    Task<Response<CalendarEventDto>> GetEventByIdAsync(Guid eventId);
    Task<Response<List<CalendarEventDto>>> GetEventsAsync(DateTime? startDate, DateTime? endDate, Guid? communityId);
    Task<Response<CalendarReminderDto>> AddReminderAsync(CreateCalendarReminderDto dto);
    Task<Response<bool>> DeleteReminderAsync(Guid reminderId);
    Task<Response<List<CalendarReminderDto>>> GetUpcomingRemindersAsync();
}
