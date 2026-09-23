using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.DTOs.Account;

public class VerifyOtpRequest
{
    [Required]
    public string UserId { get; set; } = null!;

    [Required]
    [StringLength(6, MinimumLength = 6)]
    public string Code { get; set; } = null!;
}

public class ResendVerificationRequest
{
    [Required]
    [EmailAddress]
    public string Email { get; set; } = null!;
}
