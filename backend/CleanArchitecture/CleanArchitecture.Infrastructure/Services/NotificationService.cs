#nullable enable
using System;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notification;
using CleanArchitecture.Core.Entities.Notifications;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using CleanArchitecture.Core.Entities.Auth;

namespace CleanArchitecture.Infrastructure.Services;

public class NotificationService : INotificationService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IAuthenticatedUserService _authenticatedUser;
    private readonly IRealTimeNotifier _realTimeNotifier;
    private readonly IPushNotificationService _pushNotificationService;

    public NotificationService(
        ApplicationDbContext dbContext,
        IAuthenticatedUserService authenticatedUser,
        IRealTimeNotifier realTimeNotifier,
        IPushNotificationService pushNotificationService)
    {
        _dbContext = dbContext;
        _authenticatedUser = authenticatedUser;
        _realTimeNotifier = realTimeNotifier;
        _pushNotificationService = pushNotificationService;
    }

    public async Task<Response<object>> CreateNotificationAsync(
        Guid userId, Guid actorId, string type, string title,
        string? message, string referenceType, Guid referenceId)
    {
        // Kendine bildirim gönderme
        if (userId == actorId)
            return new Response<object>("Cannot send notification to self.");

        var notification = new Notification
        {
            UserId = userId,
            ActorId = actorId,
            Type = type,
            Title = title,
            Message = message,
            ReferenceType = referenceType,
            ReferenceId = referenceId,
            IsRead = false
        };

        _dbContext.Notifications.Add(notification);
        await _dbContext.SaveChangesAsync();

        // Actor bilgilerini çek
        var actor = await _dbContext.AppUsers
            .Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.Id == actorId);

        // Hedef kullanıcının IdentityId'sini al (SignalR grubu bu ID ile oluşturuluyor)
        var targetUser = await _dbContext.AppUsers
            .FirstOrDefaultAsync(u => u.Id == userId);

        var dto = MapToDto(notification, actor);

        // SignalR ile gerçek zamanlı bildirim gönder (IdentityId üzerinden)
        if (targetUser != null)
        {
            var groupId = targetUser.IdentityId;
            await _realTimeNotifier.SendToUserAsync(groupId, "ReceiveNotification", dto);

            // Push Notification gönder
            await _pushNotificationService.SendPushNotificationAsync(
                userId: targetUser.IdentityId,
                title: title,
                message: message ?? "",
                data: new
                {
                    type = type,
                    referenceType = referenceType,
                    referenceId = referenceId.ToString()
                }
            );

            // Okunmamış sayıyı güncelle
            var unreadCount = await _dbContext.Notifications
                .CountAsync(n => n.UserId == userId && !n.IsRead);
            await _realTimeNotifier.SendToUserAsync(groupId, "UnreadCountUpdated", unreadCount);
        }

        return new Response<object>(dto, "Notification created.");
    }

    private NotificationDto MapToDto(Notification n, User? actor = null)
    {
        var activeActor = actor ?? n.Actor;
        return new NotificationDto
        {
            Id = n.Id,
            Type = n.Type,
            Title = n.Title,
            Message = n.Message,
            ActorId = n.ActorId,
            ActorName = activeActor != null ? $"{activeActor.Name} {activeActor.Surname}" : "Bilinmeyen",
            ActorAvatarUrl = activeActor?.Profile?.AvatarUrl,
            ReferenceType = n.ReferenceType,
            ReferenceId = n.ReferenceId,
            IsRead = n.IsRead,
            CreatedAt = n.Created,
            TimeAgo = CalculateTimeAgo(n.Created)
        };
    }

    public async Task<Response<object>> GetNotificationsAsync(int page, int pageSize)
    {
        if (_authenticatedUser.UserId == null)
            return new Response<object>("User not authenticated.");

        var currentUser = await _dbContext.AppUsers
            .FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);

        if (currentUser == null)
            return new Response<object>("User not found.");

        var query = _dbContext.Notifications
            .Include(n => n.Actor)
                .ThenInclude(u => u.Profile)
            .Where(n => n.UserId == currentUser.Id)
            .OrderByDescending(n => n.Created);

        var totalCount = await query.CountAsync();

        var notifications = await query
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        var dtos = notifications.Select(n => MapToDto(n)).ToList();

        return new Response<object>(new
        {
            Items = dtos,
            TotalCount = totalCount,
            Page = page,
            PageSize = pageSize
        });
    }

    public async Task<Response<string>> MarkAsReadAsync(Guid notificationId)
    {
        if (_authenticatedUser.UserId == null)
            return new Response<string>("User not authenticated.");

        var currentUser = await _dbContext.AppUsers
            .FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);

        if (currentUser == null)
            return new Response<string>("User not found.");

        var notification = await _dbContext.Notifications
            .AsTracking()
            .FirstOrDefaultAsync(n => n.Id == notificationId && n.UserId == currentUser.Id);

        if (notification == null)
            return new Response<string>("Notification not found.");

        notification.IsRead = true;
        await _dbContext.SaveChangesAsync();

        // Okunmamış sayıyı güncelle
        var unreadCount = await _dbContext.Notifications
            .CountAsync(n => n.UserId == currentUser.Id && !n.IsRead);

        await _realTimeNotifier.SendToUserAsync(currentUser.IdentityId, "UnreadCountUpdated", unreadCount);

        return new Response<string>("Notification marked as read.", "Success");
    }

    public async Task<Response<string>> MarkAllAsReadAsync()
    {
        if (_authenticatedUser.UserId == null)
            return new Response<string>("User not authenticated.");

        var currentUser = await _dbContext.AppUsers
            .FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);

        if (currentUser == null)
            return new Response<string>("User not found.");

        var unreadNotifications = await _dbContext.Notifications
            .AsTracking()
            .Where(n => n.UserId == currentUser.Id && !n.IsRead)
            .ToListAsync();

        foreach (var notification in unreadNotifications)
        {
            notification.IsRead = true;
        }

        await _dbContext.SaveChangesAsync();

        await _realTimeNotifier.SendToUserAsync(currentUser.IdentityId, "UnreadCountUpdated", 0);

        return new Response<string>("All notifications marked as read.", "Success");
    }

    public async Task<Response<int>> GetUnreadCountAsync()
    {
        if (_authenticatedUser.UserId == null)
            return new Response<int>("User not authenticated.");

        var currentUser = await _dbContext.AppUsers
            .FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);

        if (currentUser == null)
            return new Response<int>("User not found.");

        var count = await _dbContext.Notifications
            .CountAsync(n => n.UserId == currentUser.Id && !n.IsRead);

        return new Response<int>(count);
    }

    private static string CalculateTimeAgo(DateTime createdAt)
    {
        var span = DateTime.UtcNow - createdAt;

        if (span.TotalMinutes < 1) return "Az önce";
        if (span.TotalMinutes < 60) return $"{(int)span.TotalMinutes}dk önce";
        if (span.TotalHours < 24) return $"{(int)span.TotalHours}sa önce";
        if (span.TotalDays < 7) return $"{(int)span.TotalDays}g önce";
        if (span.TotalDays < 30) return $"{(int)(span.TotalDays / 7)}h önce";
        return $"{(int)(span.TotalDays / 30)}ay önce";
    }
}
