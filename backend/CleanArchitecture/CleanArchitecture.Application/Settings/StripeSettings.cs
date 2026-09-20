namespace CleanArchitecture.Core.Settings;

public class StripeSettings
{
    /// <summary>Stripe ödeme altyapısının aktif olup olmadığını belirler.</summary>
    public bool IsEnabled { get; set; } = false;

    /// <summary>Stripe Secret Key (sk_live_... veya sk_test_...)</summary>
    public string SecretKey { get; set; } = null!;

    /// <summary>
    /// Stripe Webhook Signing Secret (whsec_...).
    /// Stripe Dashboard → Webhooks → Signing secret.
    /// </summary>
    public string WebhookSecret { get; set; } = null!;
}
