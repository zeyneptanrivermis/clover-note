using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Profiles;

public class Profile : AuditableEntity
{
    public int UserId { get; set; }

    public string? AvatarUrl { get; set; }

    public string? Bio { get; set; }

    public Universite? Universite { get; set; }

    public Departman? Departman { get; set; }

    public User User { get; set; } = null!;
}