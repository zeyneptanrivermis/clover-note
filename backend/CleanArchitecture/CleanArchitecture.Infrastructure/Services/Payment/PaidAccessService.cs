using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Entities.Payments;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Payment;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Core.Settings;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace CleanArchitecture.Infrastructure.Services.Payment;

/// <summary>
/// Ücretli kaynak erişim yönetiminin tüm iş mantığını yürütür.
/// Fiyatlandırma CRUD, Stripe Checkout başlatma, webhook sonrası erişim kaydı oluşturma
/// ve erişim denetimi bu sınıfta toplanmıştır.
/// </summary>
public class PaidAccessService : IPaidAccessService
{
    private readonly ApplicationDbContext   _db;
    private readonly IStripePaymentService  _stripe;
    private readonly IUserContext           _userContext;
    private readonly StripeSettings         _stripeSettings;

    public PaidAccessService(
        ApplicationDbContext  db,
        IStripePaymentService stripe,
        IUserContext          userContext,
        IOptions<StripeSettings> stripeSettings)
    {
        _db             = db;
        _stripe         = stripe;
        _userContext    = userContext;
        _stripeSettings = stripeSettings.Value;
    }

    // ══════════════════════════════════════════════════════════════════════
    // SATIN ALMA AKIŞI
    // ══════════════════════════════════════════════════════════════════════

    /// <summary>
    /// İlgili kaynağın Stripe Checkout URL'sini döner.
    /// Önceden <see cref="SetPricingAsync"/> ile fiyatlandırma tanımlanmış olmalıdır.
    /// </summary>
    public async Task<Response<CheckoutSessionDto>> CreateCheckoutSessionAsync(
        PaidResourceType resourceType,
        Guid resourceId,
        string successUrl,
        string cancelUrl)
    {
        if (!_stripeSettings.IsEnabled)
            return new Response<CheckoutSessionDto>("Ödeme sistemi geçici olarak devre dışıdır.");

        try
        {
            var userId = _userContext.UserId;

            var pricing = await _db.ResourcePricings
                .FirstOrDefaultAsync(p =>
                    p.ResourceType == resourceType &&
                    p.ResourceId   == resourceId   &&
                    p.IsActive);

            if (pricing == null)
                return new Response<CheckoutSessionDto>("Bu kaynak için aktif bir fiyatlandırma bulunamadı.");

            var alreadyHas = await HasAccessAsync(resourceType, resourceId, userId);
            if (alreadyHas)
                return new Response<CheckoutSessionDto>("Bu kaynağa zaten erişiminiz bulunmaktadır.");

            var session = await _stripe.CreateCheckoutSessionAsync(
                stripePriceId: pricing.StripePriceId,
                resourceType:  resourceType,
                resourceId:    resourceId,
                buyerUserId:   userId,
                successUrl:    successUrl,
                cancelUrl:     cancelUrl);

            return new Response<CheckoutSessionDto>(session);
        }
        catch (Exception ex)
        {
            return new Response<CheckoutSessionDto>($"HATA: {ex.Message} | InnerException: {ex.InnerException?.Message}");
        }
    }

