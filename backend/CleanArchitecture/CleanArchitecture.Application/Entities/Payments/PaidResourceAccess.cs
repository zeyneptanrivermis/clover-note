using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Payments;

/// <summary>
/// Bir kullanıcının ücretli bir nota veya repoya olan erişim kaydı.
/// Hem Stripe ödemeleri hem de sahip tarafından ücretsiz verilen izinler bu tabloda tutulur.
/// </summary>
public class PaidResourceAccess : AuditableEntity
{
    /// <summary>Erişim sahibi kullanıcı.</summary>
    public Guid UserId { get; set; }
    public User User { get; set; } = null!;

    /// <summary>Not veya Repo olduğunu ayırt eder.</summary>
    public PaidResourceType ResourceType { get; set; }

    /// <summary>Note.Id veya Repository.Id</summary>
    public Guid ResourceId { get; set; }

    /// <summary>Erişimin durumu: Satın alındı / Ücretsiz verildi / İade edildi.</summary>
    public PaidAccessStatus Status { get; set; }

    // ── Stripe bilgileri (yalnızca Status == Purchased ise dolu) ──────────

    /// <summary>
    /// Stripe CheckoutSession.Id. Ödeme doğrulama ve loglama için saklanır.
    /// </summary>
    public string? StripeSessionId { get; set; }

    /// <summary>
    /// Stripe PaymentIntent.Id. İade işlemleri için kullanılır.
    /// </summary>
    public string? StripePaymentIntentId { get; set; }

    /// <summary>Ödenen tutar (kuruş/cent cinsinden, Stripe standartı).</summary>
    public long? AmountPaid { get; set; }

    /// <summary>Para birimi kodu (örn. "try", "usd").</summary>
    public string? Currency { get; set; }

    /// <summary>Stripe'tan gelen ödemede kullanılan e-posta.</summary>
    public string? StripeCustomerEmail { get; set; }

    /// <summary>
    /// Ödemenin tamamlandığı / iznin verildiği tarih.
    /// </summary>
    public DateTime GrantedAt { get; set; }
}
