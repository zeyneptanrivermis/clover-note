using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.DTOs.DirectMessages;

public class MessageDto
{
    public Guid Id { get; set; }
    public Guid ConversationId { get; set; }
    public Guid SenderId { get; set; }
    public string SenderName { get; set; } = string.Empty;
    public string? SenderAvatarUrl { get; set; }
    public string? Content { get; set; }
    public MessageType Type { get; set; }
    public Guid? SharedReferenceId { get; set; }
    public ReplyPreviewDto? ReplyTo { get; set; }
    public DateTime SentAt { get; set; }
    public DateTime? EditedAt { get; set; }
    public bool IsDeleted { get; set; }
    public bool IsRead { get; set; }
}

public class ReplyPreviewDto
{
    public Guid MessageId { get; set; }
    public string SenderName { get; set; } = string.Empty;
    public string? Content { get; set; }
    public MessageType Type { get; set; }
}
