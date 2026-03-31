using System.Threading.Tasks;

namespace CleanArchitecture.Core.Interfaces;

/// <summary>
/// Abstraction for sending real-time notifications to connected clients.
/// Infrastructure/WebApi can implement this via SignalR.
/// This keeps the Application/Infrastructure layers decoupled from SignalR Hub types.
/// </summary>
public interface IRealTimeNotifier
{
    Task SendToUserAsync(string userId, string method, object payload);
}
