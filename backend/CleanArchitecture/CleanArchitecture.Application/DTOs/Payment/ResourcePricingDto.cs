using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Payment;

/// <summary>
/// Bir kaynağın fiyat bilgisini döndürmek için kullanılan DTO.
/// </summary>
public class ResourcePricingDto
{
    public Guid Id { get; set; }
    public PaidResourceType ResourceType { get; set; }
    public Guid ResourceId { get; set; }

    /// <summary>Stripe Price ID</summary>
    public string StripePriceId { get; set; } = null!;

    /// <summary>Stripe Product ID</summary>
    public string StripeProductId { get; set; } = null!;

    /// <summary>Tutar (kuruş/cent cinsinden). Örn: 4900 = 49,00 TRY</summary>
    public long UnitAmount { get; set; }

    /// <summary>Para birimi (küçük harf).</summary>
    public string Currency { get; set; } = "try";

    public bool IsActive { get; set; }

    /// <summary>Opsiyonel: frontend'de "49,00 ₺" gibi gösterim için.</summary>
    public string FormattedPrice => $"{UnitAmount / 100m:F2} {Currency.ToUpperInvariant()}";
}
