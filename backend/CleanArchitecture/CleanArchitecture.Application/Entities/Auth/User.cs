using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Entities.Profiles;
using CleanArchitecture.Core.Entities.Social;
namespace CleanArchitecture.Core.Entities.Auth;

public class User : AuditableEntity, ISoftDeletable
{
    public string Name { get; set; } = null!;
    public string Surname { get; set; } = null!;
    public string IdentityId { get; set; } = null!;
    public bool IsActive { get; set; }
    public DateTime? DeletedAt { get; set; }
    public DateTime? ScheduledHardDeleteAt { get; set; }
    public ICollection<RefreshToken> RefreshTokens { get; set; } = new List<RefreshToken>();
    public ICollection<PushToken> PushTokens { get; set; } = new List<PushToken>();
    public UserNotificationSettings NotificationSettings { get; set; } = null!;
    public UserProfile Profile { get; set; } = null!;
    public ICollection<UserInterest> UserInterests { get; set; } = new List<UserInterest>();
    public ICollection<UserBadge> UserBadges { get; set; } = new List<UserBadge>();
}