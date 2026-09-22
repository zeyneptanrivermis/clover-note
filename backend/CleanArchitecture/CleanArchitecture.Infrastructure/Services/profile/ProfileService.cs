#nullable enable
using System;
using System.Linq;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Profile;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using CleanArchitecture.Core.Entities;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.DTOs.User;

namespace CleanArchitecture.Infrastructure.Services;

public class ProfileService : IProfileService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IAuthenticatedUserService _authenticatedUser;
    private readonly IBlobService _blobStorage;

    public ProfileService(ApplicationDbContext dbContext, IAuthenticatedUserService authenticatedUser, IBlobService blobStorage)
    {
        _dbContext = dbContext;
        _authenticatedUser = authenticatedUser;
        _blobStorage = blobStorage;
    }

    private async Task<User?> GetCurrentUserAsync(bool tracking = false, bool includeProfile = false, bool includeInterests = false)
    {
        var query = _dbContext.AppUsers.AsQueryable();

        if (tracking)
            query = query.AsTracking();

        if (includeProfile)
            query = query.Include(u => u.Profile);

        if (includeInterests)
            query = query.Include(u => u.UserInterests);

        return await query.FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);
    }

    public async Task<Response<object>> GetProfileAsync()
    {
        try 
        {
            var user = await GetCurrentUserAsync(tracking: false, includeProfile: true, includeInterests: true);

            if (user == null) 
            {
                Console.WriteLine($"[PROFILE_ERROR] User not found for IdentityId: {_authenticatedUser.UserId}");
                return new Response<object>("User not found.");
            }

            var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>().FirstOrDefaultAsync(u => u.Id == _authenticatedUser.UserId);
            
            var followerCount = await _dbContext.Follows.CountAsync(f => f.FollowingId == user.Id && f.Status == Core.Enums.FollowStatus.Following);
            var followingCount = await _dbContext.Follows.CountAsync(f => f.FollowerId == user.Id && f.Status == Core.Enums.FollowStatus.Following);

            var notesCount = await _dbContext.Notes.CountAsync(n => n.CreatorId == user.Id && n.DeletedAt == null);
            var likesCount = await _dbContext.NoteLikes.CountAsync(nl => nl.Note.CreatorId == user.Id);

            // Mobil uygulama için hem küçük hem büyük harf varyasyonlarını tek bir standartta dönelim
            return new Response<object>(new
            {
                Id = user.Id,
                name = user.Name,
                surname = user.Surname,
                userName = appUser?.UserName,
                bio = user.Profile?.Bio,
                universityName = user.Profile?.University?.ToString(),
                departmentName = user.Profile?.Department != null ? FormatEnumName(user.Profile.Department.ToString()) : null,
                avatarUrl = user.Profile?.AvatarUrl,
                bannerUrl = user.Profile?.BannerUrl,
                isPrivate = user.Profile?.IsPrivate ?? false,
                interests = user.UserInterests.Select(i => (int)i.Interest).ToList(),
                interestNames = user.UserInterests.Select(i => FormatEnumName(i.Interest.ToString())).ToList(),
                followerCount = followerCount,
                followingCount = followingCount,
                notesCount = notesCount,
                likesCount = likesCount
            });
        }
        catch (Exception ex)
        {
            Console.WriteLine($"[PROFILE_ERROR] Critical failure: {ex.Message}");
            Console.WriteLine(ex.StackTrace);
            return new Response<object>("An error occurred while loading profile.");
        }
    }

    public async Task<Response<object>> GetProfileAsync(string userIdOrUsername)
    {
        bool isGuid = Guid.TryParse(userIdOrUsername, out Guid parsedUserId);

        var query = _dbContext.AppUsers
            .Include(u => u.Profile)
            .Include(u => u.UserInterests)
            .AsQueryable();

        User? user = null;
        CleanArchitecture.Infrastructure.Models.ApplicationUser? appUser = null;

        if (isGuid)
        {
            user = await query.FirstOrDefaultAsync(u => u.Id == parsedUserId);
            if (user != null)
            {
                appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>()
                    .FirstOrDefaultAsync(u => u.Id == user.IdentityId);
            }
        }
        else
        {
            // Search by username
            appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>()
                .FirstOrDefaultAsync(u => u.UserName.ToLower() == userIdOrUsername.ToLower());
            
            if (appUser != null)
            {
                user = await query.FirstOrDefaultAsync(u => u.IdentityId == appUser.Id);
            }
        }

        if (user == null) return new Response<object>("User not found.");

        var currentAppUser = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);
        var currentAppUserId = currentAppUser?.Id ?? Guid.Empty;

        var followStatus = await _dbContext.Follows
            .Where(f => f.FollowerId == currentAppUserId && f.FollowingId == user.Id)
            .Select(f => f.Status)
            .FirstOrDefaultAsync();

        var followerCount = await _dbContext.Follows.CountAsync(f => f.FollowingId == user.Id && f.Status == Core.Enums.FollowStatus.Following);
        var followingCount = await _dbContext.Follows.CountAsync(f => f.FollowerId == user.Id && f.Status == Core.Enums.FollowStatus.Following);
        var notesCount = await _dbContext.Notes.CountAsync(n => n.CreatorId == user.Id);
        var likesCount = await _dbContext.NoteLikes.CountAsync(nl => nl.Note.CreatorId == user.Id);

        if (user.Profile?.IsPrivate == true && currentAppUserId != user.Id && followStatus != Core.Enums.FollowStatus.Following)
        {
            // Hesap gizli ve takip etmiyoruz. Hiçbir detayı gösterme. 
            // Arayüzün profil kilidini (lock) çizebilmesi için sadece temel UI verilerini dönüyoruz.
            return new Response<object>(new
            {
                Id = user.Id,
                name = user.Name,
                surname = user.Surname,
                userName = appUser?.UserName,
                avatarUrl = user.Profile?.AvatarUrl,
                bannerUrl = user.Profile?.BannerUrl,
                isPrivate = true,
                followStatus = (int)followStatus,
                bio = (string)null,
                universityName = (string)null,
                departmentName = (string)null,
                interests = new List<string>(),
                followerCount = followerCount,
                followingCount = followingCount,
                notesCount = notesCount,
                likesCount = likesCount
            }, "This account is private.");
        }

        return new Response<object>(new
        {
            Id = user.Id,
            FirstName = user.Name,
            LastName = user.Surname,
            UserName = appUser?.UserName,
            user.Profile?.Bio,
            University = user.Profile?.University?.ToString(),
            Department = user.Profile?.Department?.ToString(),
            user.Profile?.AvatarUrl,
            BannerUrl = user.Profile?.BannerUrl,
            IsPrivate = user.Profile?.IsPrivate ?? false,
            Interests = user.UserInterests.Select(i => i.Interest.ToString()).Distinct().ToList(),
            InterestNames = user.UserInterests.Select(i => FormatEnumName(i.Interest.ToString())).Distinct().ToList(),
            FollowersCount = followerCount,
            FollowingCount = followingCount,
            NotesCount = notesCount,
            LikesCount = likesCount,
            FollowStatus = (int)followStatus
        });
    }

    private string FormatEnumName(string name)
    {
        var mappings = new Dictionary<string, string>
        {
            // Departments
            { "BilgisayarMuhendisligi", "Bilgisayar Mühendisliği" },
            { "YazilimMuhendisligi", "Yazılım Mühendisliği" },
            { "ElektrikElektronikMuhendisligi", "Elektrik-Elektronik Mühendisliği" },
            { "MakineMuhendisligi", "Makine Mühendisliği" },
            { "EndustriMuhendisligi", "Endüstri Mühendisliği" },
            { "InsaatMuhendisligi", "İnşaat Mühendisliği" },
            { "BiyomedikalMuhendisligi", "Biyomedikal Mühendisliği" },
            { "KimyaMuhendisligi", "Kimya Mühendisliği" },
            { "MetalurjiVeMalzemeMuhendisligi", "Metalurji ve Malzeme Mühendisliği" },
            { "VeriBilimi", "Veri Bilimi" },
            { "YapayZekaMuhendisligi", "Yapay Zeka Mühendisliği" },
            { "BilisimSistemleriMuhendisligi", "Bilişim Sistemleri Mühendisliği" },
            { "BilgisayarProgramciligi", "Bilgisayar Programcılığı" },
            { "ElektronikMuhendisligi", "Elektronik Mühendisliği" },
            { "MekatronikMuhendisligi", "Mekatronik Mühendisliği" },
            { "HavacilikVeUzayMuhendisligi", "Havacılık ve Uzay Mühendisliği" },
            { "Isletme", "İşletme" },
            { "Iktisat", "İktisat" },
            { "UluslararasiIliskiler", "Uluslararası İlişkiler" },
            { "DisHekimligi", "Diş Hekimliği" },
            { "Diger", "Diğer" },
            
            // Interests
            { "Yazilim", "Yazılım" },
            { "Muzik", "Müzik" },
            { "Fotograf", "Fotoğraf" },
            { "Balikcilik", "Balıkçılık" },
            { "KuşGozlemi", "Kuş Gözlemi" },
            { "Satranc", "Satranç" },
            { "Gonulluluk", "Gönüllülük" },
            { "KendinYap", "Kendin Yap" },
            { "Dikiş", "Dikiş" },
            { "Sihirbazlik", "Sihirbazlık" },
            { "Muhendislik", "Mühendislik" },
            { "YabanciDil", "Yabancı Dil" },
            { "Siir", "Şiir" },
            { "ModelYapimi", "Model Yapımı" },
            { "MasaOyunlari", "Masa Oyunları" },
            { "KagitOyunlari", "Kağıt Oyunları" },
            { "Aşçılık", "Aşçılık" }
        };

        if (mappings.TryGetValue(name, out var formatted)) return formatted;
        return System.Text.RegularExpressions.Regex.Replace(name, "(\\B[A-Z])", " $1");
    }

    public async Task<Response<string>> UpdateProfileAsync(UpdateProfileRequest request)
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: true);

        if (user == null) return new Response<string>("User not found.");

        if (user.Profile == null)
        {
            user.Profile = new UserProfile
            {
                UserId = user.Id
            };
            _dbContext.Profiles.Add(user.Profile);
        }

        if (request.Bio != null) user.Profile.Bio = request.Bio;
        if (request.Universite != null) user.Profile.University = request.Universite;
        if (request.Departman != null) user.Profile.Department = request.Departman;
        if (request.IsPrivate != null) user.Profile.IsPrivate = request.IsPrivate.Value;

        // Update user identity names if provided
        if (!string.IsNullOrWhiteSpace(request.Name))
        {
            user.Name = request.Name;
        }

        if (!string.IsNullOrWhiteSpace(request.Surname))
        {
            user.Surname = request.Surname;
        }

        if (request.Interests != null)
        {
            _dbContext.UserInterests.RemoveRange(user.UserInterests);
            foreach (var interest in request.Interests.Distinct())
            {
                _dbContext.UserInterests.Add(new Core.Entities.Profiles.UserInterest
                {
                    UserId = user.Id,
                    Interest = interest
                });
            }
        }

        await _dbContext.SaveChangesAsync();

        return new Response<string>("Profile updated successfully.", "Success");
    }

    public async Task<Response<string>> UploadAvatarAsync(IFormFile file)
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: false);

        if (user == null) return new Response<string>("User not found.");

        // Blob'a yükle
        var url = await _blobStorage.UploadAvatarAsync(user.Id.ToString(), file);

        // URL'yi direkt DB'ye kaydet
        if (user.Profile == null)
        {
            user.Profile = new UserProfile
            {
                UserId = user.Id
            };
            _dbContext.Profiles.Add(user.Profile);
        }

        user.Profile.AvatarUrl = url;
        await _dbContext.SaveChangesAsync();

        return new Response<string>(data: url);
    }

    public async Task<Response<string>> UploadBannerAsync(IFormFile file)
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: false);

        if (user == null) return new Response<string>("User not found.");

        var url = await _blobStorage.UploadBannerAsync(user.Id.ToString(), file);

        if (user.Profile == null)
        {
            user.Profile = new UserProfile { UserId = user.Id };
            _dbContext.Profiles.Add(user.Profile);
        }

        user.Profile.BannerUrl = url;
        await _dbContext.SaveChangesAsync();

        return new Response<string>(data: url);
    }

    public async Task<Response<string>> UpdateInterestsAsync(UpdateInterestsRequest request)
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: false, includeInterests: true);

        if (user == null) return new Response<string>("User not found.");

        _dbContext.UserInterests.RemoveRange(user.UserInterests);
        foreach (var interest in request.Interests.Distinct())
        {
            _dbContext.UserInterests.Add(new Core.Entities.Profiles.UserInterest
            {
                UserId = user.Id,
                Interest = interest
            });
        }

        await _dbContext.SaveChangesAsync();
        return new Response<string>("Interests updated successfully.", "Success");
    }

    public async Task<Response<List<int>>> GetInterestsAsync()
    {
        var user = await GetCurrentUserAsync(tracking: false, includeProfile: false, includeInterests: true);

        if (user == null) return new Response<List<int>>("User not found.");

        var interests = user.UserInterests.Select(i => (int)i.Interest).Distinct().ToList();
        return new Response<List<int>>(interests);
    }

    public async Task<Response<List<string>>> GetDefaultAvatarsAsync()
    {
        var urls = await _blobStorage.GetDefaultAvatarsAsync();
        return new Response<List<string>>(urls);
    }

    public async Task<Response<string>> SetDefaultAvatarAsync(string avatarUrl)
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: false);

        if (user == null) return new Response<string>("User not found.");

        if (user.Profile == null)
        {
            user.Profile = new UserProfile
            {
                UserId = user.Id
            };
            _dbContext.Profiles.Add(user.Profile);
        }

        user.Profile.AvatarUrl = avatarUrl;
        await _dbContext.SaveChangesAsync();

        return new Response<string>(avatarUrl, "Profile avatar updated successfully.");
    }

    public async Task<Response<List<string>>> GetDefaultBannersAsync()
    {
        var urls = await _blobStorage.GetDefaultBannersAsync();
        return new Response<List<string>>(urls);
    }

    public async Task<Response<string>> SetDefaultBannerAsync(string bannerUrl)
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: false);

        if (user == null) return new Response<string>("User not found.");

        if (user.Profile == null)
        {
            user.Profile = new UserProfile
            {
                UserId = user.Id
            };
            _dbContext.Profiles.Add(user.Profile);
        }

        user.Profile.BannerUrl = bannerUrl;
        await _dbContext.SaveChangesAsync();

        return new Response<string>(bannerUrl, "Profile banner updated successfully.");
    }

    public async Task<Response<string>> DeleteUserAsync()
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: true);

        if (user == null)
            return new Response<string>("User not found.");

        if (user.Profile == null)
            return new Response<string>("Profile not found.");

        // 1. Soft delete with 15-day grace period
        user.IsActive = false;
        user.DeletedAt = DateTime.UtcNow;
        user.ScheduledHardDeleteAt = DateTime.UtcNow.AddDays(15);

        // 2. Revoke all active Refresh Tokens immediately (force logout on all devices)
        var activeRefreshTokens = await _dbContext.RefreshTokens
            .AsTracking()
            .Where(rt => rt.UserId == user.Id && !rt.IsRevoked)
            .ToListAsync();
        foreach (var token in activeRefreshTokens)
        {
            token.IsRevoked = true;
        }

        // 3. Remove all Push Tokens so no notifications are dispatched to deleted user
        var pushTokens = await _dbContext.PushTokens
            .AsTracking()
            .Where(pt => pt.UserId == user.Id)
            .ToListAsync();
        if (pushTokens.Count > 0)
        {
            _dbContext.PushTokens.RemoveRange(pushTokens);
        }

        // 4. Clear user interests
        if (user.UserInterests.Any())
        {
            _dbContext.UserInterests.RemoveRange(user.UserInterests);
        }

        // 5. Clear avatar reference
        if (!string.IsNullOrEmpty(user.Profile.AvatarUrl))
        {
            user.Profile.AvatarUrl = null;
        }

        await _dbContext.SaveChangesAsync();

        return new Response<string>(
            user.ScheduledHardDeleteAt?.ToString("o") ?? "",
            $"Hesabınız silinmek üzere donduruldu. 15 gün içerisinde ({user.ScheduledHardDeleteAt:dd.MM.yyyy}) tekrar giriş yaparak hesabınızı geri yükleyebilirsiniz. Bu süre sonunda tüm verileriniz kalıcı olarak silinecektir.");
    }
}