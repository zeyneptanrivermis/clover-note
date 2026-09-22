using System;

namespace CleanArchitecture.Core.Entities.Auth;

/// <summary>
/// 6-haneli OTP email doğrulama kodu.
/// Kayıt sonrası üretilir, 15 dakika geçerlidir ve tek kullanımlıktır.
/// </summary>
public class EmailVerificationCode
{
    public Guid Id { get; set; }

    /// <summary>Identity (AspNetUsers) UserId</summary>
    public string UserId { get; set; } = null!;

    /// <summary>6 haneli rakamsal OTP kodu</summary>
    public string Code { get; set; } = null!;

    public DateTime ExpiresAt { get; set; }
    public bool IsUsed { get; set; }
    public DateTime CreatedAt { get; set; }
}
