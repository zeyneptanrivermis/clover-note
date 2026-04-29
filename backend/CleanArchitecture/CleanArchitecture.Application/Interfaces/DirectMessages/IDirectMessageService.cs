using CleanArchitecture.Core.DTOs.DirectMessages;
using CleanArchitecture.Core.Wrappers;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace CleanArchitecture.Core.Interfaces.DirectMessages;

public interface IDirectMessageService
{
    // ── Conversations ─────────────────────────────────────────────────────
    Task<Response<List<ConversationDto>>> GetConversationsAsync();
    Task<Response<ConversationDto>> GetConversationAsync(Guid conversationId);

    // Gets or creates a direct (1-on-1) conversation with a user.
    // If not mutually following, a message request is created instead.
    Task<Response<ConversationDto>> GetOrCreateDirectConversationAsync(Guid targetUserId);

    Task<Response<ConversationDto>> CreateGroupAsync(CreateGroupDto dto);
    Task<Response<object>> AddGroupMemberAsync(Guid conversationId, Guid targetUserId);
    Task<Response<object>> RemoveGroupMemberAsync(Guid conversationId, Guid targetUserId);
    Task<Response<object>> LeaveConversationAsync(Guid conversationId);

    // ── Messages ──────────────────────────────────────────────────────────
    Task<Response<List<MessageDto>>> GetMessagesAsync(Guid conversationId, int page, int pageSize);
    Task<Response<MessageDto>> SendMessageAsync(Guid conversationId, SendMessageDto dto);
    Task<Response<MessageDto>> EditMessageAsync(Guid conversationId, Guid messageId, EditMessageDto dto);
    Task<Response<object>> DeleteMessageAsync(Guid conversationId, Guid messageId);
    Task<Response<object>> MarkAsReadAsync(Guid conversationId);

    // ── Message Requests ─────────────────────────────────────────────────
    Task<Response<List<MessageRequestDto>>> GetMessageRequestsAsync();
    Task<Response<object>> AcceptMessageRequestAsync(Guid requestId);
    Task<Response<object>> RejectMessageRequestAsync(Guid requestId);
}
