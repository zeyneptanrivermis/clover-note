using System;
using System.Security.Claims;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace CleanArchitecture.WebApi.Hubs;

[Authorize]
public class NotificationHub : Hub<INotificationHub>
{
    public override async Task OnConnectedAsync()
    {
        // JWT'deki "uid" claim'ini al — bu Identity userId'dir
        var identityUserId = Context.User?.FindFirst("uid")?.Value;

        if (!string.IsNullOrEmpty(identityUserId))
        {
            // Her kullanıcıyı Identity userId ile grupluyoruz
            // Servisler de aynı Identity userId'yi kullanarak mesaj gönderir
            await Groups.AddToGroupAsync(Context.ConnectionId, identityUserId);
        }

        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        var identityUserId = Context.User?.FindFirst("uid")?.Value;

        if (!string.IsNullOrEmpty(identityUserId))
        {
            await Groups.RemoveFromGroupAsync(Context.ConnectionId, identityUserId);
        }

        await base.OnDisconnectedAsync(exception);
    }
}
