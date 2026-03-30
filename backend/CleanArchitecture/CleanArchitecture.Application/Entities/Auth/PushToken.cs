using System;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Auth;

public class PushToken : AuditableEntity
{
    public Guid UserId { get; set; }

    public string Token { get; set; } = null!;

    public PlatformType Platform { get; set; }

    public User User { get; set; } = null!;
}