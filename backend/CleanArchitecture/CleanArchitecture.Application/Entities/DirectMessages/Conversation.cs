using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.Entities.DirectMessages;

public class Conversation : BaseEntity
{
    public ConversationType Type { get; set; }

    public string? Name { get; set; }

    public string? AvatarUrl { get; set; }

    public Guid CreatedByUserId { get; set; }

    public User CreatedBy { get; set; } = null!;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? LastMessageAt { get; set; }

    // Group-only: whether joining requires an active subscription
    public bool IsSubscriptionRequired { get; set; }

    public ICollection<ConversationParticipant> Participants { get; set; } = new List<ConversationParticipant>();

    public ICollection<Message> Messages { get; set; } = new List<Message>();

    public MessageRequest? MessageRequest { get; set; }
}
