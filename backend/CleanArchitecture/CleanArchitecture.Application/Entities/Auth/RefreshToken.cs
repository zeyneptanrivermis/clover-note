using System;
using CleanArchitecture.Core.Entities.Common;

namespace CleanArchitecture.Core.Entities.Auth;

public class RefreshToken : AuditableEntity
{
    public Guid UserId { get; set; }

    public string Token { get; set; } = null!;

    public DateTime ExpiresAt { get; set; }
    public string? CreatedByIp { get; set; }

    public bool IsRevoked { get; set; }

    public User User { get; set; } = null!;
}