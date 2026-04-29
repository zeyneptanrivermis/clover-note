using CleanArchitecture.Core.Enums;
using System;

namespace CleanArchitecture.Core.DTOs.DirectMessages;

public class SendMessageDto
{
    public string? Content { get; set; }
    public MessageType Type { get; set; } = MessageType.Text;
    public Guid? SharedReferenceId { get; set; }
    public Guid? ReplyToMessageId { get; set; }
}
