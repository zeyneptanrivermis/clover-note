using System;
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

    public ProfileService(ApplicationDbContext dbContext, IAuthenticatedUserService authenticatedUser)
    {
        _dbContext = dbContext;
        _authenticatedUser = authenticatedUser;
    }

    public async Task<Response<object>> GetProfileAsync()
    {
        var identityUserId = _authenticatedUser.UserId;

        var user = await _dbContext.Users
            .Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null) return new Response<object>("User not found.", false);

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

        if (user == null) return new Response<string>("User not found.", false);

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
        if (request.AvatarUrl != null) user.Profile.AvatarUrl = request.AvatarUrl;

        user.Profile.UpdatedAt = DateTime.UtcNow;

        await _dbContext.SaveChangesAsync();

        return new Response<string>("Profile updated successfully.", "Success");
    }

    public async Task<Response<string>> UploadAvatarAsync(IFormFile file)
    {
        // Mock implementation for now
        // In a real app, this would upload to Azure/S3 and return the URL
        var fileName = $"{Guid.NewGuid()}_{file.FileName}";
        var mockUrl = $"https://clovernote.blob.core.windows.net/avatars/{fileName}";

        return new Response<string>(mockUrl, "Avatar uploaded successfully.");
    }

    public async Task<Response<string>> UpdateInterestsAsync(UpdateInterestsRequest request)
    {
        var identityUserId = _authenticatedUser.UserId;

        var user = await _dbContext.Users
            .AsTracking()
            .Include(u => u.UserInterests)
            .FirstOrDefaultAsync(u => u.IdentityId == identityUserId);

        if (user == null) return new Response<string>("User not found.", false);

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
}
