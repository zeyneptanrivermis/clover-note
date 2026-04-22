using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Payment;

/// <summary>
/// Frontend'e döndürülen Stripe Checkout oturumu bilgisi.
/// </summary>
public class CheckoutSessionDto
{
    /// <summary>Kullanıcının yönlendirileceği Stripe Checkout URL'si.</summary>
    public string CheckoutUrl { get; set; } = null!;

    /// <summary>Stripe Session ID (ileride webhook doğrulaması için loglanabilir).</summary>
    public string SessionId { get; set; } = null!;
}
