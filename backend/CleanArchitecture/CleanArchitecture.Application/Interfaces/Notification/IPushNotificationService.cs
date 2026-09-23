using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces;

public interface IPushNotificationService
{
    Task<Response<string>> RegisterDeviceAsync(string userId, string token, PlatformType platform, string[]? tags = null);
    Task<Response<string>> RegisterDeviceAsync(string userId, string pnsHandle, string[] tags);
    Task<Response<bool>> UnregisterDeviceAsync(string userId, string token);
    Task<Response<bool>> SendPushNotificationAsync(string userId, string title, string message, object? data = null);
    Task<Response<bool>> SendBroadcastNotificationAsync(string title, string message, object? data = null);
}
