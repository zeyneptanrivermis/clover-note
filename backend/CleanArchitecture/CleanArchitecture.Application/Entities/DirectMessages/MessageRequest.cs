using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.Entities.DirectMessages;

// Represents the "1-message allowance" for non-mutual followers.
// The sender can send exactly one message; the recipient accepts or rejects.
public class MessageRequest : BaseEntity
{
    public Guid ConversationId { get; set; }

    public Conversation Conversation { get; set; } = null!;

    public Guid SenderId { get; set; }

    public User Sender { get; set; } = null!;

    public Guid RecipientId { get; set; }

    public User Recipient { get; set; } = null!;

    public MessageRequestStatus Status { get; set; } = MessageRequestStatus.Pending;

    public DateTime SentAt { get; set; } = DateTime.UtcNow;

    public DateTime? RespondedAt { get; set; }
}
