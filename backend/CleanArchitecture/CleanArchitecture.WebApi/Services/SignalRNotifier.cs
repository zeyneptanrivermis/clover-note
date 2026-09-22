using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.WebApi.Hubs;
using Microsoft.AspNetCore.SignalR;

namespace CleanArchitecture.WebApi.Services;

/// <summary>
/// WebApi-layer implementation of IRealTimeNotifier using SignalR hub context.
/// Registered in DI at the WebApi layer to keep Infrastructure clean.
/// </summary>
public class SignalRNotifier : IRealTimeNotifier
{
    private readonly IHubContext<NotificationHub, INotificationHub> _hubContext;

    public SignalRNotifier(IHubContext<NotificationHub, INotificationHub> hubContext)
    {
        _hubContext = hubContext;
    }

    public async Task SendToUserAsync(string userId, string method, object payload)
    {
        var clientGroup = _hubContext.Clients.Group(userId);

        switch (method)
        {
            case nameof(INotificationHub.ReceiveNotification):
                await clientGroup.ReceiveNotification(payload);
                break;
            case nameof(INotificationHub.FollowStatusChanged):
                await clientGroup.FollowStatusChanged(payload);
                break;
            case nameof(INotificationHub.UnreadCountUpdated):
                if (payload is int count)
                    await clientGroup.UnreadCountUpdated(count);
                else if (int.TryParse(payload?.ToString(), out var parsed))
                    await clientGroup.UnreadCountUpdated(parsed);
                break;
            case nameof(INotificationHub.AddedToGroup):
                await clientGroup.AddedToGroup(payload);
                break;
            case nameof(INotificationHub.ReceiveMessage):
                await clientGroup.ReceiveMessage(payload);
                break;
            case nameof(INotificationHub.DirectUnreadCountUpdated):
                await clientGroup.DirectUnreadCountUpdated(payload);
                break;
            case nameof(INotificationHub.MessageDeleted):
                await clientGroup.MessageDeleted(payload);
                break;
            case nameof(INotificationHub.MessageEdited):
                await clientGroup.MessageEdited(payload);
                break;
            case nameof(INotificationHub.MessageRead):
                await clientGroup.MessageRead(payload);
                break;
            case nameof(INotificationHub.MessageRequestAccepted):
                await clientGroup.MessageRequestAccepted(payload);
                break;
            case nameof(INotificationHub.MessageRequestRejected):
                await clientGroup.MessageRequestRejected(payload);
                break;
            default:
                await clientGroup.ReceiveNotification(payload);
                break;
        }
    }
}
