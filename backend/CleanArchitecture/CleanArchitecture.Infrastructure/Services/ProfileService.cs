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
using System.Linq;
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

    public async Task<Response<object>> GetProfileAsync()
    {
        var identityUserId = _authenticatedUser.UserId;
        var user = await _dbContext.Users
            .Include(u => u.Profile)
            .Include(u => u.UserInterests)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null) return new Response<object>("User not found.");

        var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>().FirstOrDefaultAsync(u => u.Id == identityUserId);

        return new Response<object>(new
        {
            FirstName = user.Name,
            LastName = user.Surname,
            UserName = appUser?.UserName,
            user.Profile?.Bio,
            University = user.Profile?.University?.ToString(),
            Department = user.Profile?.Department?.ToString(),
            user.Profile?.AvatarUrl,
            Interests = user.UserInterests.Select(i => i.Interest.ToString()).ToList()
        });
    }

    public async Task<Response<string>> UpdateProfileAsync(UpdateProfileRequest request)
    {
        var identityUserId = _authenticatedUser.UserId;
        var user = await _dbContext.Users
            .AsTracking()
            .Include(u => u.Profile)
            .Include(u => u.UserInterests)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null) return new Response<string>("User not found.");

        if (user.Profile == null)
        {
            user.Profile = new UserProfile
            {
                UserId = user.Id,
                FirstName = user.Name,
                LastName = user.Surname,
            };
            _dbContext.Profiles.Add(user.Profile);
        }

        if (request.Bio != null) user.Profile.Bio = request.Bio;
        if (request.Universite != null) user.Profile.University = request.Universite;
        if (request.Departman != null) user.Profile.Department = request.Departman;
        
        // Update user identity names if provided
        if (!string.IsNullOrWhiteSpace(request.Name))
        {
            user.Name = request.Name;
            user.Profile.FirstName = request.Name;
        }
        
        if (!string.IsNullOrWhiteSpace(request.Surname))
        {
            user.Surname = request.Surname;
            user.Profile.LastName = request.Surname;
        }
        
        // Synchronize with ApplicationUser Identity
        if (!string.IsNullOrWhiteSpace(request.Name) || !string.IsNullOrWhiteSpace(request.Surname))
        {
            var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>().FirstOrDefaultAsync(u => u.Id == identityUserId);
            if (appUser != null)
            {
                if (!string.IsNullOrWhiteSpace(request.Name)) appUser.FirstName = request.Name;
                if (!string.IsNullOrWhiteSpace(request.Surname)) appUser.LastName = request.Surname;
            }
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

        user.Profile.UpdatedAt = DateTime.UtcNow;
        await _dbContext.SaveChangesAsync();

        return new Response<string>("Profile updated successfully.", "Success");
    }

    public async Task<Response<string>> UploadAvatarAsync(IFormFile file)
    {
        var identityUserId = _authenticatedUser.UserId;
        var user = await _dbContext.Users
            .AsTracking()
            .Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null) return new Response<string>("User not found.");

        // Blob'a yükle
        var url = await _blobStorage.UploadAsync("avatars", file);

        // URL'yi direkt DB'ye kaydet
        if (user.Profile == null)
        {
            user.Profile = new UserProfile
            {
                UserId = user.Id,
                FirstName = user.Name,
                LastName = user.Surname,
            };
            _dbContext.Profiles.Add(user.Profile);
        }

        user.Profile.AvatarUrl = url;
        user.Profile.UpdatedAt = DateTime.UtcNow;
        await _dbContext.SaveChangesAsync();

        return new Response<string>(url);
    }

    public async Task<Response<string>> UpdateInterestsAsync(UpdateInterestsRequest request)
    {
        var identityUserId = _authenticatedUser.UserId;
        var user = await _dbContext.Users
            .AsTracking()
            .Include(u => u.UserInterests)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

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
        var identityUserId = _authenticatedUser.UserId;
        var user = await _dbContext.Users
            .Include(u => u.UserInterests)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null) return new Response<List<int>>("User not found.");

        var interests = user.UserInterests.Select(i => (int)i.Interest).ToList();
        return new Response<List<int>>(interests);
    }
    public async Task<Response<string>> DeleteUserAsync()
    {
        var identityUserId = _authenticatedUser.UserId;

        var user = await _dbContext.Users
            .AsTracking()
            .Include(u => u.Profile)
            .Include(u => u.UserInterests)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null)
            return new Response<string>("User not found.");

        if (user.Profile == null)
            return new Response<string>("Profile not found.");

        // Soft delete profile
        user.IsActive = false;
        user.DeletedAt = DateTime.UtcNow;

        // Sync with identity user
        var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>()
            .AsTracking()
            .FirstOrDefaultAsync(u => u.Id == identityUserId);
        if (appUser != null)
        {
            appUser.IsActive = false;
            appUser.DeletedAt = DateTime.UtcNow;
        }

        // Interests temizle (isteğe bağlı)
        if (user.UserInterests.Any())
        {
            _dbContext.UserInterests.RemoveRange(user.UserInterests);
        }

        // Avatar sil (opsiyonel ama iyi olur)
        if (!string.IsNullOrEmpty(user.Profile.AvatarUrl))
        {
            //await _blobStorage.DeleteAsync(user.Profile.AvatarUrl);
            user.Profile.AvatarUrl = null;
        }

        await _dbContext.SaveChangesAsync();

        return new Response<string>("Profile deleted (soft) successfully.", "Success");
    }

}