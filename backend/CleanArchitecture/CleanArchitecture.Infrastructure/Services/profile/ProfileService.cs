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
    private readonly BlobStorageService _blobStorage;

    public ProfileService(ApplicationDbContext dbContext, IAuthenticatedUserService authenticatedUser, BlobStorageService blobStorage)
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
<<<<<<< Updated upstream:backend/CleanArchitecture/CleanArchitecture.Infrastructure/Services/ProfileService.cs
        var user = await GetCurrentUserAsync(tracking: false, includeProfile: true, includeInterests: true);

        if (user == null) return new Response<object>("User not found.");

        var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>().FirstOrDefaultAsync(u => u.Id == _authenticatedUser.UserId);

        var followerCount = await _dbContext.Follows.CountAsync(f => f.FollowingId == user.Id && f.Status == Core.Enums.FollowStatus.Following);
        var followingCount = await _dbContext.Follows.CountAsync(f => f.FollowerId == user.Id && f.Status == Core.Enums.FollowStatus.Following);

        var notesCount = await _dbContext.Notes.CountAsync(n => n.CreatorId == user.Id);
        var likesCount = await _dbContext.NoteLikes.CountAsync(nl => nl.Note.CreatorId == user.Id);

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
            IsPrivate = user.Profile?.IsPrivate ?? false,
            Interests = user.UserInterests.Select(i => i.Interest.ToString()).ToList(),
            FollowerCount = followerCount,
            FollowingCount = followingCount
        });
=======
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

            var notesCount = await _dbContext.Notes.CountAsync(n => n.CreatorId == user.Id);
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
                departmentName = user.Profile?.Department?.ToString(),
                avatarUrl = user.Profile?.AvatarUrl,
                isPrivate = user.Profile?.IsPrivate ?? false,
                interests = user.UserInterests.Select(i => (int)i.Interest).ToList(),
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
>>>>>>> Stashed changes:backend/CleanArchitecture/CleanArchitecture.Infrastructure/Services/profile/ProfileService.cs
    }

    public async Task<Response<object>> GetProfileAsync(Guid userId)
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
                FirstName = user.Name,
                LastName = user.Surname,
                UserName = appUser?.UserName,
                AvatarUrl = user.Profile?.AvatarUrl,
                IsPrivate = true,
                FollowStatus = (int)followStatus,
                Bio = (string)null,
                University = (string)null,
                Department = (string)null,
                Interests = new List<string>(),
                FollowersCount = followerCount, // İstiyorsanız bunu 0 yapabilirsiniz, Instagram gibi uygulamalarda sayılar görünür ancak liste açılamaz.
                FollowingCount = followingCount,
                NotesCount = notesCount,
                LikesCount = likesCount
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
            IsPrivate = user.Profile?.IsPrivate ?? false,
<<<<<<< Updated upstream:backend/CleanArchitecture/CleanArchitecture.Infrastructure/Services/ProfileService.cs
            Interests = user.UserInterests.Select(i => i.Interest.ToString()).ToList(),
            FollowerCount = followerCount,
=======
            Interests = user.UserInterests.Select(i => (int)i.Interest).ToList(),
            FollowersCount = followerCount,
>>>>>>> Stashed changes:backend/CleanArchitecture/CleanArchitecture.Infrastructure/Services/profile/ProfileService.cs
            FollowingCount = followingCount,
            NotesCount = notesCount,
            LikesCount = likesCount,
            FollowStatus = (int)followStatus
        });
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
            foreach (var interest in request.Interests)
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

    public async Task<Response<string>> UpdateInterestsAsync(UpdateInterestsRequest request)
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: false, includeInterests: true);

        if (user == null) return new Response<string>("User not found.");

        _dbContext.UserInterests.RemoveRange(user.UserInterests);
        foreach (var interest in request.Interests)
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

        var interests = user.UserInterests.Select(i => (int)i.Interest).ToList();
        return new Response<List<int>>(interests);
    }

    public async Task<Response<string>> DeleteUserAsync()
    {
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: true);

        if (user == null)
            return new Response<string>("User not found.");

        if (user.Profile == null)
            return new Response<string>("Profile not found.");

        // Soft delete: domain User entity (query filter - authenticate check buraya bakıyor)
        user.IsActive = false;
        user.DeletedAt = DateTime.UtcNow;

        // Interests temizle
        if (user.UserInterests.Any())
        {
            _dbContext.UserInterests.RemoveRange(user.UserInterests);
        }

        // Avatar temizle
        if (!string.IsNullOrEmpty(user.Profile.AvatarUrl))
        {
            //await _blobStorage.DeleteAsync(user.Profile.AvatarUrl);
            user.Profile.AvatarUrl = null;
        }

        await _dbContext.SaveChangesAsync();

        return new Response<string>("Profile deleted (soft) successfully.", "Success");
    }
}