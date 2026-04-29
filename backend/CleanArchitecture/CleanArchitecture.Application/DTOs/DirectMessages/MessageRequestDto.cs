using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.DTOs.DirectMessages;

public class MessageRequestDto
{
    public Guid Id { get; set; }
    public Guid ConversationId { get; set; }
    public Guid SenderId { get; set; }
    public string SenderName { get; set; } = string.Empty;
    public string? SenderAvatarUrl { get; set; }
    public MessageRequestStatus Status { get; set; }
    public DateTime SentAt { get; set; }
    public DateTime? RespondedAt { get; set; }
    // The initial message content so the recipient can preview it
    public string? PreviewContent { get; set; }
}
