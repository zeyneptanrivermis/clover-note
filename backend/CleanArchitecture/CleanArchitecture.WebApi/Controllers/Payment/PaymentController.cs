using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Payment;
using CleanArchitecture.Core.Wrappers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Payment;

[Authorize]
[ApiVersion("1.0")]
public class PaymentController : BaseApiController
{
    private readonly IPaidAccessService _paidAccessService;

    public PaymentController(IPaidAccessService paidAccessService)
    {
        _paidAccessService = paidAccessService;
    }

    /// <summary>
    /// Kaynak sahibi (Note veya Repository) tarafından fiyatlandırma oluşturulur veya güncellenir.
    /// </summary>
    [HttpPost("set-pricing")]
    public async Task<IActionResult> SetPricing([FromBody] CreatePricingDto dto)
    {
        var response = await _paidAccessService.SetPricingAsync(dto);
        return Ok(response);
    }

    /// <summary>
    /// Fiyatlandırmayı devre dışı bırakır. Artık satın alım yapılamaz (eski satın alanlar etkilenmez).
    /// </summary>
    [HttpPost("deactivate-pricing")]
    public async Task<IActionResult> DeactivatePricing([FromQuery] PaidResourceType type, [FromQuery] Guid resourceId)
    {
        var response = await _paidAccessService.DeactivatePricingAsync(type, resourceId);
        return Ok(response);
    }

    /// <summary>
    /// Bir kaynağın güncel fiyat durumunu döner.
    /// </summary>
    [AllowAnonymous]
    [HttpGet("get-pricing")]
    public async Task<IActionResult> GetPricing([FromQuery] PaidResourceType type, [FromQuery] Guid resourceId)
    {
        var response = await _paidAccessService.GetPricingAsync(type, resourceId);
        return Ok(response);
    }

    /// <summary>
    /// Satın alma akışını başlatmak için Stripe Checkout oturumu oluşturur ve Checkout URL döner.
    /// </summary>
    [HttpPost("create-checkout-session")]
    public async Task<IActionResult> CreateCheckoutSession([FromQuery] PaidResourceType type, [FromQuery] Guid resourceId, [FromQuery] string successUrl, [FromQuery] string cancelUrl)
    {
        var response = await _paidAccessService.CreateCheckoutSessionAsync(type, resourceId, successUrl, cancelUrl);
        return Ok(response);
    }

    /// <summary>
    /// Kaynak sahibi başka bir kullanıcıya ücretsiz tam erişim izni verir.
    /// </summary>
    [HttpPost("grant-access")]
    public async Task<IActionResult> GrantAccess([FromBody] GrantAccessDto dto)
    {
        var response = await _paidAccessService.GrantFreeAccessAsync(dto);
        return Ok(response);
    }

    /// <summary>
    /// Mevcut bir erişim iznini iptal eder (Satın alınmış ise Refunded durumuna çeker, Granted ise siler).
    /// </summary>
    [HttpDelete("revoke-access/{accessId}")]
    public async Task<IActionResult> RevokeAccess(Guid accessId)
    {
        var response = await _paidAccessService.RevokeAccessAsync(accessId);
        return Ok(response);
    }

    [HttpPost("verify-session")]
    public async Task<IActionResult> VerifySession([FromQuery] string sessionId)
    {
        var response = await _paidAccessService.VerifyAndRecordSessionAsync(sessionId);
        return Ok(response);
    }

    [HttpGet("my-access-list")]
    public async Task<IActionResult> GetMyAccessList()
    {
        var response = await _paidAccessService.GetMyAccessListAsync();
        return Ok(response);
    }

    /// <summary>
    /// Sadece kaynak sahibinin görebileceği, o kaynağa erişim yetkisi olan kişileri listeler.
    /// </summary>
    [HttpGet("resource-access-list")]
    public async Task<IActionResult> GetAccessListForResource([FromQuery] PaidResourceType type, [FromQuery] Guid resourceId)
    {
        var response = await _paidAccessService.GetAccessListForResourceAsync(type, resourceId);
        return Ok(response);
    }
}
