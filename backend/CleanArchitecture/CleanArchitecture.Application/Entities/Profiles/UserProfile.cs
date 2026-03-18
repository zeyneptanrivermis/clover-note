using System;
using UserEntity = CleanArchitecture.Core.Entities.Auth.User;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities;

public class UserProfile : AuditableEntity
{
    public Guid UserId { get; set; }

    public string FirstName { get; set; } = null!;

    public string LastName { get; set; } = null!;

    public string? AvatarUrl { get; set; }
    public string? Bio { get; set; }


    public Universite? University { get; set; }
    public Departman? Department { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation properties
    public UserEntity User { get; set; } = null!;

}