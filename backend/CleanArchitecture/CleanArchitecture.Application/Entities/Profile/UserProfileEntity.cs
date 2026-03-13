using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;
using UserEntity = CleanArchitecture.Core.Entities.Auth.User;
using University = CleanArchitecture.Core.Enums.Universite;
using Department = CleanArchitecture.Core.Enums.Departman;

namespace CleanArchitecture.Core.Entities;

public class UserProfile
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }    

    public string FirstName { get; set; } = null!;

    public string LastName { get; set; } = null!;

    public string? AvatarUrl { get; set; }
    public string? Bio { get; set; }

    public int? UniversityId { get; set; }
    public int? DepartmentId { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation properties
    public UserEntity User { get; set; } = null!;
    public University? University { get; set; }
    public Department? Department { get; set; }
}