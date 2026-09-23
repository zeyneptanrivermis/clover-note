using CleanArchitecture.Core.DTOs.Account;
using CleanArchitecture.Core.DTOs.Email;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Settings;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Helpers;
using CleanArchitecture.Infrastructure.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using System;
using System.Collections.Generic;
using System.IdentityModel.Tokens.Jwt;
using System.Linq;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Profiles;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;


namespace CleanArchitecture.Infrastructure.Services
{
    public class AccountService : IAccountService
    {
        private readonly UserManager<ApplicationUser> _userManager;
        private readonly RoleManager<IdentityRole> _roleManager;
        private readonly SignInManager<ApplicationUser> _signInManager;
        private readonly IEmailService _emailService;
        private readonly JWTSettings _jwtSettings;
        private readonly IDateTimeService _dateTimeService;
        private readonly ApplicationDbContext _dbContext;
        private readonly ILogger<AccountService> _logger;
        public AccountService(UserManager<ApplicationUser> userManager,
            RoleManager<IdentityRole> roleManager,
            IOptions<JWTSettings> jwtSettings,
            IDateTimeService dateTimeService,
            SignInManager<ApplicationUser> signInManager,
            IEmailService emailService,
            ApplicationDbContext dbContext,
            ILogger<AccountService> logger)
        {
            _userManager = userManager;
            _roleManager = roleManager;
            _jwtSettings = jwtSettings.Value;
            _dateTimeService = dateTimeService;
            _signInManager = signInManager;
            _emailService = emailService;
            _dbContext = dbContext;
            _logger = logger;
        }

        public async Task<AuthenticationResponse> AuthenticateAsync(AuthenticationRequest request, string ipAddress)
        {
            var user = await _userManager.FindByEmailAsync(request.Email);
            
            // Fallback: If not found by email, try to find by username
            if (user == null)
            {
                user = await _userManager.FindByNameAsync(request.Email);
            }

            if (user == null)
            {
                throw new ApiException($"No Accounts Registered with {request.Email}.");
            }

            // Status checking from domain User table
            var domainUser = await _dbContext.AppUsers
                .IgnoreQueryFilters()
                .FirstOrDefaultAsync(u => u.IdentityId == user.Id);

            if (domainUser != null && !domainUser.IsActive && domainUser.DeletedAt != null)
            {
                if (domainUser.ScheduledHardDeleteAt.HasValue && domainUser.ScheduledHardDeleteAt.Value > DateTime.UtcNow)
                {
                    var remainingDays = Math.Ceiling((domainUser.ScheduledHardDeleteAt.Value - DateTime.UtcNow).TotalDays);
                    throw new ApiException($"Hesabınız silinmek üzere dondurulmuştur (Kalan süre: {remainingDays} gün). 15 günlük süre dolmadan hesabınızı kurtarmak için '/api/account/restore' endpoint'ini kullanabilirsiniz.");
                }

                throw new ApiException("Bu hesap silinmiştir.");
            }
            var result = await _signInManager.PasswordSignInAsync(user.UserName, request.Password, false, lockoutOnFailure: true);
            if (!result.Succeeded)
            {
                throw new ApiException($"Invalid Credentials for '{request.Email}'.");
            }
            if (!user.EmailConfirmed)
            {
                throw new ApiException($"Lütfen önce email adresinizi doğrulayın. '{request.Email}' adresine gönderilen 6 haneli kodu kullanın.");
            }
            JwtSecurityToken jwtSecurityToken = await GenerateJWToken(user);
            AuthenticationResponse response = new AuthenticationResponse();
            response.Id = Guid.Parse(user.Id);
            response.JWToken = new JwtSecurityTokenHandler().WriteToken(jwtSecurityToken);
            response.Email = user.Email;
            response.UserName = user.UserName;
            var rolesList = await _userManager.GetRolesAsync(user).ConfigureAwait(false);
            response.Roles = rolesList.ToList();
            response.IsVerified = user.EmailConfirmed;
            
            var refreshTokenStr = RandomTokenString();
            
            // Link to domain User entity if exists, otherwise we might need a different strategy.
            // For now, following legacy logic of saving to RefreshTokens table.
            domainUser ??= await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == user.Id);
            if (domainUser != null)
            {
                response.AppUserId = domainUser.Id;
                var refreshTokenEntity = new CleanArchitecture.Core.Entities.Auth.RefreshToken
                {
                    UserId = domainUser.Id,
                    Token = refreshTokenStr,
                    ExpiresAt = DateTime.UtcNow.AddDays(7),
                    IsRevoked = false
                };
                _dbContext.RefreshTokens.Add(refreshTokenEntity);
                await _dbContext.SaveChangesAsync();
            }

