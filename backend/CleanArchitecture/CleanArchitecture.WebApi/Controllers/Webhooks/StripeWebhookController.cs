using System;
using System.IO;
using System.Threading.Tasks;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Payment;
using CleanArchitecture.Core.Settings;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Stripe;
using Stripe.Checkout;

namespace CleanArchitecture.WebApi.Controllers.Webhooks;

[ApiController]
[Route("api/webhooks/stripe")]
public class StripeWebhookController : ControllerBase
{
    private readonly IStripePaymentService _stripePaymentService;
    private readonly IPaidAccessService _paidAccessService;
    private readonly StripeSettings _stripeSettings;

    public StripeWebhookController(
        IStripePaymentService stripePaymentService,
        IPaidAccessService paidAccessService,
        IOptions<StripeSettings> stripeSettings)
    {
        _stripePaymentService = stripePaymentService;
        _paidAccessService = paidAccessService;
        _stripeSettings = stripeSettings.Value;
    }

    [AllowAnonymous]
    [HttpPost]
    public async Task<IActionResult> Handle()
    {
        if (!_stripeSettings.IsEnabled)
        {
            return Ok(new { message = "Stripe webhook is currently disabled." });
        }

        var json = await new StreamReader(HttpContext.Request.Body).ReadToEndAsync();
        
        // Stripe webhook request headers
        var signatureHeader = Request.Headers["Stripe-Signature"];

        try
        {
            // İmzayı doğrula ve olayı al
            var stripeEventObj = _stripePaymentService.ConstructWebhookEvent(json, signatureHeader);
            var stripeEvent = stripeEventObj as Event;

            // Ödeme başarılı ve oturum tamamlandıysa
            if (stripeEvent.Type == "checkout.session.completed")
            {
                var session = stripeEvent.Data.Object as Session;

                if (session != null)
                {
                    // Metadata üzerinden eşleştirmeleri çekiyoruz (Bkz: StripePaymentService.CreateCheckoutSessionAsync)
                    if (session.Metadata != null &&
                        session.Metadata.TryGetValue("resourceType", out var typeStr) &&
                        session.Metadata.TryGetValue("resourceId", out var resIdStr) &&
                        session.Metadata.TryGetValue("buyerUserId", out var buyerIdStr))
                    {
                        var resourceType = Enum.Parse<PaidResourceType>(typeStr);
                        var resourceId = Guid.Parse(resIdStr);
                        var buyerUserId = Guid.Parse(buyerIdStr);

                        await _paidAccessService.HandleCheckoutCompletedAsync(
                            stripeSessionId: session.Id,
                            stripePaymentIntentId: session.PaymentIntentId ?? "",
                            buyerUserId: buyerUserId,
                            resourceType: resourceType,
                            resourceId: resourceId,
                            amountTotal: session.AmountTotal ?? 0,
                            currency: session.Currency ?? "",
                            customerEmail: session.CustomerDetails?.Email ?? session.CustomerEmail ?? ""
                        );
                    }
                }
            }
            
            // Diğer event türleri (refunds vb) ele alınabilir
            
            return Ok();
        }
        catch (StripeException e)
        {
            Console.WriteLine($"[Stripe Webhook] Error: {e.Message}");
            return BadRequest();
        }
        catch (Exception ex)
        {
            Console.WriteLine($"[Stripe Webhook] Unhandled Error: {ex.Message}");
            return StatusCode(500);
        }
    }
}
