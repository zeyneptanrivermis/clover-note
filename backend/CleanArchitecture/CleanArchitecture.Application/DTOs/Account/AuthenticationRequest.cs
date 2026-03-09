using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.DTOs.Account;

public class AuthenticationRequest
{
    [Required]
    [EmailAddress]
    public string Email { get; set; } = null!;
    [Required]
    public string Password { get; set; } = null!;
}