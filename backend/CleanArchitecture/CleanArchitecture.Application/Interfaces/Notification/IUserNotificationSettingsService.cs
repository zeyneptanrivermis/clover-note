using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Notification;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Notifications;

public interface IUserNotificationSettingsService
{
    Task<Response<UserNotificationSettingsDto>> GetSettingsAsync();
    Task<Response<UserNotificationSettingsDto>> UpdateSettingsAsync(UpdateUserNotificationSettingsDto dto);
}
