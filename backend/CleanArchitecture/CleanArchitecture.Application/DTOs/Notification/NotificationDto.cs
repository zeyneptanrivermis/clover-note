using System;

namespace CleanArchitecture.Core.DTOs.Notification;

public class NotificationDto
{
    public Guid Id { get; set; }
    public string Type { get; set; } = null!;
    public string Title { get; set; } = null!;
    public string? Message { get; set; }
    public string ActorName { get; set; } = null!;
    public string? ActorAvatarUrl { get; set; }
    public Guid ActorId { get; set; }
    public string ReferenceType { get; set; } = null!;
    public Guid ReferenceId { get; set; }
    public bool IsRead { get; set; }
    public DateTime CreatedAt { get; set; }
    public string TimeAgo { get; set; } = null!;
}
