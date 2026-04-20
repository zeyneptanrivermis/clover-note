using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Payment;

/// <summary>
/// Bir not veya repoyu Stripe üzerinde satışa açmak için gönderilen istek.
/// </summary>
public class CreatePricingDto
{
    /// <summary>Fiyatlandırılacak kaynak türü.</summary>
    public PaidResourceType ResourceType { get; set; }

    /// <summary>Note.Id veya Repository.Id</summary>
    public Guid ResourceId { get; set; }

    /// <summary>
    /// Stripe'ta daha önce oluşturulmuş (Dashboard veya API) Price ID.
    /// Örn: "price_1Abc..."
    /// </summary>
    public string StripePriceId { get; set; } = null!;

    /// <summary>
    /// Stripe'ta daha önce oluşturulmuş Product ID.
    /// Örn: "prod_1Abc..."
    /// </summary>
    public string StripeProductId { get; set; } = null!;

    /// <summary>Gösterim amaçlı tutar (kuruş/cent cinsinden). Örn: 4900 = 49,00 TRY</summary>
    public long UnitAmount { get; set; }

    /// <summary>Para birimi (küçük harf). Varsayılan: "try"</summary>
    public string Currency { get; set; } = "try";
}