            response.RefreshToken = refreshTokenStr;
            return response;
        }

        public async Task<string> RegisterAsync(RegisterRequest request, string origin)
        {
            var userWithSameUserName = await _userManager.FindByNameAsync(request.UserName);
            if (userWithSameUserName != null)
                throw new ApiException($"Username '{request.UserName}' is already taken.");

            var userWithSameEmail = await _userManager.FindByEmailAsync(request.Email);
            if (userWithSameEmail != null)
            {
                var domainUserForEmail = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == userWithSameEmail.Id);
                if (domainUserForEmail != null && !domainUserForEmail.IsActive)
                    throw new ApiException("Bu e-posta adresiyle ilişkili hesap silinmiştir.");

                throw new ApiException($"Email {request.Email} is already registered.");
            }

            var appUser = new ApplicationUser
            {
                Email = request.Email,
                UserName = request.UserName
            };

            using var transaction = await _dbContext.Database.BeginTransactionAsync();
            try
            {
                var result = await _userManager.CreateAsync(appUser, request.Password);
                if (!result.Succeeded)
                    throw new ApiException(string.Join(", ", result.Errors.Select(e => e.Description)));

                await _userManager.AddToRoleAsync(appUser, Roles.Basic.ToString());

                var domainUser = new User
                {
                    Name = request.FirstName,
                    Surname = request.LastName,
                    IdentityId = appUser.Id,
                    IsActive = true,
                    CreatedBy = appUser.Id,
                    Created = DateTime.UtcNow
                };
                _dbContext.AppUsers.Add(domainUser);
                await _dbContext.SaveChangesAsync();

                await transaction.CommitAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Registration failed: {Message} | Inner: {Inner}", ex.Message, ex.InnerException?.Message);
                await transaction.RollbackAsync();
                throw;
            }

            // Email gönderimi transaction dışında — başarısız olsa bile kayıt tamamlanır
            try
            {
                await SendVerificationEmail(appUser);
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Verification email could not be sent for {Email}", appUser.Email);
            }

