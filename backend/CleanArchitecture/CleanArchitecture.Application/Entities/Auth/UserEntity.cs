using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.Entities;

public class UserEntity : AuditableBaseEntity
{
    [Required]
    [MaxLength(255)]
    public string Email { get; set; } = null!;

    [Required]
    [MaxLength(50)]
    public string Username { get; set; } = null!;

    [Required]
    public string PasswordHash { get; set; } = null!;

    public bool IsEmailVerified { get; set; } = false;
    public bool IsActive { get; set; } = true;
    public DateTime? DeletedAt { get; set; }

    // Navigation properties
    // public ICollection<RefreshToken> RefreshTokens { get; set; } = new List<RefreshToken>();
}