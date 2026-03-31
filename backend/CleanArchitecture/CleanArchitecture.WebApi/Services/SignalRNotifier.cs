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
    private readonly IHubContext<NotificationHub> _hubContext;

    public SignalRNotifier(IHubContext<NotificationHub> hubContext)
    {
        _hubContext = hubContext;
    }

    public async Task SendToUserAsync(string userId, string method, object payload)
    {
        await _hubContext.Clients.Group(userId).SendAsync(method, payload);
    }
}
