using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces;

public interface INotificationService
{
    Task<Response<object>> CreateNotificationAsync(Guid userId, Guid actorId, string type, string title, string? message, string referenceType, Guid referenceId);
    Task<Response<object>> GetNotificationsAsync(int page, int pageSize);
    Task<Response<string>> MarkAsReadAsync(Guid notificationId);
    Task<Response<string>> MarkAllAsReadAsync();
    Task<Response<int>> GetUnreadCountAsync();
}
