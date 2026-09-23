using System.Threading.Tasks;

namespace CleanArchitecture.Core.Interfaces;

/// <summary>
/// Strongly-typed SignalR hub client interface.
/// Defines the methods that the server can call on connected clients.
/// </summary>
public interface INotificationHub
{
    Task ReceiveNotification(object notification);
    Task FollowStatusChanged(object followStatus);
    Task UnreadCountUpdated(int count);
    Task AddedToGroup(object payload);
    Task ReceiveMessage(object message);
    Task DirectUnreadCountUpdated(object unreadInfo);
    Task MessageDeleted(object payload);
    Task MessageEdited(object payload);
    Task MessageRead(object payload);
    Task MessageRequestAccepted(object payload);
    Task MessageRequestRejected(object payload);
}
