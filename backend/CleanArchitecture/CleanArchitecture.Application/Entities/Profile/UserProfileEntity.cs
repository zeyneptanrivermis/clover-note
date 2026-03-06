using System;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.Entities;

public class UserProfile
{
    [Key]
    public Guid Id { get; set; }

    [Required]
    public Guid UserId { get; set; }    // PK + FK

    [Required]
    [MaxLength(50)]
    public string FirstName { get; set; } = null!;

    [Required]
    [MaxLength(50)]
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