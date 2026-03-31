using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces;

public interface IPushNotificationService
{
    Task<Response<string>> RegisterDeviceAsync(string userId, string pnsHandle, string[] tags);
    Task<Response<bool>> SendPushNotificationAsync(string userId, string title, string message, object? data = null);
    Task<Response<bool>> SendBroadcastNotificationAsync(string title, string message, object? data = null);
}
