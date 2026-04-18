using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Payments;

/// <summary>
/// Bir not veya reponun Stripe üzerinden satışa sunulduğunda kullanılan fiyat kaydı.
/// Bir kaynağın bu tabloda satırı yoksa ücretsiz demektir.
/// </summary>
public class ResourcePricing : AuditableEntity
{
    /// <summary>Not veya Repo tipi.</summary>
    public PaidResourceType ResourceType { get; set; }

    /// <summary>Note.Id veya Repository.Id</summary>
    public Guid ResourceId { get; set; }

    /// <summary>Kaynağın sahibi (ücret belirleyen kişi).</summary>
    public Guid OwnerId { get; set; }
    public User Owner { get; set; } = null!;

    /// <summary>
    /// Stripe Price ID (ör. "price_1Abc..."). Stripe Dashboard veya API üzerinden önceden oluşturulmuş olmalıdır.
    /// Bir kerede ödeme (one-time) fiyatı beklenmektedir.
    /// </summary>
    public string StripePriceId { get; set; } = null!;

    /// <summary>
    /// Stripe Product ID (ör. "prod_1Abc..."). Gösterim ve yönetim amaçlı tutulur.
    /// </summary>
    public string StripeProductId { get; set; } = null!;

    /// <summary>Gösterim amaçlı tutar (ör. 4900 = 49,00 TRY). Kuruş/cent cinsindendir.</summary>
    public long UnitAmount { get; set; }

    /// <summary>Para birimi kodu (örn. "try", "usd"). Küçük harf.</summary>
    public string Currency { get; set; } = "try";

    /// <summary>Bu fiyatlandırma aktif mi? False ise satın alma akışı engellenir.</summary>
    public bool IsActive { get; set; } = true;
}
