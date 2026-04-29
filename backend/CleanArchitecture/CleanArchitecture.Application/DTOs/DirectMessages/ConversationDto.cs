using CleanArchitecture.Core.Enums;
using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.DTOs.DirectMessages;

public class ConversationDto
{
    public Guid Id { get; set; }
    public ConversationType Type { get; set; }
    public string? Name { get; set; }
    public string? AvatarUrl { get; set; }
    public bool IsSubscriptionRequired { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? LastMessageAt { get; set; }
    public MessagePreviewDto? LastMessage { get; set; }
    public int UnreadCount { get; set; }
    public List<ParticipantDto> Participants { get; set; } = new();
    // For pending message request conversations
    public MessageRequestStatus? RequestStatus { get; set; }
}

public class MessagePreviewDto
{
    public Guid Id { get; set; }
    public string? Content { get; set; }
    public MessageType Type { get; set; }
    public string SenderName { get; set; } = string.Empty;
    public DateTime SentAt { get; set; }
}

public class ParticipantDto
{
    public Guid UserId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }
    public GroupMemberRole Role { get; set; }
    public bool IsActive { get; set; }
}
