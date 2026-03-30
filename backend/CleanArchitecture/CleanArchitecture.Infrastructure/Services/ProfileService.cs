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
        var query = _dbContext.Users.AsQueryable();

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
        var user = await GetCurrentUserAsync(tracking: false, includeProfile: true, includeInterests: true);

        if (user == null) return new Response<object>("User not found.");

        var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>().FirstOrDefaultAsync(u => u.Id == _authenticatedUser.UserId);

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
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: true);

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
            var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>().FirstOrDefaultAsync(u => u.Id == _authenticatedUser.UserId);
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
        var user = await GetCurrentUserAsync(tracking: true, includeProfile: true, includeInterests: false);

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

        // Soft delete: domain User entity (query filter buraya bakıyor)
        user.IsActive = false;
        user.DeletedAt = DateTime.UtcNow;

        // Sync with ApplicationUser (login kontrolü buraya bakıyor)
        var appUser = await _dbContext.Set<CleanArchitecture.Infrastructure.Models.ApplicationUser>()
            .AsTracking()
            .FirstOrDefaultAsync(u => u.Id == _authenticatedUser.UserId);
        if (appUser != null)
        {
            appUser.IsActive = false;
            appUser.DeletedAt = DateTime.UtcNow;
        }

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