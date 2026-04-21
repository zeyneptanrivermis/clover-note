using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Payment;

/// <summary>
/// Ücretli kaynak erişim yönetimi iş mantığı sözleşmesi.
/// Application katmanında <c>PaidAccessService</c> olarak implemente edilir.
/// </summary>
public interface IPaidAccessService
{
    // ── Satın Alma Akışı ────────────────────────────────────────────────

    Task<Response<CheckoutSessionDto>> CreateCheckoutSessionAsync(
        PaidResourceType resourceType,
        Guid resourceId,
        string successUrl,
        string cancelUrl);

    /// <summary>
    /// Stripe webhook'tan gelen "checkout.session.completed" eventi işlenir.
    /// Başarılı ödemede <see cref="Core.Entities.Payments.PaidResourceAccess"/> kaydı oluşturulur.
    /// </summary>
    Task HandleCheckoutCompletedAsync(
        string stripeSessionId,
        string stripePaymentIntentId,
        Guid buyerUserId,
        PaidResourceType resourceType,
        Guid resourceId,
        long amountTotal,
        string currency,
        string customerEmail);

    // ── Ücretsiz Erişim (Owner tarafından) ─────────────────────────────

    /// <summary>
    /// Kaynak sahibi bir kullanıcıya ücretsiz erişim izni verir.
    /// </summary>
    Task<Response<object>> GrantFreeAccessAsync(GrantAccessDto dto);

    /// <summary>
    /// Önceden verilmiş bir erişim iznini (ücretsiz veya satın alınmış) iptal eder.
    /// Yalnızca kaynak sahibi iptal edebilir.
    /// </summary>
    Task<Response<object>> RevokeAccessAsync(Guid accessId);

    // ── Yetkilendirme Kontrolleri ────────────────────────────────────────

    /// <summary>
    /// Mevcut kullanıcının belirtilen kaynağa erişim yetkisi olup olmadığını döner.
    /// Sahip, satın almış veya ücretsiz izin verilmiş kullanıcılar için true döner.
    /// </summary>
    Task<bool> HasAccessAsync(PaidResourceType resourceType, Guid resourceId, Guid userId);

    // ── Listeleme ────────────────────────────────────────────────────────

    /// <summary>Mevcut kullanıcının satın aldığı / erişim hakkı bulunan kaynakları listeler.</summary>
    Task<Response<List<PaidAccessDto>>> GetMyAccessListAsync();

    /// <summary>Belirli bir kaynağa erişim yetkisi bulunan kullanıcıları listeler (yalnızca sahip görebilir).</summary>
    Task<Response<List<PaidAccessDto>>> GetAccessListForResourceAsync(PaidResourceType resourceType, Guid resourceId);

    // ── Fiyatlandırma Yönetimi ───────────────────────────────────────────

    /// <summary>Bir kaynağa fiyatlandırma ekler veya günceller (yalnızca sahip yapabilir).</summary>
    Task<Response<ResourcePricingDto>> SetPricingAsync(CreatePricingDto dto);

    /// <summary>Fiyatlandırmayı devre dışı bırakır (satın alma akışı engellenir).</summary>
    Task<Response<object>> DeactivatePricingAsync(PaidResourceType resourceType, Guid resourceId);

    /// <summary>Belirli bir kaynağın aktif fiyat bilgisini döner. Yoksa null.</summary>
    Task<Response<ResourcePricingDto?>> GetPricingAsync(PaidResourceType resourceType, Guid resourceId);

    /// <summary>Stripe session ID'yi doğrular, ödeme tamamlandıysa erişim kaydı oluşturur.</summary>
    Task<Response<object>> VerifyAndRecordSessionAsync(string sessionId);
}
