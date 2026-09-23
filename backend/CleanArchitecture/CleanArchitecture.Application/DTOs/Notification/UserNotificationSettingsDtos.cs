using System;

namespace CleanArchitecture.Core.DTOs.Notification;

public class UserNotificationSettingsDto
{
    public Guid UserId { get; set; }
    public bool EmailNotifications { get; set; }
    public bool PushNotifications { get; set; }
    public bool FollowNotifications { get; set; }
    public bool CommentNotifications { get; set; }
    public bool CommunityNotifications { get; set; }
    public bool CalendarNotifications { get; set; }
    public bool BadgeNotifications { get; set; }
}

public class UpdateUserNotificationSettingsDto
{
    public bool? EmailNotifications { get; set; }
    public bool? PushNotifications { get; set; }
    public bool? FollowNotifications { get; set; }
    public bool? CommentNotifications { get; set; }
    public bool? CommunityNotifications { get; set; }
    public bool? CalendarNotifications { get; set; }
    public bool? BadgeNotifications { get; set; }
}
