using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Calendar;

public class CalendarReminder : BaseEntity
{
    public int EventId { get; set; }

    public int UserId { get; set; }

    public int RemindBeforeMinutes { get; set; }

    public bool IsSent { get; set; }

    public bool IsSnoozed { get; set; }

    public int? SnoozeMinutes { get; set; }

    public DateTime RemindAt { get; set; }

    public DateTime CreatedAt { get; set; }
}
