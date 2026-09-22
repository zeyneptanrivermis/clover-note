using CleanArchitecture.Core.DTOs.Account;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Linq;
using System.Threading.Tasks;

namespace CleanArchitecture.WebApi.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AccountController : ControllerBase
    {
        private readonly IAccountService _accountService;
        public AccountController(IAccountService accountService)
        {
            _accountService = accountService;
        }
        [HttpPost("authenticate")]
        public async Task<IActionResult> AuthenticateAsync(AuthenticationRequest request)
        {
            return Ok(await _accountService.AuthenticateAsync(request, GenerateIPAddress()));
        }
        [HttpPost("register")]
        public async Task<IActionResult> RegisterAsync(RegisterRequest request)
        {
            var origin = Request.Headers["origin"];
            return Ok(await _accountService.RegisterAsync(request, origin));
        }
        [HttpGet("confirm-email")]
        public async Task<IActionResult> ConfirmEmailAsync([FromQuery] string userId, [FromQuery] string code)
        {
            var origin = Request.Headers["origin"].FirstOrDefault() ?? "https://localhost:9001";
            return Ok(await _accountService.ConfirmEmailAsync(userId, code));
        }
        [HttpPost("forgot-password")]
        public async Task<IActionResult> ForgotPassword(ForgotPasswordRequest model)
        {
            var origin = Request.Headers["origin"].FirstOrDefault() ?? "https://localhost:9001";
            var result = await _accountService.ForgotPassword(model,origin);
            return Ok(result);
        }
        [HttpPost("reset-password")]
        public async Task<IActionResult> ResetPassword(ResetPasswordRequest model)
        {

            return Ok(await _accountService.ResetPassword(model));
        }
        [HttpPost("refresh-token")]
        public async Task<IActionResult> RefreshTokenAsync([FromBody] string token)
        {
            var ipAddress = GenerateIPAddress();
            return Ok(await _accountService.RefreshTokenAsync(token, ipAddress));
        }
        [HttpPost("logout")]
        [Microsoft.AspNetCore.Authorization.Authorize]
        public async Task<IActionResult> LogoutAsync([FromBody] string token)
        {
            var ipAddress = GenerateIPAddress();
            await _accountService.RevokeTokenAsync(token, ipAddress);
            return Ok(new { message = "Session revoked securely" });
        }
        [HttpPost("restore")]
        public async Task<IActionResult> RestoreAccountAsync([FromBody] AuthenticationRequest request)
        {
            var ipAddress = GenerateIPAddress();
            return Ok(await _accountService.RestoreAccountAsync(request, ipAddress));
        }

        /// <summary>
        /// Kayıt sonrası gönderilen 6 haneli OTP kodu ile email doğrulama.
        /// </summary>
        [HttpPost("verify-otp")]
        public async Task<IActionResult> VerifyEmailOtp([FromBody] VerifyOtpRequest request)
        {
            return Ok(await _accountService.VerifyEmailOtpAsync(request.UserId, request.Code));
        }

        /// <summary>
        /// Doğrulama kodunu yeniden gönder (email değişmez, yeni kod üretilir).
        /// </summary>
        [HttpPost("resend-verification")]
        public async Task<IActionResult> ResendVerification([FromBody] ResendVerificationRequest request)
        {
            return Ok(await _accountService.ResendVerificationEmailAsync(request.Email));
        }

        private string GenerateIPAddress()
        {
            if (Request.Headers.ContainsKey("X-Forwarded-For"))
                return Request.Headers["X-Forwarded-For"];
            else
                return HttpContext.Connection.RemoteIpAddress.MapToIPv4().ToString();
        }
    }
}