            return $"User Registered. Please check your email to confirm your account.";
        }

        private async Task<JwtSecurityToken> GenerateJWToken(ApplicationUser user)
        {
            var userClaims = await _userManager.GetClaimsAsync(user);
            var roles = await _userManager.GetRolesAsync(user);

            var roleClaims = new List<Claim>();

            for (int i = 0; i < roles.Count; i++)
            {
                roleClaims.Add(new Claim("roles", roles[i]));
            }

            string ipAddress = IpHelper.GetIpAddress();

            var claims = new[]
            {
                new Claim(JwtRegisteredClaimNames.Sub, user.UserName),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
                new Claim(JwtRegisteredClaimNames.Email, user.Email),
                new Claim("uid", user.Id.ToString()),
                new Claim("ip", ipAddress)
            }
            .Union(userClaims)
            .Union(roleClaims);

            var symmetricSecurityKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_jwtSettings.Key));
            var signingCredentials = new SigningCredentials(symmetricSecurityKey, SecurityAlgorithms.HmacSha256);

            var jwtSecurityToken = new JwtSecurityToken(
                issuer: _jwtSettings.Issuer,
                audience: _jwtSettings.Audience,
                claims: claims,
                expires: DateTime.UtcNow.AddMinutes(_jwtSettings.DurationInMinutes),
                signingCredentials: signingCredentials);
            return jwtSecurityToken;
        }

        private string RandomTokenString()
        {
            var randomBytes = new byte[40];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(randomBytes);
            }
            // convert random bytes to hex string
            return BitConverter.ToString(randomBytes).Replace("-", "");
        }

        private async Task SendVerificationEmail(ApplicationUser user)
        {
            // Önce bu kullanıcıya ait kullanılmamış eski kodları iptal et
            var existingCodes = await _dbContext.EmailVerificationCodes
                .AsTracking()
                .Where(c => c.UserId == user.Id && !c.IsUsed && c.ExpiresAt > DateTime.UtcNow)
                .ToListAsync();
            foreach (var old in existingCodes)
                old.IsUsed = true;

            // 6 haneli OTP üret
            var otp = GenerateOtpCode();

            var verificationCode = new CleanArchitecture.Core.Entities.Auth.EmailVerificationCode
            {
                UserId = user.Id,
                Code = otp,
                ExpiresAt = DateTime.UtcNow.AddMinutes(15),
                IsUsed = false,
                CreatedAt = DateTime.UtcNow
            };
            _dbContext.EmailVerificationCodes.Add(verificationCode);
            await _dbContext.SaveChangesAsync();

            try
            {
                await _emailService.SendAsync(new EmailRequest
                {
                    To = user.Email,
                    Subject = "Clover Note — Email Doğrulama Kodunuz",
                    Body = $"""
                        <h2>Email Adresinizi Doğrulayın</h2>
                        <p>Uygulamaya giriş yapmak için aşağıdaki 6 haneli kodu kullanın:</p>
                        <h1 style="letter-spacing: 8px; font-size: 40px;">{otp}</h1>
                        <p>Bu kod <strong>15 dakika</strong> geçerlidir.</p>
                        <p>Eğer bu isteği siz yapmadıysanız bu emaili görmezden gelebilirsiniz.</p>
                        """
                });
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Verification email could not be sent to {Email}", user.Email);
            }
        }

        private static string GenerateOtpCode()
        {
            using var rng = RandomNumberGenerator.Create();
            var bytes = new byte[4];
            rng.GetBytes(bytes);
            // 100000-999999 arası 6 haneli kod
            var value = Math.Abs(BitConverter.ToInt32(bytes, 0)) % 900000 + 100000;
            return value.ToString();
        }

        public async Task<string> VerifyEmailOtpAsync(string userId, string code)
        {
            var otpRecord = await _dbContext.EmailVerificationCodes
                .AsTracking()
                .FirstOrDefaultAsync(c =>
                    c.UserId == userId &&
                    c.Code == code &&
                    !c.IsUsed &&
                    c.ExpiresAt > DateTime.UtcNow);

            if (otpRecord == null)
                throw new ApiException("Geçersiz veya süresi dolmuş doğrulama kodu.");

            // Kodu kullanılmış olarak işaretle
            otpRecord.IsUsed = true;

            // Identity'de email confirmed yap
            var user = await _userManager.FindByIdAsync(userId);
            if (user == null)
                throw new ApiException("Kullanıcı bulunamadı.");

            var token = await _userManager.GenerateEmailConfirmationTokenAsync(user);
            var result = await _userManager.ConfirmEmailAsync(user, token);
            if (!result.Succeeded)
                throw new ApiException("Email doğrulama işlemi sırasında bir hata oluştu.");

            await _dbContext.SaveChangesAsync();
            _logger.LogInformation("Email verified successfully for user {Email}", user.Email);

            return "Email adresiniz başarıyla doğrulandı. Artık giriş yapabilirsiniz.";
        }

        public async Task<string> ResendVerificationEmailAsync(string email)
        {
            var user = await _userManager.FindByEmailAsync(email);

            // Güvenlik: hesap bulunamasa bile aynı mesajı dön (email enumeration engeli)
            if (user == null || user.EmailConfirmed)
                return "Eğer bu email adresi kayıtlıysa ve henüz doğrulanmamışsa, yeni bir kod gönderildi.";

            await SendVerificationEmail(user);

            _logger.LogInformation("Verification email resent to {Email}", email);
            return "Eğer bu email adresi kayıtlıysa ve henüz doğrulanmamışsa, yeni bir kod gönderildi.";
        }

        public async Task<string> ConfirmEmailAsync(string userId, string code)
        {
            var user = await _userManager.FindByIdAsync(userId);
            code = Encoding.UTF8.GetString(WebEncoders.Base64UrlDecode(code));
            var result = await _userManager.ConfirmEmailAsync(user, code);
            if (result.Succeeded)
            {
                return  $"Account Confirmed for {user.Email}. You can now use the /api/Account/authenticate endpoint.";
            }
            else
            {
                throw new ApiException($"An error occured while confirming {user.Email}.");
            }
        }

        private CleanArchitecture.Core.Entities.Auth.RefreshToken GenerateRefreshToken(string ipAddress)
        {
            return new CleanArchitecture.Core.Entities.Auth.RefreshToken
            {
                Token = RandomTokenString(),
                ExpiresAt = DateTime.UtcNow.AddDays(7),
                Created = DateTime.UtcNow,
                CreatedByIp = ipAddress
            };
        }

        public async Task<string> ForgotPassword(ForgotPasswordRequest model, string origin)
        {
            var account = await _userManager.FindByEmailAsync(model.Email);

            // Email enumeration engeli: hesap bulunamasa bile aynı mesajı dön
            if (account == null) return "Password reset email sent.";

            var code = await _userManager.GeneratePasswordResetTokenAsync(account);
            var route = "api/account/reset-password/";
            var _enpointUri = new Uri(string.Concat($"{origin}/", route));
            var emailRequest = new EmailRequest()
            {
                Body = $"Your password reset token is: <b>{code}</b>. Please use this token to reset your password.",
                To = model.Email,
                Subject = "Reset Password",
            };
            
            await _emailService.SendAsync(emailRequest);
            return "Password reset email sent.";
        }

        public async Task<string> ResetPassword(ResetPasswordRequest model)
        {
            var account = await _userManager.FindByEmailAsync(model.Email);
            if (account == null) throw new ApiException($"No Accounts Registered with {model.Email}.");
            var result = await _userManager.ResetPasswordAsync(account, model.Token, model.Password);
            if (result.Succeeded)
            {
                return  $"Password Resetted.";
            }
            else
            {
                throw new ApiException($"Error occured while reseting the password.");
            }
        }

        public async Task<AuthenticationResponse> RefreshTokenAsync(string token, string ipAddress)
        {
            var refreshTokenEntity = await _dbContext.RefreshTokens
                .Include(x => x.User)
                .SingleOrDefaultAsync(x => x.Token == token);

            if (refreshTokenEntity != null && refreshTokenEntity.IsRevoked)
            {
                // Breach detected! Revoke all tokens for this user chain.
                var allUserTokens = await _dbContext.RefreshTokens
                    .Where(x => x.UserId == refreshTokenEntity.UserId)
                    .ToListAsync();

                foreach (var t in allUserTokens) t.IsRevoked = true;
                await _dbContext.SaveChangesAsync();
                _logger.LogWarning("Security breach detected for user {UserId}. All sessions terminated.", refreshTokenEntity.UserId);
                throw new ApiException("Security breach detected. All sessions terminated.");
            }

            if (refreshTokenEntity == null || refreshTokenEntity.IsRevoked || refreshTokenEntity.ExpiresAt <= DateTime.UtcNow)
                throw new ApiException("Invalid token");

            var user = await _userManager.FindByEmailAsync(refreshTokenEntity.User.IdentityId);
            if (user == null)
                throw new ApiException("Invalid token");

            // Revoke previous token
            refreshTokenEntity.IsRevoked = true;

            // Issue new
            var newRefreshTokenStr = RandomTokenString();
            var newRefreshTokenEntity = new CleanArchitecture.Core.Entities.Auth.RefreshToken
            {
                UserId = refreshTokenEntity.UserId,
                Token = newRefreshTokenStr,
                ExpiresAt = DateTime.UtcNow.AddDays(7),
                IsRevoked = false
            };
            _dbContext.RefreshTokens.Add(newRefreshTokenEntity);
            await _dbContext.SaveChangesAsync();

            var jwtToken = await GenerateJWToken(user);
            _logger.LogInformation("Token refreshed successfully for user {Email} from {IP}", user.Email, ipAddress);

            var domainUserForRefresh = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == user.Id);
            return new AuthenticationResponse
            {
                Id = Guid.Parse(user.Id),
                AppUserId = domainUserForRefresh?.Id ?? Guid.Empty,
                Email = user.Email,
                UserName = user.UserName,
                JWToken = new JwtSecurityTokenHandler().WriteToken(jwtToken),
                RefreshToken = newRefreshTokenStr,
                IsVerified = user.EmailConfirmed
            };
        }

        public async Task<bool> RevokeTokenAsync(string token, string ipAddress)
        {
            var refreshTokenEntity = await _dbContext.RefreshTokens.SingleOrDefaultAsync(x => x.Token == token);

            if (refreshTokenEntity == null || refreshTokenEntity.IsRevoked)
                throw new ApiException("Invalid token");

            refreshTokenEntity.IsRevoked = true;
            await _dbContext.SaveChangesAsync();

            _logger.LogInformation("Token revoked successfully for user {UserId} from {IP}", refreshTokenEntity.UserId, ipAddress);

            return true;
        }

        public async Task<AuthenticationResponse> RestoreAccountAsync(AuthenticationRequest request, string ipAddress)
        {
            var user = await _userManager.FindByEmailAsync(request.Email) ?? await _userManager.FindByNameAsync(request.Email);
            if (user == null)
            {
                throw new ApiException($"No Accounts Registered with {request.Email}.");
            }

            var result = await _signInManager.CheckPasswordSignInAsync(user, request.Password, lockoutOnFailure: true);
            if (!result.Succeeded)
            {
                throw new ApiException("Geçersiz kullanıcı adı veya şifre.");
            }

            var domainUser = await _dbContext.AppUsers
                .IgnoreQueryFilters()
                .FirstOrDefaultAsync(u => u.IdentityId == user.Id);

            if (domainUser == null)
            {
                throw new ApiException("Kullanıcı kaydı bulunamadı.");
            }

            if (domainUser.IsActive && domainUser.DeletedAt == null)
            {
                throw new ApiException("Bu hesap zaten aktif durumdadır.");
            }

            if (domainUser.ScheduledHardDeleteAt.HasValue && domainUser.ScheduledHardDeleteAt.Value <= DateTime.UtcNow)
            {
                throw new ApiException("15 günlük kurtarma süresi dolduğu için bu hesap geri yüklenemez.");
            }

            // Restore user account
            domainUser.IsActive = true;
            domainUser.DeletedAt = null;
            domainUser.ScheduledHardDeleteAt = null;
            domainUser.LastModified = DateTime.UtcNow;

            await _dbContext.SaveChangesAsync();
            _logger.LogInformation("Account restored successfully for user {Email}", user.Email);

            var jwtSecurityToken = await GenerateJWToken(user);
            var refreshTokenStr = RandomTokenString();
            var refreshTokenEntity = new CleanArchitecture.Core.Entities.Auth.RefreshToken
            {
                UserId = domainUser.Id,
                Token = refreshTokenStr,
                ExpiresAt = DateTime.UtcNow.AddDays(7),
                IsRevoked = false,
                CreatedByIp = ipAddress
            };
            _dbContext.RefreshTokens.Add(refreshTokenEntity);
            await _dbContext.SaveChangesAsync();

            var rolesList = await _userManager.GetRolesAsync(user);
            return new AuthenticationResponse
            {
                Id = Guid.Parse(user.Id),
                AppUserId = domainUser.Id,
                JWToken = new JwtSecurityTokenHandler().WriteToken(jwtSecurityToken),
                Email = user.Email,
                UserName = user.UserName,
                Roles = rolesList.ToList(),
                IsVerified = user.EmailConfirmed,
                RefreshToken = refreshTokenStr
            };
        }
    }
}
