using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Calendar;

public class CalendarEvent : AuditableEntity
{
    public int UserId { get; set; }

    public int? CommunityId { get; set; }

    public int? RepositoryId { get; set; }

    public int? NoteId { get; set; }

    public string Title { get; set; } = null!;

    public string? Description { get; set; }

    public string EventType { get; set; } = null!;

    public string? ColorCode { get; set; }

    public bool IsRecurring { get; set; }

    public string? RecurrenceRule { get; set; }

    public bool IsCommunityEvent { get; set; }

    public DateTime StartAt { get; set; }

    public DateTime EndAt { get; set; }
}
