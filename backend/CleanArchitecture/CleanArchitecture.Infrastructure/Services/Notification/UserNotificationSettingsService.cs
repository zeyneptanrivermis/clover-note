using System;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Notification;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Notifications;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Notifications;

public class UserNotificationSettingsService : IUserNotificationSettingsService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IUserContext _userContext;

    public UserNotificationSettingsService(ApplicationDbContext dbContext, IUserContext userContext)
    {
        _dbContext = dbContext;
        _userContext = userContext;
    }

    public async Task<Response<UserNotificationSettingsDto>> GetSettingsAsync()
    {
        var userId = _userContext.UserId;

        var settings = await _dbContext.UserNotificationSettings
            .FirstOrDefaultAsync(s => s.UserId == userId);

        if (settings == null)
        {
            // Create default settings if not exists
            settings = new UserNotificationSettings
            {
                UserId = userId,
                EmailNotifications = true,
                PushNotifications = true,
                FollowNotifications = true,
                CommentNotifications = true,
                CommunityNotifications = true,
                CalendarNotifications = true,
                BadgeNotifications = true
            };

            _dbContext.UserNotificationSettings.Add(settings);
            await _dbContext.SaveChangesAsync();
        }

        var dto = MapToDto(settings);
        return new Response<UserNotificationSettingsDto>(dto);
    }

    public async Task<Response<UserNotificationSettingsDto>> UpdateSettingsAsync(UpdateUserNotificationSettingsDto dto)
    {
        var userId = _userContext.UserId;

        var settings = await _dbContext.UserNotificationSettings
            .FirstOrDefaultAsync(s => s.UserId == userId);

        if (settings == null)
        {
            settings = new UserNotificationSettings
            {
                UserId = userId,
                EmailNotifications = dto.EmailNotifications ?? true,
                PushNotifications = dto.PushNotifications ?? true,
                FollowNotifications = dto.FollowNotifications ?? true,
                CommentNotifications = dto.CommentNotifications ?? true,
                CommunityNotifications = dto.CommunityNotifications ?? true,
                CalendarNotifications = dto.CalendarNotifications ?? true,
                BadgeNotifications = dto.BadgeNotifications ?? true
            };

            _dbContext.UserNotificationSettings.Add(settings);
        }
        else
        {
            if (dto.EmailNotifications.HasValue)
                settings.EmailNotifications = dto.EmailNotifications.Value;

            if (dto.PushNotifications.HasValue)
                settings.PushNotifications = dto.PushNotifications.Value;

            if (dto.FollowNotifications.HasValue)
                settings.FollowNotifications = dto.FollowNotifications.Value;

            if (dto.CommentNotifications.HasValue)
                settings.CommentNotifications = dto.CommentNotifications.Value;

            if (dto.CommunityNotifications.HasValue)
                settings.CommunityNotifications = dto.CommunityNotifications.Value;

            if (dto.CalendarNotifications.HasValue)
                settings.CalendarNotifications = dto.CalendarNotifications.Value;

            if (dto.BadgeNotifications.HasValue)
                settings.BadgeNotifications = dto.BadgeNotifications.Value;
        }

        await _dbContext.SaveChangesAsync();

        var resultDto = MapToDto(settings);
        return new Response<UserNotificationSettingsDto>(resultDto, "Notification settings updated successfully.");
    }

    private static UserNotificationSettingsDto MapToDto(UserNotificationSettings s)
    {
        return new UserNotificationSettingsDto
        {
            UserId = s.UserId,
            EmailNotifications = s.EmailNotifications,
            PushNotifications = s.PushNotifications,
            FollowNotifications = s.FollowNotifications,
            CommentNotifications = s.CommentNotifications,
            CommunityNotifications = s.CommunityNotifications,
            CalendarNotifications = s.CalendarNotifications,
            BadgeNotifications = s.BadgeNotifications
        };
    }
}
