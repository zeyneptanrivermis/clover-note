namespace CleanArchitecture.Core.Enums;

/// <summary>
/// Bir ücretli kaynağa erişim izninin tipi.
/// </summary>
public enum PaidAccessStatus
{
    /// <summary>Stripe ödeme akışı tamamlandı, erişim aktif.</summary>
    Purchased = 0,

    /// <summary>Kaynak sahibi tarafından ücretsiz olarak izin verildi.</summary>
    Granted = 1,

    /// <summary>Ödeme iade edildi, erişim askıya alındı.</summary>
    Refunded = 2
}