    /// <summary>
    /// Stripe webhook "checkout.session.completed" olayında çağrılır.
    /// Ödeme doğrulandıktan sonra erişim kaydını veritabanına yazar.
    /// </summary>
    public async Task HandleCheckoutCompletedAsync(
        string stripeSessionId,
        string stripePaymentIntentId,
        Guid   buyerUserId,
        PaidResourceType resourceType,
        Guid   resourceId,
        long   amountTotal,
        string currency,
        string customerEmail)
    {
        // Aynı session iki kez işlenmemesi için kontrol
        var isSessionProcessed = await _db.PaidResourceAccesses
            .AnyAsync(a => a.StripeSessionId == stripeSessionId);

        if (isSessionProcessed) return;

        var existingAccess = await _db.PaidResourceAccesses
            .FirstOrDefaultAsync(a => a.UserId == buyerUserId && a.ResourceType == resourceType && a.ResourceId == resourceId);

        if (existingAccess != null)
        {
            // Kullanıcı daha önceden refund edildiyse tekrar satın almıştır, update edelim.
            existingAccess.Status               = PaidAccessStatus.Purchased;
            existingAccess.StripeSessionId      = stripeSessionId;
            existingAccess.StripePaymentIntentId = stripePaymentIntentId;
            existingAccess.AmountPaid           = amountTotal;
            existingAccess.Currency             = currency.ToLowerInvariant();
            existingAccess.StripeCustomerEmail  = customerEmail;
            existingAccess.GrantedAt            = DateTime.UtcNow;

            _db.PaidResourceAccesses.Update(existingAccess);
        }
        else
        {
            var access = new PaidResourceAccess
            {
                UserId               = buyerUserId,
                ResourceType         = resourceType,
                ResourceId           = resourceId,
                Status               = PaidAccessStatus.Purchased,
                StripeSessionId      = stripeSessionId,
                StripePaymentIntentId = stripePaymentIntentId,
                AmountPaid           = amountTotal,
                Currency             = currency.ToLowerInvariant(),
                StripeCustomerEmail  = customerEmail,
                GrantedAt            = DateTime.UtcNow
            };

            _db.PaidResourceAccesses.Add(access);
        }

        await _db.SaveChangesAsync();
    }

    // ══════════════════════════════════════════════════════════════════════
    // ÜCRETSİZ ERİŞİM (SAHIP TARAFINDAN)
    // ══════════════════════════════════════════════════════════════════════

    /// <summary>
    /// Kaynak sahibi başka bir kullanıcıya ücretsiz erişim verir.
    /// </summary>
    public async Task<Response<object>> GrantFreeAccessAsync(GrantAccessDto dto)
    {
        var ownerId = _userContext.UserId;

        // 1. Sahiplik kontrolü
        if (!await IsOwnerAsync(dto.ResourceType, dto.ResourceId, ownerId))
            return new Response<object>("Yalnızca kaynak sahibi erişim izni verebilir.");

        // 2. Hedef kullanıcı var mı?
        var targetExists = await _db.AppUsers.AnyAsync(u => u.Id == dto.TargetUserId);
        if (!targetExists)
            return new Response<object>("Hedef kullanıcı bulunamadı.");

        // 3. Zaten erişimi var mı / Yeniden izin verilebilir mi?
        var existingAccess = await _db.PaidResourceAccesses
            .FirstOrDefaultAsync(a =>
                a.UserId       == dto.TargetUserId &&
                a.ResourceType == dto.ResourceType &&
                a.ResourceId   == dto.ResourceId);

        if (existingAccess != null)
        {
            if (existingAccess.Status != PaidAccessStatus.Refunded)
                return new Response<object>("Bu kullanıcı zaten bu kaynağa erişim sahibi.");
            
            // Refund edildiyse, tekrar ücretsiz erişim olarak güncelliyoruz.
            existingAccess.Status = PaidAccessStatus.Granted;
            existingAccess.GrantedAt = DateTime.UtcNow;
            
            _db.PaidResourceAccesses.Update(existingAccess);
        }
        else
        {
            var access = new PaidResourceAccess
            {
                UserId       = dto.TargetUserId,
                ResourceType = dto.ResourceType,
                ResourceId   = dto.ResourceId,
                Status       = PaidAccessStatus.Granted,
                GrantedAt    = DateTime.UtcNow
            };

            _db.PaidResourceAccesses.Add(access);
        }

        await _db.SaveChangesAsync();

        return new Response<object>(new { targetId = dto.TargetUserId }, "Erişim başarıyla verildi.");
    }

