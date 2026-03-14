using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Calendar;

public class CalendarReminder : BaseEntity
{
    public Guid EventId { get; set; }

    public Guid UserId { get; set; }

    public Guid RemindBeforeMinutes { get; set; }

    public bool IsSent { get; set; }

    public bool IsSnoozed { get; set; }

    public int? SnoozeMinutes { get; set; }

    public DateTime RemindAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
