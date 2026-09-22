#nullable enable
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Settings;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.Azure.NotificationHubs;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Newtonsoft.Json;

namespace CleanArchitecture.Infrastructure.Services;

public class PushNotificationService : IPushNotificationService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly ILogger<PushNotificationService> _logger;
    private readonly NotificationHubClient? _hubClient;
    private readonly bool _isFirebaseInitialized;
    private static readonly object _firebaseLock = new();

    public PushNotificationService(
        ApplicationDbContext dbContext,
        ILogger<PushNotificationService> logger,
        IConfiguration configuration,
        IOptions<CleanArchitecture.Core.Settings.NotificationHubSettings> hubSettings,
        IOptions<FirebaseSettings> firebaseOptions)
    {
        _dbContext = dbContext;
        _logger = logger;

        // 1. Initialize Firebase Admin if credentials are provided
        var fbSettings = firebaseOptions.Value;
        var credentialPath = fbSettings.CredentialFilePath 
            ?? configuration["Firebase:CredentialFilePath"] 
            ?? configuration["FIREBASE_CREDENTIAL_PATH"];

        // Check common paths and search parent directories for firebase-adminsdk json
        if (string.IsNullOrWhiteSpace(credentialPath) || !File.Exists(credentialPath))
        {
            var searchDirs = new[]
            {
                AppContext.BaseDirectory,
                Directory.GetCurrentDirectory(),
                Path.Combine(Directory.GetCurrentDirectory(), ".."),
                Path.Combine(Directory.GetCurrentDirectory(), "..", ".."),
                Path.Combine(Directory.GetCurrentDirectory(), "..", "..", "..")
            };

            foreach (var dir in searchDirs)
            {
                if (Directory.Exists(dir))
                {
                    if (!string.IsNullOrWhiteSpace(credentialPath))
                    {
                        var candidate = Path.Combine(dir, credentialPath);
                        if (File.Exists(candidate))
                        {
                            credentialPath = candidate;
                            break;
                        }
                    }

                    var autoMatch = Directory.GetFiles(dir, "*firebase-adminsdk*.json").FirstOrDefault();
                    if (autoMatch != null)
                    {
                        credentialPath = autoMatch;
                        break;
                    }
                }
            }
        }

        if (!string.IsNullOrWhiteSpace(credentialPath) && File.Exists(credentialPath))
        {
            lock (_firebaseLock)
            {
                if (FirebaseApp.DefaultInstance == null)
                {
                    try
                    {
                        FirebaseApp.Create(new AppOptions
                        {
                            Credential = GoogleCredential.FromFile(credentialPath),
                            ProjectId = fbSettings.ProjectId
                        });
                        _logger.LogInformation("Firebase Admin SDK successfully initialized using credentials at {Path}", credentialPath);
                    }
                    catch (Exception ex)
                    {
                        _logger.LogError(ex, "Failed to initialize Firebase Admin SDK from {Path}", credentialPath);
                    }
                }
            }
        }

        _isFirebaseInitialized = FirebaseApp.DefaultInstance != null;

        // 2. Azure Notification Hub fallback if configured
        var azureSettings = hubSettings.Value;
        if (!string.IsNullOrEmpty(azureSettings.ConnectionString) && !string.IsNullOrEmpty(azureSettings.HubName))
        {
            _hubClient = NotificationHubClient.CreateClientFromConnectionString(azureSettings.ConnectionString, azureSettings.HubName);
        }
    }

    public async Task<Response<string>> RegisterDeviceAsync(string userId, string token, PlatformType platform, string[]? tags = null)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(token))
            {
                return new Response<string>("Token cannot be empty.");
            }

            // Find domain user by Id or IdentityId
            Guid? userGuid = Guid.TryParse(userId, out var parsedGuid) ? parsedGuid : null;
            var user = await _dbContext.AppUsers
                .IgnoreQueryFilters()
                .FirstOrDefaultAsync(u => (userGuid.HasValue && u.Id == userGuid.Value) || u.IdentityId == userId);

            if (user == null)
            {
                return new Response<string>("User not found.");
            }

            // Upsert push token
            var existingToken = await _dbContext.PushTokens.AsTracking().FirstOrDefaultAsync(pt => pt.Token == token);
            if (existingToken != null)
            {
                existingToken.UserId = user.Id;
                existingToken.Platform = platform;
                existingToken.LastModified = DateTime.UtcNow;
                _logger.LogInformation("Re-assigned existing push token to User {UserId} ({Platform})", user.Id, platform);
            }
            else
            {
                var newToken = new PushToken
                {
                    UserId = user.Id,
                    Token = token,
                    Platform = platform,
                    Created = DateTime.UtcNow
                };
                _dbContext.PushTokens.Add(newToken);
                _logger.LogInformation("Registered new push token for User {UserId} ({Platform})", user.Id, platform);
            }

            await _dbContext.SaveChangesAsync();

            // Backward compatibility registration with Azure if active
            if (_hubClient != null)
            {
                try
                {
                    var registrationTags = new HashSet<string>(tags ?? Array.Empty<string>()) { $"user:{userId}" };
                    await _hubClient.CreateFcmV1NativeRegistrationAsync(token, registrationTags);
                }
                catch (Exception ex)
                {
                    _logger.LogWarning(ex, "Azure Notification Hub registration failed, but DB record was persisted.");
                }
            }

            return new Response<string>(token, "Device registered successfully.");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error registering push token for user {UserId}", userId);
            return new Response<string>($"Error registering device: {ex.Message}");
        }
    }

    public Task<Response<string>> RegisterDeviceAsync(string userId, string pnsHandle, string[] tags)
    {
        // Auto-detect platform from tags (e.g. ['flutter', 'android'] or ['flutter', 'ios'])
        var platform = PlatformType.Android;
        if (tags != null && tags.Any(t => t.Equals("ios", StringComparison.OrdinalIgnoreCase)))
        {
            platform = PlatformType.iOS;
        }

        return RegisterDeviceAsync(userId, pnsHandle, platform, tags);
    }

    public async Task<Response<bool>> UnregisterDeviceAsync(string userId, string token)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(token))
            {
                return new Response<bool>(false, "Token cannot be empty.");
            }

            var existingToken = await _dbContext.PushTokens.AsTracking().FirstOrDefaultAsync(pt => pt.Token == token);
            if (existingToken != null)
            {
                _dbContext.PushTokens.Remove(existingToken);
                await _dbContext.SaveChangesAsync();
                _logger.LogInformation("Unregistered push token for user {UserId}", userId);
            }

            return new Response<bool>(true, "Device unregistered successfully.");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error unregistering push token for user {UserId}", userId);
            return new Response<bool>(false, $"Error unregistering device: {ex.Message}");
        }
    }

    public async Task<Response<bool>> SendPushNotificationAsync(string userId, string title, string message, object? data = null)
    {
        try
        {
            // 1. Resolve recipient user's active push tokens from database
            Guid? userGuid = Guid.TryParse(userId, out var parsedGuid) ? parsedGuid : null;
            var tokens = await _dbContext.PushTokens
                .Where(pt => (userGuid.HasValue && pt.UserId == userGuid.Value) || pt.User.IdentityId == userId)
                .ToListAsync();

            if (tokens.Count == 0)
            {
                _logger.LogDebug("No push tokens registered for user {UserId}. Skipping push.", userId);
                return new Response<bool>(false, "No registered devices for this user.");
            }

            // 2. Prepare payload
            var dataDict = new Dictionary<string, string>();
            if (data != null)
            {
                foreach (var prop in data.GetType().GetProperties())
                {
                    var val = prop.GetValue(data);
                    if (val != null)
                    {
                        dataDict[prop.Name] = val.ToString() ?? "";
                    }
                }
            }

            // 3. Send via Firebase Admin if initialized
            if (_isFirebaseInitialized && FirebaseApp.DefaultInstance != null)
            {
                var multicastMessage = new MulticastMessage
                {
                    Tokens = tokens.Select(t => t.Token).Distinct().ToList(),
                    Notification = new FirebaseAdmin.Messaging.Notification
                    {
                        Title = title,
                        Body = message
                    },
                    Data = dataDict
                };

                var batchResponse = await FirebaseMessaging.DefaultInstance.SendEachForMulticastAsync(multicastMessage);
                _logger.LogInformation("FCM dispatch result for user {UserId}: {SuccessCount} success, {FailureCount} failed out of {Total} devices",
                    userId, batchResponse.SuccessCount, batchResponse.FailureCount, tokens.Count);

                // Clean up stale or unregistered tokens from DB
                var staleTokens = new List<PushToken>();
                for (int i = 0; i < batchResponse.Responses.Count; i++)
                {
                    if (!batchResponse.Responses[i].IsSuccess)
                    {
                        var errorCode = batchResponse.Responses[i].Exception?.MessagingErrorCode;
                        if (errorCode == MessagingErrorCode.Unregistered || errorCode == MessagingErrorCode.InvalidArgument)
                        {
                            staleTokens.Add(tokens[i]);
                        }
                    }
                }

                if (staleTokens.Count > 0)
                {
                    _dbContext.PushTokens.RemoveRange(staleTokens);
                    await _dbContext.SaveChangesAsync();
                    _logger.LogInformation("Purged {Count} stale push tokens from DB.", staleTokens.Count);
                }

                return new Response<bool>(batchResponse.SuccessCount > 0, "Push notification sent via FCM.");
            }

            // 4. Fallback to Azure Notification Hub if configured
            if (_hubClient != null)
            {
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
                return new Response<bool>(true, "Notification sent via Azure Notification Hub.");
            }

            _logger.LogWarning("Push notification skipped: neither Firebase nor Azure Notification Hub is configured.");
            return new Response<bool>(false, "Push notification service is not configured.");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending push notification to user {UserId}", userId);
            return new Response<bool>(false, $"Error sending notification: {ex.Message}");
        }
    }

    public async Task<Response<bool>> SendBroadcastNotificationAsync(string title, string message, object? data = null)
    {
        try
        {
            var tokens = await _dbContext.PushTokens.Select(pt => pt.Token).Distinct().ToListAsync();
            if (tokens.Count == 0)
            {
                return new Response<bool>(false, "No devices registered for broadcast.");
            }

            var dataDict = new Dictionary<string, string>();
            if (data != null)
            {
                foreach (var prop in data.GetType().GetProperties())
                {
                    var val = prop.GetValue(data);
                    if (val != null) dataDict[prop.Name] = val.ToString() ?? "";
                }
            }

            if (_isFirebaseInitialized && FirebaseApp.DefaultInstance != null)
            {
                // Send in chunks of 500 (FCM limit per multicast batch)
                const int chunkSize = 500;
                for (int i = 0; i < tokens.Count; i += chunkSize)
                {
                    var chunk = tokens.Skip(i).Take(chunkSize).ToList();
                    var multicastMessage = new MulticastMessage
                    {
                        Tokens = chunk,
                        Notification = new FirebaseAdmin.Messaging.Notification
                        {
                            Title = title,
                            Body = message
                        },
                        Data = dataDict
                    };

                    await FirebaseMessaging.DefaultInstance.SendEachForMulticastAsync(multicastMessage);
                }

                return new Response<bool>(true, "Broadcast sent successfully via FCM.");
            }

            if (_hubClient != null)
            {
                var notificationPayload = new
                {
                    message = new
                    {
                        notification = new { title = title, body = message },
                        data = data ?? new { }
                    }
                };
                var jsonPayload = JsonConvert.SerializeObject(notificationPayload);
                await _hubClient.SendFcmV1NativeNotificationAsync(jsonPayload);
                return new Response<bool>(true, "Broadcast sent successfully via Azure.");
            }

            return new Response<bool>(false, "Push notification service not configured.");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending broadcast notification");
            return new Response<bool>(false, $"Error sending broadcast: {ex.Message}");
        }
    }
}
