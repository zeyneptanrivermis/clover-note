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
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null) return new Response<object>("User not found.");

        return new Response<object>(new
        {
            FirstName = user.Name,
            LastName = user.Surname,
            user.Profile?.Bio,
            user.Profile?.University,
            user.Profile?.Department,
            user.Profile?.AvatarUrl
        });
    }

    public async Task<Response<string>> UpdateProfileAsync(UpdateProfileRequest request)
    {
        var identityUserId = _authenticatedUser.UserId;
        var user = await _dbContext.Users
            .AsTracking()
            .Include(u => u.Profile)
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
}