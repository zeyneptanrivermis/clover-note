using CleanArchitecture.Core.Interfaces.DirectMessages;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Threading.Tasks;

namespace CleanArchitecture.WebApi.Controllers.DirectMessages;

[Authorize]
[Route("api/message-requests")]
[ApiController]
public class MessageRequestController : ControllerBase
{
    private readonly IDirectMessageService _dmService;

    public MessageRequestController(IDirectMessageService dmService)
    {
        _dmService = dmService;
    }

    [HttpGet]
    public async Task<IActionResult> GetMessageRequests() =>
        Ok(await _dmService.GetMessageRequestsAsync());

    [HttpPut("{requestId:guid}/accept")]
    public async Task<IActionResult> Accept(Guid requestId) =>
        Ok(await _dmService.AcceptMessageRequestAsync(requestId));

    [HttpPut("{requestId:guid}/reject")]
    public async Task<IActionResult> Reject(Guid requestId) =>
        Ok(await _dmService.RejectMessageRequestAsync(requestId));
}
