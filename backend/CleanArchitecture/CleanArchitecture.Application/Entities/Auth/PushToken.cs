using System;
using CleanArchitecture.Core.Entities.Common;

namespace CleanArchitecture.Core.Entities.Auth;

public class PushToken : AuditableEntity
{
    public Guid UserId { get; set; }

    public string Token { get; set; } = null!;

    public string Platform { get; set; } = null!;

    public User User { get; set; } = null!;
}