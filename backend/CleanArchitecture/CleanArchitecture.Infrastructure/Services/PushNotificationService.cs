#nullable enable
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Settings;
using CleanArchitecture.Core.Wrappers;
using Microsoft.Azure.NotificationHubs;
using Microsoft.Extensions.Options;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace CleanArchitecture.Infrastructure.Services;

public class PushNotificationService : IPushNotificationService
{
    private readonly NotificationHubClient? _hubClient;
    private readonly CleanArchitecture.Core.Settings.NotificationHubSettings _settings;

    public PushNotificationService(IOptions<CleanArchitecture.Core.Settings.NotificationHubSettings> settings)
    {
        _settings = settings.Value;
        
        if (!string.IsNullOrEmpty(_settings.ConnectionString) && !string.IsNullOrEmpty(_settings.HubName))
        {
            _hubClient = NotificationHubClient.CreateClientFromConnectionString(_settings.ConnectionString, _settings.HubName);
        }
    }

    public async Task<Response<string>> RegisterDeviceAsync(string userId, string pnsHandle, string[] tags)
    {
        try
        {
            if (_hubClient == null) return new Response<string>("Azure Notification Hub is not configured.");

            // Add userId as a tag for direct targeting
            var registrationTags = new HashSet<string>(tags) { $"user:{userId}" };
            
            var registration = await _hubClient.CreateFcmV1NativeRegistrationAsync(pnsHandle, registrationTags);
            return new Response<string>(registration.RegistrationId, "Device registered successfully.");
        }
        catch (Exception ex)
        {
            return new Response<string>($"Error registering device: {ex.Message}");
        }
    }

    public async Task<Response<bool>> SendPushNotificationAsync(string userId, string title, string message, object? data = null)
    {
        try
        {
            if (_hubClient == null) return new Response<bool>(false, "Azure Notification Hub is not configured.");

            var notificationPayload = new
            {
                message = new
                {
                    notification = new
                    {
                        title = title,
                        body = message
                    },
                    data = data ?? new { }
                }
            };

            var jsonPayload = JsonConvert.SerializeObject(notificationPayload);
            await _hubClient.SendFcmV1NativeNotificationAsync(jsonPayload, $"user:{userId}");
            
            return new Response<bool>(true, "Notification sent successfully.");
        }
        catch (Exception ex)
        {
            return new Response<bool>(false, $"Error sending notification: {ex.Message}");
        }
    }

    public async Task<Response<bool>> SendBroadcastNotificationAsync(string title, string message, object? data = null)
    {
        try
        {
            if (_hubClient == null) return new Response<bool>(false, "Azure Notification Hub is not configured.");

            var notificationPayload = new
            {
                message = new
                {
                    notification = new
                    {
                        title = title,
                        body = message
                    },
                    data = data ?? new { }
                }
            };

            var jsonPayload = JsonConvert.SerializeObject(notificationPayload);
            await _hubClient.SendFcmV1NativeNotificationAsync(jsonPayload);
            
            return new Response<bool>(true, "Broadcast sent successfully.");
        }
        catch (Exception ex)
        {
            return new Response<bool>(false, $"Error sending broadcast: {ex.Message}");
        }
    }
}
