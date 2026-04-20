using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Payment;

/// <summary>
/// Kullanıcının erişim kayıtlarını listelerken döndürülen DTO.
/// </summary>
public class PaidAccessDto
{
    public Guid Id { get; set; }
    public PaidResourceType ResourceType { get; set; }
    public Guid ResourceId { get; set; }

    /// <summary>Erişim durumu: Purchased / Granted / Refunded</summary>
    public PaidAccessStatus Status { get; set; }

    /// <summary>Ödenen tutar (kuruş/cent). Yalnızca Purchased ise dolu.</summary>
    public long? AmountPaid { get; set; }

    public string? Currency { get; set; }

    public DateTime GrantedAt { get; set; }

    // Opsiyonel: frontend'de göstermek için kaynak başlığı/adı
    public string? ResourceTitle { get; set; }
}
