using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.DTOs.Calendar;

public class CreateCalendarEventDto
{
    [Required]
    [MaxLength(200)]
    public string Title { get; set; } = null!;

    public string? Description { get; set; }

    public string EventType { get; set; } = "General";

    public string? ColorCode { get; set; }

    public bool IsRecurring { get; set; }

    public string? RecurrenceRule { get; set; }

    public bool IsCommunityEvent { get; set; }

    public DateTime StartAt { get; set; }

    public DateTime EndAt { get; set; }

    public Guid? CommunityId { get; set; }

    public Guid? RepositoryId { get; set; }

    public Guid? NoteId { get; set; }

    public List<int>? RemindBeforeMinutes { get; set; }
}

public class UpdateCalendarEventDto
{
    [MaxLength(200)]
    public string? Title { get; set; }

    public string? Description { get; set; }

    public string? EventType { get; set; }

    public string? ColorCode { get; set; }

    public bool? IsRecurring { get; set; }

    public string? RecurrenceRule { get; set; }

    public bool? IsCommunityEvent { get; set; }

    public DateTime? StartAt { get; set; }

    public DateTime? EndAt { get; set; }

    public Guid? CommunityId { get; set; }

    public Guid? RepositoryId { get; set; }

    public Guid? NoteId { get; set; }
}

public class CreateCalendarReminderDto
{
    [Required]
    public Guid EventId { get; set; }

    public int RemindBeforeMinutes { get; set; } = 15;
}
