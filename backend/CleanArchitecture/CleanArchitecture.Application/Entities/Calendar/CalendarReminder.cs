using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Calendar;

public class CalendarReminder : AuditableEntity
{
    public Guid EventId { get; set; }

    public Guid UserId { get; set; }

    public int RemindBeforeMinutes { get; set; }

    public bool IsSent { get; set; }

    public bool IsSnoozed { get; set; }

    public int? SnoozeMinutes { get; set; }

    public DateTime RemindAt { get; set; }
}
