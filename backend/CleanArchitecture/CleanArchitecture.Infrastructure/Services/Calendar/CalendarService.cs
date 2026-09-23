using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Calendar;
using CleanArchitecture.Core.Entities.Calendar;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Core.Interfaces.Calendar;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Calendar;

public class CalendarService : ICalendarService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IUserContext _userContext;

    public CalendarService(ApplicationDbContext dbContext, IUserContext userContext)
    {
        _dbContext = dbContext;
        _userContext = userContext;
    }

    public async Task<Response<CalendarEventDto>> CreateEventAsync(CreateCalendarEventDto dto)
    {
        var userId = _userContext.UserId;

        if (dto.EndAt < dto.StartAt)
        {
            throw new BusinessRuleException("Event end time cannot be earlier than start time.");
        }

        // If it's a community event, check membership
        if (dto.CommunityId.HasValue)
        {
            var isMember = await _dbContext.CommunityMembers
                .AnyAsync(cm => cm.CommunityId == dto.CommunityId.Value && cm.UserId == userId && !cm.IsBanned);

            if (!isMember)
            {
                throw new ForbiddenException("You must be an active member of the community to create calendar events in it.");
            }
        }

        var calendarEvent = new CalendarEvent
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            CommunityId = dto.CommunityId,
            RepositoryId = dto.RepositoryId,
            NoteId = dto.NoteId,
            Title = dto.Title.Trim(),
            Description = dto.Description,
            EventType = string.IsNullOrWhiteSpace(dto.EventType) ? "General" : dto.EventType.Trim(),
            ColorCode = dto.ColorCode,
            IsRecurring = dto.IsRecurring,
            RecurrenceRule = dto.RecurrenceRule,
            IsCommunityEvent = dto.IsCommunityEvent,
            StartAt = dto.StartAt,
            EndAt = dto.EndAt
        };

        _dbContext.CalendarEvents.Add(calendarEvent);

        if (dto.RemindBeforeMinutes != null && dto.RemindBeforeMinutes.Any())
        {
            foreach (var minutes in dto.RemindBeforeMinutes)
            {
                var remindAt = calendarEvent.StartAt.AddMinutes(-minutes);
                var reminder = new CalendarReminder
                {
                    Id = Guid.NewGuid(),
                    EventId = calendarEvent.Id,
                    UserId = userId,
                    RemindBeforeMinutes = minutes,
                    RemindAt = remindAt,
                    IsSent = false,
                    IsSnoozed = false
                };
                _dbContext.CalendarReminders.Add(reminder);
            }
        }

        await _dbContext.SaveChangesAsync();

        var resultDto = await MapToDtoAsync(calendarEvent);
        return new Response<CalendarEventDto>(resultDto, "Calendar event created successfully.");
    }

    public async Task<Response<CalendarEventDto>> UpdateEventAsync(Guid eventId, UpdateCalendarEventDto dto)
    {
        var userId = _userContext.UserId;

        var calendarEvent = await _dbContext.CalendarEvents
            .FirstOrDefaultAsync(e => e.Id == eventId);

        if (calendarEvent == null)
        {
            throw new NotFoundException(nameof(CalendarEvent), eventId);
        }

        if (calendarEvent.UserId != userId)
        {
            throw new ForbiddenException("You are not authorized to update this event.");
        }

        if (dto.Title != null)
            calendarEvent.Title = dto.Title.Trim();

        if (dto.Description != null)
            calendarEvent.Description = dto.Description;

        if (dto.EventType != null)
            calendarEvent.EventType = dto.EventType.Trim();

        if (dto.ColorCode != null)
            calendarEvent.ColorCode = dto.ColorCode;

        if (dto.IsRecurring.HasValue)
            calendarEvent.IsRecurring = dto.IsRecurring.Value;

        if (dto.RecurrenceRule != null)
            calendarEvent.RecurrenceRule = dto.RecurrenceRule;

        if (dto.IsCommunityEvent.HasValue)
            calendarEvent.IsCommunityEvent = dto.IsCommunityEvent.Value;

        if (dto.StartAt.HasValue)
            calendarEvent.StartAt = dto.StartAt.Value;

        if (dto.EndAt.HasValue)
            calendarEvent.EndAt = dto.EndAt.Value;

        if (calendarEvent.EndAt < calendarEvent.StartAt)
        {
            throw new BusinessRuleException("Event end time cannot be earlier than start time.");
        }

        if (dto.CommunityId.HasValue)
            calendarEvent.CommunityId = dto.CommunityId;

        if (dto.RepositoryId.HasValue)
            calendarEvent.RepositoryId = dto.RepositoryId;

        if (dto.NoteId.HasValue)
            calendarEvent.NoteId = dto.NoteId;

        calendarEvent.LastModified = DateTime.UtcNow;

        await _dbContext.SaveChangesAsync();

        var resultDto = await MapToDtoAsync(calendarEvent);
        return new Response<CalendarEventDto>(resultDto, "Calendar event updated successfully.");
    }

    public async Task<Response<bool>> DeleteEventAsync(Guid eventId)
    {
        var userId = _userContext.UserId;

        var calendarEvent = await _dbContext.CalendarEvents
            .FirstOrDefaultAsync(e => e.Id == eventId);

        if (calendarEvent == null)
        {
            throw new NotFoundException(nameof(CalendarEvent), eventId);
        }

        if (calendarEvent.UserId != userId)
        {
            throw new ForbiddenException("You are not authorized to delete this event.");
        }

        var reminders = await _dbContext.CalendarReminders
            .Where(r => r.EventId == eventId)
            .ToListAsync();

        _dbContext.CalendarReminders.RemoveRange(reminders);
        _dbContext.CalendarEvents.Remove(calendarEvent);

        await _dbContext.SaveChangesAsync();
        return new Response<bool>(true, "Calendar event deleted successfully.");
    }

    public async Task<Response<CalendarEventDto>> GetEventByIdAsync(Guid eventId)
    {
        var userId = _userContext.UserId;

        var calendarEvent = await _dbContext.CalendarEvents
            .Include(e => e.User)
            .Include(e => e.Community)
            .Include(e => e.Note)
            .FirstOrDefaultAsync(e => e.Id == eventId);

        if (calendarEvent == null)
        {
            throw new NotFoundException(nameof(CalendarEvent), eventId);
        }

        if (calendarEvent.UserId != userId && calendarEvent.CommunityId.HasValue)
        {
            var isMember = await _dbContext.CommunityMembers
                .AnyAsync(cm => cm.CommunityId == calendarEvent.CommunityId.Value && cm.UserId == userId && !cm.IsBanned);

            if (!isMember)
            {
                throw new ForbiddenException("You do not have access to this event.");
            }
        }
        else if (calendarEvent.UserId != userId)
        {
            throw new ForbiddenException("You do not have access to this event.");
        }

        var resultDto = await MapToDtoAsync(calendarEvent);
        return new Response<CalendarEventDto>(resultDto);
    }

    public async Task<Response<List<CalendarEventDto>>> GetEventsAsync(DateTime? startDate, DateTime? endDate, Guid? communityId)
    {
        var userId = _userContext.UserId;

        var query = _dbContext.CalendarEvents
            .Include(e => e.User)
            .Include(e => e.Community)
            .Include(e => e.Note)
            .AsQueryable();

        if (communityId.HasValue)
        {
            var isMember = await _dbContext.CommunityMembers
                .AnyAsync(cm => cm.CommunityId == communityId.Value && cm.UserId == userId && !cm.IsBanned);

            if (!isMember)
            {
                throw new ForbiddenException("You are not a member of this community.");
            }

            query = query.Where(e => e.CommunityId == communityId.Value);
        }
        else
        {
            var userCommunityIds = await _dbContext.CommunityMembers
                .Where(cm => cm.UserId == userId && !cm.IsBanned)
                .Select(cm => cm.CommunityId)
                .ToListAsync();

            query = query.Where(e => e.UserId == userId || (e.CommunityId.HasValue && userCommunityIds.Contains(e.CommunityId.Value) && e.IsCommunityEvent));
        }

        if (startDate.HasValue)
        {
            query = query.Where(e => e.EndAt >= startDate.Value);
        }

        if (endDate.HasValue)
        {
            query = query.Where(e => e.StartAt <= endDate.Value);
        }

        var events = await query
            .OrderBy(e => e.StartAt)
            .ToListAsync();

        var eventIds = events.Select(e => e.Id).ToList();
        var reminders = await _dbContext.CalendarReminders
            .Where(r => eventIds.Contains(r.EventId) && r.UserId == userId)
            .ToListAsync();

        var reminderLookup = reminders.ToLookup(r => r.EventId);

        var dtos = events.Select(e => new CalendarEventDto
        {
            Id = e.Id,
            UserId = e.UserId,
            UserName = e.User != null ? $"{e.User.Name} {e.User.Surname}".Trim() : null,
            CommunityId = e.CommunityId,
            CommunityName = e.Community?.Name,
            RepositoryId = e.RepositoryId,
            NoteId = e.NoteId,
            NoteTitle = e.Note?.Title,
            Title = e.Title,
            Description = e.Description,
            EventType = e.EventType,
            ColorCode = e.ColorCode,
            IsRecurring = e.IsRecurring,
            RecurrenceRule = e.RecurrenceRule,
            IsCommunityEvent = e.IsCommunityEvent,
            StartAt = e.StartAt,
            EndAt = e.EndAt,
            Created = e.Created,
            Reminders = reminderLookup[e.Id].Select(r => new CalendarReminderDto
            {
                Id = r.Id,
                EventId = r.EventId,
                UserId = r.UserId,
                RemindBeforeMinutes = r.RemindBeforeMinutes,
                IsSent = r.IsSent,
                IsSnoozed = r.IsSnoozed,
                SnoozeMinutes = r.SnoozeMinutes,
                RemindAt = r.RemindAt
            }).ToList()
        }).ToList();

        return new Response<List<CalendarEventDto>>(dtos);
    }

    public async Task<Response<CalendarReminderDto>> AddReminderAsync(CreateCalendarReminderDto dto)
    {
        var userId = _userContext.UserId;

        var calendarEvent = await _dbContext.CalendarEvents
            .FirstOrDefaultAsync(e => e.Id == dto.EventId);

        if (calendarEvent == null)
        {
            throw new NotFoundException(nameof(CalendarEvent), dto.EventId);
        }

        var remindAt = calendarEvent.StartAt.AddMinutes(-dto.RemindBeforeMinutes);

        var reminder = new CalendarReminder
        {
            Id = Guid.NewGuid(),
            EventId = dto.EventId,
            UserId = userId,
            RemindBeforeMinutes = dto.RemindBeforeMinutes,
            RemindAt = remindAt,
            IsSent = false,
            IsSnoozed = false
        };

        _dbContext.CalendarReminders.Add(reminder);
        await _dbContext.SaveChangesAsync();

        var reminderDto = new CalendarReminderDto
        {
            Id = reminder.Id,
            EventId = reminder.EventId,
            UserId = reminder.UserId,
            RemindBeforeMinutes = reminder.RemindBeforeMinutes,
            IsSent = reminder.IsSent,
            IsSnoozed = reminder.IsSnoozed,
            SnoozeMinutes = reminder.SnoozeMinutes,
            RemindAt = reminder.RemindAt
        };

        return new Response<CalendarReminderDto>(reminderDto, "Reminder added successfully.");
    }

    public async Task<Response<bool>> DeleteReminderAsync(Guid reminderId)
    {
        var userId = _userContext.UserId;

        var reminder = await _dbContext.CalendarReminders
            .FirstOrDefaultAsync(r => r.Id == reminderId);

        if (reminder == null)
        {
            throw new NotFoundException(nameof(CalendarReminder), reminderId);
        }

        if (reminder.UserId != userId)
        {
            throw new ForbiddenException("You are not authorized to delete this reminder.");
        }

        _dbContext.CalendarReminders.Remove(reminder);
        await _dbContext.SaveChangesAsync();
        return new Response<bool>(true, "Reminder deleted successfully.");
    }

    public async Task<Response<List<CalendarReminderDto>>> GetUpcomingRemindersAsync()
    {
        var userId = _userContext.UserId;
        var now = DateTime.UtcNow;
        var next24Hours = now.AddHours(24);

        var reminders = await _dbContext.CalendarReminders
            .Where(r => r.UserId == userId && !r.IsSent && r.RemindAt >= now && r.RemindAt <= next24Hours)
            .OrderBy(r => r.RemindAt)
            .ToListAsync();

        var dtos = reminders.Select(r => new CalendarReminderDto
        {
            Id = r.Id,
            EventId = r.EventId,
            UserId = r.UserId,
            RemindBeforeMinutes = r.RemindBeforeMinutes,
            IsSent = r.IsSent,
            IsSnoozed = r.IsSnoozed,
            SnoozeMinutes = r.SnoozeMinutes,
            RemindAt = r.RemindAt
        }).ToList();

        return new Response<List<CalendarReminderDto>>(dtos);
    }

    private async Task<CalendarEventDto> MapToDtoAsync(CalendarEvent e)
    {
        var userId = _userContext.UserId;
        var reminders = await _dbContext.CalendarReminders
            .Where(r => r.EventId == e.Id && r.UserId == userId)
            .ToListAsync();

        return new CalendarEventDto
        {
            Id = e.Id,
            UserId = e.UserId,
            UserName = e.User != null ? $"{e.User.Name} {e.User.Surname}".Trim() : null,
            CommunityId = e.CommunityId,
            CommunityName = e.Community?.Name,
            RepositoryId = e.RepositoryId,
            NoteId = e.NoteId,
            NoteTitle = e.Note?.Title,
            Title = e.Title,
            Description = e.Description,
            EventType = e.EventType,
            ColorCode = e.ColorCode,
            IsRecurring = e.IsRecurring,
            RecurrenceRule = e.RecurrenceRule,
            IsCommunityEvent = e.IsCommunityEvent,
            StartAt = e.StartAt,
            EndAt = e.EndAt,
            Created = e.Created,
            Reminders = reminders.Select(r => new CalendarReminderDto
            {
                Id = r.Id,
                EventId = r.EventId,
                UserId = r.UserId,
                RemindBeforeMinutes = r.RemindBeforeMinutes,
                IsSent = r.IsSent,
                IsSnoozed = r.IsSnoozed,
                SnoozeMinutes = r.SnoozeMinutes,
                RemindAt = r.RemindAt
            }).ToList()
        };
    }
}
