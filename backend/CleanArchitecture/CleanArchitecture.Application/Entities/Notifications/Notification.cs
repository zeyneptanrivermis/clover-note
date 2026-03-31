using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using System;

namespace CleanArchitecture.Core.Entities.Notifications;

public class Notification : AuditableEntity
{
    public Guid UserId { get; set; }

    public Guid ActorId { get; set; }

    public string Type { get; set; } = null!;

    public string Title { get; set; } = null!;

    public string? Message { get; set; }

    public string ReferenceType { get; set; } = null!;

    public Guid ReferenceId { get; set; }

    public bool IsRead { get; set; }

    // Navigation properties
    public User User { get; set; } = null!;
    public User Actor { get; set; } = null!;
}
