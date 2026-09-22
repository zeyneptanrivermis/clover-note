#nullable enable
using System;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Infrastructure.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace CleanArchitecture.Infrastructure.Services.profile;

public class UserDataPurgeService : IUserDataPurgeService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly UserManager<ApplicationUser> _userManager;
    private readonly IFileStorage? _fileStorage;
    private readonly ILogger<UserDataPurgeService> _logger;

    public UserDataPurgeService(
        ApplicationDbContext dbContext,
        UserManager<ApplicationUser> userManager,
        ILogger<UserDataPurgeService> logger,
        IFileStorage? fileStorage = null)
    {
        _dbContext = dbContext;
        _userManager = userManager;
        _fileStorage = fileStorage;
        _logger = logger;
    }

    public async Task<Response<bool>> HardDeleteUserAsync(Guid userId)
    {
        using var transaction = await _dbContext.Database.BeginTransactionAsync();
        try
        {
            // 1. Fetch user ignoring all soft-delete query filters
            var user = await _dbContext.AppUsers
                .IgnoreQueryFilters()
                .Include(u => u.Profile)
                .Include(u => u.UserInterests)
                .Include(u => u.UserBadges)
                .Include(u => u.PushTokens)
                .Include(u => u.RefreshTokens)
                .Include(u => u.NotificationSettings)
                .FirstOrDefaultAsync(u => u.Id == userId);

            if (user == null)
            {
                return new Response<bool>(false, "User not found.");
            }

            _logger.LogInformation("Starting GDPR hard delete / data purge for User {UserId} ({IdentityId})", user.Id, user.IdentityId);

            // 2. Delete cloud storage binaries (Avatar, Banner)
            if (_fileStorage != null && user.Profile != null)
            {
                if (!string.IsNullOrEmpty(user.Profile.AvatarUrl))
                {
                    try { await _fileStorage.DeleteFileAsync(user.Profile.AvatarUrl); }
                    catch (Exception ex) { _logger.LogWarning(ex, "Could not delete avatar binary: {Url}", user.Profile.AvatarUrl); }
                }

                if (!string.IsNullOrEmpty(user.Profile.BannerUrl))
                {
                    try { await _fileStorage.DeleteFileAsync(user.Profile.BannerUrl); }
                    catch (Exception ex) { _logger.LogWarning(ex, "Could not delete banner binary: {Url}", user.Profile.BannerUrl); }
                }
            }

            // 3. Delete auth & profile artifacts: PushTokens, RefreshTokens, NotificationSettings, Badges, Profile
            if (user.PushTokens.Any()) _dbContext.PushTokens.RemoveRange(user.PushTokens);
            if (user.RefreshTokens.Any()) _dbContext.RefreshTokens.RemoveRange(user.RefreshTokens);
            if (user.UserInterests.Any()) _dbContext.UserInterests.RemoveRange(user.UserInterests);
            if (user.UserBadges.Any()) _dbContext.UserBadge.RemoveRange(user.UserBadges);
            if (user.NotificationSettings != null) _dbContext.UserNotificationSettings.Remove(user.NotificationSettings);
            if (user.Profile != null) _dbContext.Profiles.Remove(user.Profile);

            // 4. Communities ownership resolution
            var ownedCommunities = await _dbContext.Communities
                .IgnoreQueryFilters()
                .Where(c => c.OwnerId == user.Id || c.CreatedBy == user.IdentityId)
                .ToListAsync();

            foreach (var community in ownedCommunities)
            {
                var otherMember = await _dbContext.CommunityMembers
                    .IgnoreQueryFilters()
                    .Where(m => m.CommunityId == community.Id && m.UserId != user.Id && !m.IsBanned)
                    .OrderByDescending(m => m.Role)
                    .ThenBy(m => m.JoinedAt)
                    .FirstOrDefaultAsync();

                if (otherMember != null)
                {
                    // Transfer ownership to next eligible member
                    otherMember.Role = CommunityMemberRole.Owner;
                    community.OwnerId = otherMember.UserId;
                    _logger.LogInformation("Transferred community {CommunityId} ownership to member {NewOwnerId}", community.Id, otherMember.UserId);
                }
                else
                {
                    // Sole member community -> mark archived
                    community.IsActive = false;
                    community.DeletedAt = DateTime.UtcNow;
                }
            }

            // Remove user's community memberships
            var memberships = await _dbContext.CommunityMembers
                .IgnoreQueryFilters()
                .Where(m => m.UserId == user.Id)
                .ToListAsync();
            _dbContext.CommunityMembers.RemoveRange(memberships);

            // 5. Clean up personal repositories and their notes
            var userRepositories = await _dbContext.Repositories
                .IgnoreQueryFilters()
                .Include(r => r.Notes)
                    .ThenInclude(n => n.Versions)
                .Where(r => r.OwnerId == user.Id)
                .ToListAsync();

            foreach (var repo in userRepositories)
            {
                foreach (var note in repo.Notes)
                {
                    if (_fileStorage != null)
                    {
                        foreach (var version in note.Versions)
                        {
                            if (!string.IsNullOrEmpty(version.FileUrl))
                            {
                                try { await _fileStorage.DeleteFileAsync(version.FileUrl); }
                                catch (Exception ex) { _logger.LogWarning(ex, "Could not delete note binary: {Url}", version.FileUrl); }
                            }
                        }
                    }
                    _dbContext.Notes.Remove(note);
                }
                _dbContext.Repositories.Remove(repo);
            }

            // 6. Delete domain User record
            _dbContext.AppUsers.Remove(user);
            await _dbContext.SaveChangesAsync();

            // 7. Delete ASP.NET Identity User (frees email and username)
            var appUser = await _userManager.FindByIdAsync(user.IdentityId);
            if (appUser != null)
            {
                var identityResult = await _userManager.DeleteAsync(appUser);
                if (!identityResult.Succeeded)
                {
                    _logger.LogWarning("Errors deleting ASP.NET Identity user: {Errors}",
                        string.Join(", ", identityResult.Errors.Select(e => e.Description)));
                }
            }

            await transaction.CommitAsync();
            _logger.LogInformation("GDPR hard delete completed successfully for User {UserId}", user.Id);

            return new Response<bool>(true, "User and associated personal data permanently deleted.");
        }
        catch (Exception ex)
        {
            await transaction.RollbackAsync();
            _logger.LogError(ex, "Error during hard delete for User {UserId}", userId);
            return new Response<bool>(false, $"Failed to execute hard delete: {ex.Message}");
        }
    }

    public async Task<Response<int>> ProcessScheduledHardDeletesAsync()
    {
        var expiredUsers = await _dbContext.AppUsers
            .IgnoreQueryFilters()
            .Where(u => !u.IsActive && u.ScheduledHardDeleteAt.HasValue && u.ScheduledHardDeleteAt.Value <= DateTime.UtcNow)
            .Select(u => u.Id)
            .ToListAsync();

        _logger.LogInformation("Processing scheduled hard deletes for {Count} expired accounts", expiredUsers.Count);

        int successfulDeletions = 0;
        foreach (var userId in expiredUsers)
        {
            var result = await HardDeleteUserAsync(userId);
            if (result.Succeeded && result.Data)
            {
                successfulDeletions++;
            }
        }

        return new Response<int>(successfulDeletions, $"Successfully processed {successfulDeletions} expired accounts.");
    }
}
