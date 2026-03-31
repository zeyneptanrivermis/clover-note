using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers;

[Authorize]
[Route("api/[controller]")]
[ApiController]
public class NotificationController : ControllerBase
{
    private readonly INotificationService _notificationService;
    private readonly IPushNotificationService _pushNotificationService;
    private readonly IAuthenticatedUserService _authenticatedUser;

    public NotificationController(
        INotificationService notificationService, 
        IPushNotificationService pushNotificationService,
        IAuthenticatedUserService authenticatedUser)
    {
        _notificationService = notificationService;
        _pushNotificationService = pushNotificationService;
        _authenticatedUser = authenticatedUser;
    }

    [HttpGet]
    public async Task<IActionResult> GetNotifications([FromQuery] int page = 1, [FromQuery] int pageSize = 20)
    {
        return Ok(await _notificationService.GetNotificationsAsync(page, pageSize));
    }

    [HttpPut("{id}/read")]
    public async Task<IActionResult> MarkAsRead(Guid id)
    {
        return Ok(await _notificationService.MarkAsReadAsync(id));
    }

    [HttpPut("read-all")]
    public async Task<IActionResult> MarkAllAsRead()
    {
        return Ok(await _notificationService.MarkAllAsReadAsync());
    }

    [HttpGet("unread-count")]
    public async Task<IActionResult> GetUnreadCount()
    {
        return Ok(await _notificationService.GetUnreadCountAsync());
    }

    [HttpPost("register")]
    public async Task<IActionResult> RegisterDevice([FromBody] DeviceRegistrationRequest request)
    {
        return Ok(await _pushNotificationService.RegisterDeviceAsync(
            _authenticatedUser.UserId, 
            request.Token, 
            request.Tags ?? new string[] { "default" }));
    }
}

public class DeviceRegistrationRequest
{
    public string Token { get; set; } = string.Empty;
    public string[]? Tags { get; set; }
}
