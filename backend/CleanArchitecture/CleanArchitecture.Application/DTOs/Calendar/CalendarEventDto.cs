using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.DTOs.Calendar;

public class CalendarEventDto
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string? UserName { get; set; }
    public Guid? CommunityId { get; set; }
    public string? CommunityName { get; set; }
    public Guid? RepositoryId { get; set; }
    public Guid? NoteId { get; set; }
    public string? NoteTitle { get; set; }
    public string Title { get; set; } = null!;
    public string? Description { get; set; }
    public string EventType { get; set; } = "General";
    public string? ColorCode { get; set; }
    public bool IsRecurring { get; set; }
    public string? RecurrenceRule { get; set; }
    public bool IsCommunityEvent { get; set; }
    public DateTime StartAt { get; set; }
    public DateTime EndAt { get; set; }
    public List<CalendarReminderDto> Reminders { get; set; } = new();
    public DateTime Created { get; set; }
}

public class CalendarReminderDto
{
    public Guid Id { get; set; }
    public Guid EventId { get; set; }
    public Guid UserId { get; set; }
    public int RemindBeforeMinutes { get; set; }
    public bool IsSent { get; set; }
    public bool IsSnoozed { get; set; }
    public int? SnoozeMinutes { get; set; }
    public DateTime RemindAt { get; set; }
}
