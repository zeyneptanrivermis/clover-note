using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.Entities.DirectMessages;

public class ConversationParticipant
{
    public Guid ConversationId { get; set; }

    public Guid UserId { get; set; }

    public Conversation Conversation { get; set; } = null!;

    public User User { get; set; } = null!;

    public GroupMemberRole Role { get; set; } = GroupMemberRole.Member;

    public DateTime JoinedAt { get; set; } = DateTime.UtcNow;

    public bool IsActive { get; set; } = true;

    // Last message the participant has read — used for unread count calculation
    public Guid? LastReadMessageId { get; set; }

    public DateTime? LastReadAt { get; set; }
}
