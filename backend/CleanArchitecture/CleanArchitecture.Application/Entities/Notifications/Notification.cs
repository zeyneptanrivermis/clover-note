using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Notifications;

public class Notification : AuditableEntity
{
    public Guid UserId { get; set; }

    public string Type { get; set; } = null!;

    public string ReferenceType { get; set; } = null!;

    public Guid ReferenceId { get; set; }

    public bool IsRead { get; set; }
}
