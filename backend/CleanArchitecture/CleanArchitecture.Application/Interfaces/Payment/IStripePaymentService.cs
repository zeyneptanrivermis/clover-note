using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Interfaces.Payment;

/// <summary>
/// Stripe ile doğrudan iletişim kuran servis.
/// Infrastructure katmanında <c>StripePaymentService</c> olarak implemente edilir.
/// </summary>
public interface IStripePaymentService
{
    /// <summary>
    /// Verilen Stripe Price ID için bir Checkout Session oluşturur ve URL'yi döner.
    /// </summary>
    /// <param name="stripePriceId">Stripe'ta tanımlı fiyat ID'si.</param>
    /// <param name="resourceType">Note veya Repository.</param>
    /// <param name="resourceId">Not veya repo GUID'i. Metadata olarak Session'a eklenir.</param>
    /// <param name="buyerUserId">Satın alan kullanıcı ID'si. Metadata olarak Session'a eklenir.</param>
    /// <param name="successUrl">Ödeme başarılı olunca yönlendirilecek URL.</param>
    /// <param name="cancelUrl">Ödeme iptal edilince yönlendirilecek URL.</param>
    Task<CheckoutSessionDto> CreateCheckoutSessionAsync(
        string stripePriceId,
        PaidResourceType resourceType,
        Guid resourceId,
        Guid buyerUserId,
        string successUrl,
        string cancelUrl);

    /// <summary>
    /// Stripe'tan gelen webhook isteğinin imzasını doğrular ve olayı döner.
    /// </summary>
    /// <param name="payload">Request.Body (raw bytes).</param>
    /// <param name="stripeSignatureHeader">Stripe-Signature header değeri.</param>
    /// <returns>Doğrulanmış Stripe Event nesnesi (Stripe.Event tipi olup object döndürülür; Infrastructure bağımlılığını Core'a taşımamak için).</returns>
    object ConstructWebhookEvent(string payload, string stripeSignatureHeader);
}