    /// <summary>
    /// Erişim iznini iptal eder. Yalnızca kaynak sahibi yapabilir.
    /// </summary>
    public async Task<Response<object>> RevokeAccessAsync(Guid accessId)
    {
        var ownerId = _userContext.UserId;

        var access = await _db.PaidResourceAccesses
            .AsTracking()
            .FirstOrDefaultAsync(a => a.Id == accessId);

        if (access == null)
            return new Response<object>("Erişim kaydı bulunamadı.");

        if (!await IsOwnerAsync(access.ResourceType, access.ResourceId, ownerId))
            return new Response<object>("Yalnızca kaynak sahibi erişimi iptal edebilir.");

        // Satın alınmış erişimleri "Refunded" yap, ücretsiz olanları sil
        if (access.Status == PaidAccessStatus.Purchased)
        {
            access.Status = PaidAccessStatus.Refunded;
            _db.PaidResourceAccesses.Update(access);
        }
        else
        {
            _db.PaidResourceAccesses.Remove(access);
        }

        await _db.SaveChangesAsync();
        return new Response<object>(new { accessId }, "Erişim iptal edildi.");
    }

    // ══════════════════════════════════════════════════════════════════════
    // YETKİLENDİRME KONTROLLERİ
    // ══════════════════════════════════════════════════════════════════════

    /// <summary>
    /// Kullanıcının kaynağa erişim yetkisi olup olmadığını kontrol eder.
    /// Sahip, satın almış veya ücretsiz izin verilmiş kullanıcılar için true döner.
    /// </summary>
    public async Task<bool> HasAccessAsync(PaidResourceType resourceType, Guid resourceId, Guid userId)
    {
        // Ödeme altyapısı devre dışıysa paywall uygulanmaz, tüm kullanıcılar içeriğe erişebilir.
        if (!_stripeSettings.IsEnabled) return true;

        // 1. Sahibi her zaman erişebilir
        if (await IsOwnerAsync(resourceType, resourceId, userId)) return true;

        // 2. Fiyatlandırma kaydı HİÇ oluşturulmamışsa kaynak ücretsiz demektir
        var hasPricingRecord = await _db.ResourcePricings
            .AnyAsync(p => p.ResourceType == resourceType && p.ResourceId == resourceId);

        // Eğer hiçbir zaman fiyat biçilmediyse ücretsizdir.
        // Ama fiyat biçildiyse (IsActive = false olsa dahi), kilitlidir. (Yalnızca eski alanlar erişebilir veya satışı durmuştur)
        if (!hasPricingRecord) return true;

        // 3. Satın almış veya ücretsiz izin verilmiş mi?
        return await _db.PaidResourceAccesses
            .AnyAsync(a =>
                a.UserId       == userId       &&
                a.ResourceType == resourceType &&
                a.ResourceId   == resourceId   &&
                a.Status       != PaidAccessStatus.Refunded);
    }

    // ══════════════════════════════════════════════════════════════════════
    // LİSTELEME
    // ══════════════════════════════════════════════════════════════════════

    /// <summary>Mevcut kullanıcının tüm erişim kayıtlarını döner.</summary>
    public async Task<Response<List<PaidAccessDto>>> GetMyAccessListAsync()
    {
        var userId = _userContext.UserId;

        var list = await _db.PaidResourceAccesses
            .Where(a => a.UserId == userId && a.Status != PaidAccessStatus.Refunded)
            .OrderByDescending(a => a.GrantedAt)
            .Select(a => new PaidAccessDto
            {
                Id           = a.Id,
                ResourceType = a.ResourceType,
                ResourceId   = a.ResourceId,
                Status       = a.Status,
                AmountPaid   = a.AmountPaid,
                Currency     = a.Currency,
                GrantedAt    = a.GrantedAt
            })
            .ToListAsync();

        return new Response<List<PaidAccessDto>>(list);
    }

    /// <summary>
    /// Belirli bir kaynağın erişim listesini döner.
    /// Yalnızca kaynak sahibi görebilir.
    /// </summary>
    public async Task<Response<List<PaidAccessDto>>> GetAccessListForResourceAsync(
        PaidResourceType resourceType,
        Guid resourceId)
    {
        var ownerId = _userContext.UserId;

        if (!await IsOwnerAsync(resourceType, resourceId, ownerId))
            return new Response<List<PaidAccessDto>>("Yalnızca kaynak sahibi bu listeyi görebilir.");

        var list = await _db.PaidResourceAccesses
            .Where(a => a.ResourceType == resourceType && a.ResourceId == resourceId)
            .OrderByDescending(a => a.GrantedAt)
            .Select(a => new PaidAccessDto
            {
                Id           = a.Id,
                ResourceType = a.ResourceType,
                ResourceId   = a.ResourceId,
                Status       = a.Status,
                AmountPaid   = a.AmountPaid,
                Currency     = a.Currency,
                GrantedAt    = a.GrantedAt
            })
            .ToListAsync();

        return new Response<List<PaidAccessDto>>(list);
    }

