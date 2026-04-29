using CleanArchitecture.Core.DTOs.DirectMessages;
using CleanArchitecture.Core.Interfaces.DirectMessages;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Threading.Tasks;

namespace CleanArchitecture.WebApi.Controllers.DirectMessages;

[Authorize]
[Route("api/conversations")]
[ApiController]
public class ConversationController : ControllerBase
{
    private readonly IDirectMessageService _dmService;

    public ConversationController(IDirectMessageService dmService)
    {
        _dmService = dmService;
    }

    [HttpGet]
    public async Task<IActionResult> GetConversations() =>
        Ok(await _dmService.GetConversationsAsync());

    [HttpGet("{conversationId:guid}")]
    public async Task<IActionResult> GetConversation(Guid conversationId) =>
        Ok(await _dmService.GetConversationAsync(conversationId));

    /// <summary>
    /// Gets or creates a direct (1-on-1) conversation with targetUserId.
    /// If not mutually following, a MessageRequest is created automatically.
    /// </summary>
    [HttpPost("direct/{targetUserId:guid}")]
    public async Task<IActionResult> GetOrCreateDirect(Guid targetUserId) =>
        Ok(await _dmService.GetOrCreateDirectConversationAsync(targetUserId));

    [HttpPost("groups")]
    public async Task<IActionResult> CreateGroup([FromBody] CreateGroupDto dto) =>
        Ok(await _dmService.CreateGroupAsync(dto));

    [HttpPost("{conversationId:guid}/members/{targetUserId:guid}")]
    public async Task<IActionResult> AddMember(Guid conversationId, Guid targetUserId) =>
        Ok(await _dmService.AddGroupMemberAsync(conversationId, targetUserId));

    [HttpDelete("{conversationId:guid}/members/{targetUserId:guid}")]
    public async Task<IActionResult> RemoveMember(Guid conversationId, Guid targetUserId) =>
        Ok(await _dmService.RemoveGroupMemberAsync(conversationId, targetUserId));

    [HttpDelete("{conversationId:guid}/leave")]
    public async Task<IActionResult> Leave(Guid conversationId) =>
        Ok(await _dmService.LeaveConversationAsync(conversationId));

    [HttpGet("{conversationId:guid}/messages")]
    public async Task<IActionResult> GetMessages(Guid conversationId, [FromQuery] int page = 1, [FromQuery] int pageSize = 30) =>
        Ok(await _dmService.GetMessagesAsync(conversationId, page, pageSize));

    [HttpPost("{conversationId:guid}/messages")]
    public async Task<IActionResult> SendMessage(Guid conversationId, [FromBody] SendMessageDto dto) =>
        Ok(await _dmService.SendMessageAsync(conversationId, dto));

    [HttpPut("{conversationId:guid}/messages/{messageId:guid}")]
    public async Task<IActionResult> EditMessage(Guid conversationId, Guid messageId, [FromBody] EditMessageDto dto) =>
        Ok(await _dmService.EditMessageAsync(conversationId, messageId, dto));

    [HttpDelete("{conversationId:guid}/messages/{messageId:guid}")]
    public async Task<IActionResult> DeleteMessage(Guid conversationId, Guid messageId) =>
        Ok(await _dmService.DeleteMessageAsync(conversationId, messageId));

    [HttpPut("{conversationId:guid}/read")]
    public async Task<IActionResult> MarkAsRead(Guid conversationId) =>
        Ok(await _dmService.MarkAsReadAsync(conversationId));
}
