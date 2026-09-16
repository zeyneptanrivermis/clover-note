using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Payment;
using CleanArchitecture.Core.Settings;
using Microsoft.Extensions.Options;
using Stripe;
using Stripe.Checkout;

namespace CleanArchitecture.Infrastructure.Services.Payment;

/// <summary>
/// Stripe SDK ile doğrudan iletişim kurar.
/// Checkout Session oluşturma ve webhook event doğrulama işlemlerini gerçekleştirir.
/// </summary>
public class StripePaymentService : IStripePaymentService
{
    private readonly StripeSettings _settings;

    public StripePaymentService(IOptions<StripeSettings> settings)
    {
        _settings = settings.Value;
        // Stripe aktifse ve key mevcutsa SDK'ya ata (thread-safe, uygulama ömrü boyunca geçerli)
        if (_settings.IsEnabled && !string.IsNullOrWhiteSpace(_settings.SecretKey))
        {
            StripeConfiguration.ApiKey = _settings.SecretKey;
        }
    }

    /// <inheritdoc />
    public async Task<CheckoutSessionDto> CreateCheckoutSessionAsync(
        string stripePriceId,
        PaidResourceType resourceType,
        Guid resourceId,
        Guid buyerUserId,
        string successUrl,
        string cancelUrl)
    {
        if (!_settings.IsEnabled)
        {
            throw new InvalidOperationException("Stripe ödeme altyapısı geçici olarak devre dışıdır.");
        }

        var options = new SessionCreateOptions
        {
            Mode = "payment",               // one-time ödeme
            PaymentMethodTypes = ["card"],
            LineItems =
            [
                new SessionLineItemOptions
                {
                    Price    = stripePriceId,
                    Quantity = 1
                }
            ],
            // ── Webhook handler'ın kaynağı ve alıcıyı eşleştirmesi için ──
            Metadata = new Dictionary<string, string>
            {
                ["resourceType"] = resourceType.ToString(),
                ["resourceId"]   = resourceId.ToString(),
                ["buyerUserId"]  = buyerUserId.ToString()
            },
            SuccessUrl = successUrl,   // Ör: https://app.clovernote.com/payment/success?session_id={CHECKOUT_SESSION_ID}
            CancelUrl  = cancelUrl,    // Ör: https://app.clovernote.com/payment/cancel
            // İsteğe bağlı: kullanıcıyı Stripe müşterisi olarak kaydetmek istersen buraya CustomerEmail ekle
        };

        var service = new SessionService();
        Session session = await service.CreateAsync(options);

        return new CheckoutSessionDto
        {
            CheckoutUrl = session.Url,
            SessionId   = session.Id
        };
    }

    /// <inheritdoc />
    public object ConstructWebhookEvent(string payload, string stripeSignatureHeader)
    {
        if (!_settings.IsEnabled)
        {
            throw new InvalidOperationException("Stripe ödeme altyapısı geçici olarak devre dışıdır.");
        }

        // Stripe imzasını doğrular; geçersizse StripeException fırlatır
        return EventUtility.ConstructEvent(
            payload,
            stripeSignatureHeader,
            _settings.WebhookSecret,
            throwOnApiVersionMismatch: false);
    }
}