    // ══════════════════════════════════════════════════════════════════════
    // FİYATLANDIRMA YÖNETİMİ
    // ══════════════════════════════════════════════════════════════════════

    /// <summary>
    /// Kaynağa fiyat atar veya mevcut fiyatı günceller.
    /// Yalnızca kaynak sahibi yapabilir.
    /// </summary>
    public async Task<Response<ResourcePricingDto>> SetPricingAsync(CreatePricingDto dto)
    {
        if (!_stripeSettings.IsEnabled)
            return new Response<ResourcePricingDto>("Ödeme altyapısı geçici olarak devre dışıdır.");

        var ownerId = _userContext.UserId;

        if (!await IsOwnerAsync(dto.ResourceType, dto.ResourceId, ownerId))
            return new Response<ResourcePricingDto>("Yalnızca kaynak sahibi fiyat belirleyebilir.");

    // Stripe'ta otomatik product + price oluştur
    var productService = new Stripe.ProductService();
    var product = await productService.CreateAsync(new Stripe.ProductCreateOptions
    {
        Name = $"{dto.ResourceType} - {dto.ResourceId}"
    });

    var priceService = new Stripe.PriceService();
    var price = await priceService.CreateAsync(new Stripe.PriceCreateOptions
    {
        Product    = product.Id,
        UnitAmount = dto.UnitAmount,
        Currency   = dto.Currency.ToLowerInvariant()
    });

    dto.StripePriceId   = price.Id;
    dto.StripeProductId = product.Id;

    var existing = await _db.ResourcePricings
        .AsTracking()
        .FirstOrDefaultAsync(p =>
            p.ResourceType == dto.ResourceType &&
            p.ResourceId   == dto.ResourceId);

    ResourcePricing pricing;

    if (existing != null)
    {
        existing.StripePriceId   = dto.StripePriceId;
        existing.StripeProductId = dto.StripeProductId;
        existing.UnitAmount      = dto.UnitAmount;
        existing.Currency        = dto.Currency.ToLowerInvariant();
        existing.IsActive        = true;
        _db.ResourcePricings.Update(existing);
        pricing = existing;
    }
    else
    {
        pricing = new ResourcePricing
        {
            ResourceType    = dto.ResourceType,
            ResourceId      = dto.ResourceId,
            OwnerId         = ownerId,
            StripePriceId   = dto.StripePriceId,
            StripeProductId = dto.StripeProductId,
            UnitAmount      = dto.UnitAmount,
            Currency        = dto.Currency.ToLowerInvariant(),
            IsActive        = true
        };
        _db.ResourcePricings.Add(pricing);
    }

    await _db.SaveChangesAsync();

    return new Response<ResourcePricingDto>(ToDto(pricing), "Fiyatlandırma başarıyla kaydedildi.");
}

    /// <summary>
    /// Kaynağın fiyatlandırmasını devre dışı bırakır.
    /// Mevcut satın almalar etkilenmez; yeni satın almalar engellenir.
    /// </summary>
    public async Task<Response<object>> DeactivatePricingAsync(PaidResourceType resourceType, Guid resourceId)
    {
        var ownerId = _userContext.UserId;

        if (!await IsOwnerAsync(resourceType, resourceId, ownerId))
            return new Response<object>("Yalnızca kaynak sahibi fiyatlandırmayı devre dışı bırakabilir.");

        var pricing = await _db.ResourcePricings
            .AsTracking()
            .FirstOrDefaultAsync(p => p.ResourceType == resourceType && p.ResourceId == resourceId);

        if (pricing == null)
            return new Response<object>("Bu kaynak için fiyatlandırma bulunamadı.");

        pricing.IsActive = false;
        _db.ResourcePricings.Update(pricing);
        await _db.SaveChangesAsync();

        return new Response<object>(new { resourceId }, "Fiyatlandırma devre dışı bırakıldı.");
    }

