using System;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.Entities;

public class RefreshToken
{
    [Key] 
    public int Id { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    [MaxLength(500)]
    public string Token { get; set; } = null!;

    public DateTime ExpiresAt { get; set; }
    public bool IsRevoked { get; set; } = false;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation property
    public UserEntity User { get; set; } = null!;
}