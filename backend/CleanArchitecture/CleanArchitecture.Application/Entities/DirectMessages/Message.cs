using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.Entities.DirectMessages;

public class Message : BaseEntity
{
    public Guid ConversationId { get; set; }

    public Conversation Conversation { get; set; } = null!;

    public Guid SenderId { get; set; }

    public User Sender { get; set; } = null!;

    public string? Content { get; set; }

    public MessageType Type { get; set; } = MessageType.Text;

    // FK to the shared entity (Post / Note / Repository)
    public Guid? SharedReferenceId { get; set; }

    // Reply threading
    public Guid? ReplyToMessageId { get; set; }

    public Message? ReplyToMessage { get; set; }

    public DateTime SentAt { get; set; } = DateTime.UtcNow;

    public DateTime? EditedAt { get; set; }

    public bool IsDeleted { get; set; }
}