    /// <summary>
    /// Kaynağın aktif fiyatlandırmasını döner. Yoksa null.
    /// </summary>
    public async Task<Response<ResourcePricingDto?>> GetPricingAsync(PaidResourceType resourceType, Guid resourceId)
    {
        if (!_stripeSettings.IsEnabled)
            return new Response<ResourcePricingDto?>(data: null, message: "Ödeme altyapısı geçici olarak devre dışıdır.");

        var pricing = await _db.ResourcePricings
            .FirstOrDefaultAsync(p =>
                p.ResourceType == resourceType &&
                p.ResourceId   == resourceId   &&
                p.IsActive);

        return pricing == null
            ? new Response<ResourcePricingDto?>(data: null, message: "Fiyatlandırma bulunamadı.")
            : new Response<ResourcePricingDto?>(ToDto(pricing));
    }

    // ══════════════════════════════════════════════════════════════════════
    // YARDIMCI METOTLAR
    // ══════════════════════════════════════════════════════════════════════

    /// <summary>
    /// Kaynağın sahibinin userId olup olmadığını kontrol eder.
    /// Note ve Repository için ayrı sahiplik kolonlarına bakar.
    /// </summary>
    private async Task<bool> IsOwnerAsync(PaidResourceType resourceType, Guid resourceId, Guid userId)
    {
        return resourceType switch
        {
            PaidResourceType.Note =>
                await _db.Notes.AnyAsync(n => n.Id == resourceId && n.CreatorId == userId && n.DeletedAt == null),

            PaidResourceType.Repository =>
                await _db.Repositories.AnyAsync(r => r.Id == resourceId && r.OwnerId == userId && r.DeletedAt == null),

            _ => false
        };
    }

    public async Task<Response<object>> VerifyAndRecordSessionAsync(string sessionId)
    {
        if (!_stripeSettings.IsEnabled)
            return new Response<object>("Ödeme sistemi geçici olarak devre dışıdır.");

        try
        {
            var exists = await _db.PaidResourceAccesses.AnyAsync(a => a.StripeSessionId == sessionId);
            if (exists) return new Response<object>(new { }, "Erişim zaten kayıtlı.");

            var service = new Stripe.Checkout.SessionService();
            var session = await service.GetAsync(sessionId);

            if (session.PaymentStatus != "paid")
                return new Response<object>("Ödeme henüz tamamlanmamış.");

            if (session.Metadata == null ||
                !session.Metadata.TryGetValue("resourceType", out var typeStr) ||
                !session.Metadata.TryGetValue("resourceId", out var resIdStr) ||
                !session.Metadata.TryGetValue("buyerUserId", out var buyerIdStr))
                return new Response<object>("Session metadata eksik.");

            var resourceType = Enum.Parse<PaidResourceType>(typeStr);
            var resourceId = Guid.Parse(resIdStr);
            var buyerUserId = Guid.Parse(buyerIdStr);

            await HandleCheckoutCompletedAsync(
                stripeSessionId: session.Id,
                stripePaymentIntentId: session.PaymentIntentId ?? "",
                buyerUserId: buyerUserId,
                resourceType: resourceType,
                resourceId: resourceId,
                amountTotal: session.AmountTotal ?? 0,
                currency: session.Currency ?? "",
                customerEmail: session.CustomerDetails?.Email ?? session.CustomerEmail ?? "");

            return new Response<object>(new { }, "Ödeme doğrulandı, erişim aktif edildi.");
        }
        catch (Exception ex)
        {
            return new Response<object>($"Doğrulama hatası: {ex.Message}");
        }
    }

    private static ResourcePricingDto ToDto(ResourcePricing p) => new()
    {
        Id              = p.Id,
        ResourceType    = p.ResourceType,
        ResourceId      = p.ResourceId,
        StripePriceId   = p.StripePriceId,
        StripeProductId = p.StripeProductId,
        UnitAmount      = p.UnitAmount,
        Currency        = p.Currency,
        IsActive        = p.IsActive
    };
}
