#nullable enable
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.DirectMessages;
using CleanArchitecture.Core.Entities.DirectMessages;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.DirectMessages;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.DirectMessages;

public class DirectMessageService : IDirectMessageService
{
    private readonly ApplicationDbContext _db;
    private readonly IAuthenticatedUserService _auth;
    private readonly IRealTimeNotifier _realTime;
    private readonly INotificationService _notifications;
    private readonly IPushNotificationService _push;

    public DirectMessageService(
        ApplicationDbContext db,
        IAuthenticatedUserService auth,
        IRealTimeNotifier realTime,
        INotificationService notifications,
        IPushNotificationService push)
    {
        _db = db;
        _auth = auth;
        _realTime = realTime;
        _notifications = notifications;
        _push = push;
    }

    // ── helpers ──────────────────────────────────────────────────────────

    private async Task<Core.Entities.Auth.User?> CurrentUserAsync() =>
        await _db.AppUsers.Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.IdentityId == _auth.UserId);

    private async Task<bool> IsMutualFollowAsync(Guid userA, Guid userB) =>
        await _db.Follows.AnyAsync(f => f.FollowerId == userA && f.FollowingId == userB && f.Status == FollowStatus.Following) &&
        await _db.Follows.AnyAsync(f => f.FollowerId == userB && f.FollowingId == userA && f.Status == FollowStatus.Following);

    private async Task<int> CountUnreadForParticipantAsync(ConversationParticipant participant)
    {
        if (participant.LastReadAt != null)
        {
            return await _db.Messages.CountAsync(m =>
                m.ConversationId == participant.ConversationId &&
                m.SentAt > participant.LastReadAt &&
                m.SenderId != participant.UserId);
        }

        return await _db.Messages.CountAsync(m =>
            m.ConversationId == participant.ConversationId &&
            m.SenderId != participant.UserId);
    }

    private static ConversationDto MapConversation(Conversation c, Guid currentUserId, Message? last)
    {
        int unread = last == null ? 0 : 0; // calculated separately when needed
        return new ConversationDto
        {
            Id = c.Id,
            Type = c.Type,
            Name = c.Name,
            AvatarUrl = c.AvatarUrl,
            IsSubscriptionRequired = c.IsSubscriptionRequired,
            CreatedAt = c.CreatedAt,
            LastMessageAt = c.LastMessageAt,
            RequestStatus = c.MessageRequest?.Status,
            LastMessage = last == null ? null : new MessagePreviewDto
            {
                Id = last.Id,
                Content = last.IsDeleted ? null : last.Content,
                Type = last.Type,
                SenderName = last.Sender?.Name ?? string.Empty,
                SentAt = last.SentAt
            },
            Participants = c.Participants.Select(p => new ParticipantDto
            {
                UserId = p.UserId,
                Name = p.User?.Name ?? string.Empty,
                AvatarUrl = p.User?.Profile?.AvatarUrl,
                Role = p.Role,
                IsActive = p.IsActive
            }).ToList()
        };
    }

    private static MessageDto MapMessage(Message m, Guid currentUserId, Guid? lastReadMessageId)
    {
        return new MessageDto
        {
            Id = m.Id,
            ConversationId = m.ConversationId,
            SenderId = m.SenderId,
            SenderName = m.Sender?.Name ?? string.Empty,
            SenderAvatarUrl = m.Sender?.Profile?.AvatarUrl,
            Content = m.IsDeleted ? null : m.Content,
            Type = m.Type,
            SharedReferenceId = m.SharedReferenceId,
            SentAt = m.SentAt,
            EditedAt = m.EditedAt,
            IsDeleted = m.IsDeleted,
            IsRead = false,
            ReplyTo = m.ReplyToMessage == null ? null : new ReplyPreviewDto
            {
                MessageId = m.ReplyToMessage.Id,
                SenderName = m.ReplyToMessage.Sender?.Name ?? string.Empty,
                Content = m.ReplyToMessage.IsDeleted ? null : m.ReplyToMessage.Content,
                Type = m.ReplyToMessage.Type
            }
        };
    }

    // ── Conversations ─────────────────────────────────────────────────────

    public async Task<Response<List<ConversationDto>>> GetConversationsAsync()
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<List<ConversationDto>>("User not found.");

        var conversations = await _db.Conversations
            .Include(c => c.Participants).ThenInclude(p => p.User).ThenInclude(u => u.Profile)
            .Include(c => c.MessageRequest)
            .Where(c => c.Participants.Any(p => p.UserId == currentUser.Id && p.IsActive))
            .OrderByDescending(c => c.LastMessageAt ?? c.CreatedAt)
            .ToListAsync();

        var result = new List<ConversationDto>();
        foreach (var c in conversations)
        {
            var last = await _db.Messages
                .Include(m => m.Sender).ThenInclude(u => u.Profile)
                .Where(m => m.ConversationId == c.Id)
                .OrderByDescending(m => m.SentAt)
                .FirstOrDefaultAsync();

            var participant = c.Participants.FirstOrDefault(p => p.UserId == currentUser.Id);
            var dto = MapConversation(c, currentUser.Id, last);

            // Unread count: messages after the participant's LastReadMessageId
            if (participant?.LastReadAt != null)
            {
                dto.UnreadCount = await _db.Messages
                    .CountAsync(m => m.ConversationId == c.Id && m.SentAt > participant.LastReadAt && m.SenderId != currentUser.Id);
            }
            else
            {
                dto.UnreadCount = await _db.Messages
                    .CountAsync(m => m.ConversationId == c.Id && m.SenderId != currentUser.Id);
            }

            result.Add(dto);
        }

        return new Response<List<ConversationDto>>(result);
    }

    public async Task<Response<ConversationDto>> GetConversationAsync(Guid conversationId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<ConversationDto>("User not found.");

        var conversation = await _db.Conversations
            .Include(c => c.Participants).ThenInclude(p => p.User).ThenInclude(u => u.Profile)
            .Include(c => c.MessageRequest)
            .FirstOrDefaultAsync(c => c.Id == conversationId &&
                                      c.Participants.Any(p => p.UserId == currentUser.Id && p.IsActive));

        if (conversation == null)
            return new Response<ConversationDto>("Conversation not found.");

        var last = await _db.Messages
            .Include(m => m.Sender).ThenInclude(u => u.Profile)
            .Where(m => m.ConversationId == conversationId)
            .OrderByDescending(m => m.SentAt)
            .FirstOrDefaultAsync();

        return new Response<ConversationDto>(MapConversation(conversation, currentUser.Id, last));
    }

    public async Task<Response<ConversationDto>> GetOrCreateDirectConversationAsync(Guid targetUserId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<ConversationDto>("User not found.");

        if (currentUser.Id == targetUserId)
            return new Response<ConversationDto>("Cannot start a conversation with yourself.");

        var targetUser = await _db.AppUsers.Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.Id == targetUserId);
        if (targetUser == null)
            return new Response<ConversationDto>("User not found.");

        // Check if a direct conversation already exists between the two users
        var existing = await _db.Conversations
            .Include(c => c.Participants).ThenInclude(p => p.User).ThenInclude(u => u.Profile)
            .Include(c => c.MessageRequest)
            .FirstOrDefaultAsync(c =>
                c.Type == ConversationType.Direct &&
                c.Participants.Any(p => p.UserId == currentUser.Id) &&
                c.Participants.Any(p => p.UserId == targetUserId));

        if (existing != null)
        {
            var last = await _db.Messages
                .Include(m => m.Sender).ThenInclude(u => u.Profile)
                .Where(m => m.ConversationId == existing.Id)
                .OrderByDescending(m => m.SentAt)
                .FirstOrDefaultAsync();
            return new Response<ConversationDto>(MapConversation(existing, currentUser.Id, last));
        }

        bool isMutual = await IsMutualFollowAsync(currentUser.Id, targetUserId);

        var conversation = new Conversation
        {
            Type = ConversationType.Direct,
            CreatedByUserId = currentUser.Id,
            CreatedAt = DateTime.UtcNow,
            Participants = new List<ConversationParticipant>
            {
                new() { UserId = currentUser.Id, Role = GroupMemberRole.Admin },
                new() { UserId = targetUserId, Role = GroupMemberRole.Member }
            }
        };

        _db.Conversations.Add(conversation);

        if (!isMutual)
        {
            // Non-mutual: attach a pending message request
            var request = new MessageRequest
            {
                ConversationId = conversation.Id,
                SenderId = currentUser.Id,
                RecipientId = targetUserId,
                Status = MessageRequestStatus.Pending
            };
            _db.MessageRequests.Add(request);
        }

        await _db.SaveChangesAsync();

        // Reload with navigation properties
        var created = await _db.Conversations
            .Include(c => c.Participants).ThenInclude(p => p.User).ThenInclude(u => u.Profile)
            .Include(c => c.MessageRequest)
            .FirstAsync(c => c.Id == conversation.Id);

        return new Response<ConversationDto>(MapConversation(created, currentUser.Id, null));
    }

    public async Task<Response<ConversationDto>> CreateGroupAsync(CreateGroupDto dto)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<ConversationDto>("User not found.");

        if (string.IsNullOrWhiteSpace(dto.Name))
            return new Response<ConversationDto>("Group name is required.");

        var participants = new List<ConversationParticipant>
        {
            new() { UserId = currentUser.Id, Role = GroupMemberRole.Admin }
        };

        foreach (var memberId in dto.MemberUserIds.Distinct())
        {
            if (memberId == currentUser.Id) continue;

            bool isMutual = await IsMutualFollowAsync(currentUser.Id, memberId);
            if (!isMutual)
                return new Response<ConversationDto>($"You can only invite users you mutually follow. User {memberId} is not mutually followed.");

            participants.Add(new ConversationParticipant { UserId = memberId, Role = GroupMemberRole.Member });
        }

        var conversation = new Conversation
        {
            Type = ConversationType.Group,
            Name = dto.Name,
            AvatarUrl = dto.AvatarUrl,
            IsSubscriptionRequired = dto.IsSubscriptionRequired,
            CreatedByUserId = currentUser.Id,
            CreatedAt = DateTime.UtcNow,
            Participants = participants
        };

        _db.Conversations.Add(conversation);
        await _db.SaveChangesAsync();

        // Notify members
        foreach (var p in participants.Where(p => p.UserId != currentUser.Id))
        {
            var member = await _db.AppUsers.FirstOrDefaultAsync(u => u.Id == p.UserId);
            if (member != null)
            {
                await _realTime.SendToUserAsync(member.IdentityId, "AddedToGroup", new { conversationId = conversation.Id, groupName = dto.Name });

                await _notifications.CreateNotificationAsync(
                    userId: p.UserId,
                    actorId: currentUser.Id,
                    type: conversation.IsSubscriptionRequired ? "paid_dm_group_invite" : "dm_group_invite",
                    title: $"{currentUser.Name} seni {dto.Name} grubuna davet etti",
                    message: conversation.IsSubscriptionRequired ? "Bu grup abonelik gerektiriyor." : null,
                    referenceType: "Conversation",
                    referenceId: conversation.Id);
            }
        }

        var created = await _db.Conversations
            .Include(c => c.Participants).ThenInclude(pp => pp.User).ThenInclude(u => u.Profile)
            .FirstAsync(c => c.Id == conversation.Id);

        return new Response<ConversationDto>(MapConversation(created, currentUser.Id, null), "Group created.");
    }

    public async Task<Response<object>> AddGroupMemberAsync(Guid conversationId, Guid targetUserId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var conversation = await _db.Conversations
            .Include(c => c.Participants)
            .FirstOrDefaultAsync(c => c.Id == conversationId && c.Type == ConversationType.Group);

        if (conversation == null)
            return new Response<object>("Group not found.");

        var callerParticipant = conversation.Participants.FirstOrDefault(p => p.UserId == currentUser.Id && p.IsActive);
        if (callerParticipant == null || callerParticipant.Role != GroupMemberRole.Admin)
            return new Response<object>("Only group admins can add members.");

        bool isMutual = await IsMutualFollowAsync(currentUser.Id, targetUserId);
        if (!isMutual)
            return new Response<object>("You can only invite users you mutually follow.");

        if (conversation.Participants.Any(p => p.UserId == targetUserId && p.IsActive))
            return new Response<object>("User is already in the group.");

        var existing = conversation.Participants.FirstOrDefault(p => p.UserId == targetUserId);
        if (existing != null)
        {
            // Re-activate
            _db.Entry(existing).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
            existing.IsActive = true;
        }
        else
        {
            _db.ConversationParticipants.Add(new ConversationParticipant
            {
                ConversationId = conversationId,
                UserId = targetUserId,
                Role = GroupMemberRole.Member
            });
        }

        await _db.SaveChangesAsync();

        var member = await _db.AppUsers.FirstOrDefaultAsync(u => u.Id == targetUserId);
        if (member != null)
        {
            await _realTime.SendToUserAsync(member.IdentityId, "AddedToGroup", new { conversationId, groupName = conversation.Name });

            await _notifications.CreateNotificationAsync(
                userId: targetUserId,
                actorId: currentUser.Id,
                type: conversation.IsSubscriptionRequired ? "paid_dm_group_invite" : "dm_group_invite",
                title: $"{currentUser.Name} seni {conversation.Name ?? "DM grubu"} grubuna davet etti",
                message: conversation.IsSubscriptionRequired ? "Bu grup abonelik gerektiriyor." : null,
                referenceType: "Conversation",
                referenceId: conversationId);
        }

        return new Response<object>(new { }, "Member added.");
    }

    public async Task<Response<object>> RemoveGroupMemberAsync(Guid conversationId, Guid targetUserId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var conversation = await _db.Conversations
            .Include(c => c.Participants)
            .FirstOrDefaultAsync(c => c.Id == conversationId && c.Type == ConversationType.Group);

        if (conversation == null)
            return new Response<object>("Group not found.");

        var callerParticipant = conversation.Participants.FirstOrDefault(p => p.UserId == currentUser.Id && p.IsActive);
        if (callerParticipant == null || callerParticipant.Role != GroupMemberRole.Admin)
            return new Response<object>("Only group admins can remove members.");

        var target = conversation.Participants.FirstOrDefault(p => p.UserId == targetUserId && p.IsActive);
        if (target == null)
            return new Response<object>("User is not in the group.");

        _db.Entry(target).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        target.IsActive = false;
        await _db.SaveChangesAsync();

        return new Response<object>(new { }, "Member removed.");
    }

    public async Task<Response<object>> LeaveConversationAsync(Guid conversationId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var participant = await _db.ConversationParticipants
            .FirstOrDefaultAsync(p => p.ConversationId == conversationId && p.UserId == currentUser.Id && p.IsActive);

        if (participant == null)
            return new Response<object>("You are not part of this conversation.");

        _db.Entry(participant).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        participant.IsActive = false;
        await _db.SaveChangesAsync();

        return new Response<object>(new { }, "Left conversation.");
    }

    // ── Messages ──────────────────────────────────────────────────────────

    public async Task<Response<List<MessageDto>>> GetMessagesAsync(Guid conversationId, int page, int pageSize)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<List<MessageDto>>("User not found.");

        bool isParticipant = await _db.ConversationParticipants
            .AnyAsync(p => p.ConversationId == conversationId && p.UserId == currentUser.Id && p.IsActive);

        if (!isParticipant)
            return new Response<List<MessageDto>>("Access denied.");

        var messages = await _db.Messages
            .Include(m => m.Sender).ThenInclude(u => u.Profile)
            .Include(m => m.ReplyToMessage).ThenInclude(r => r!.Sender)
            .Where(m => m.ConversationId == conversationId)
            .OrderByDescending(m => m.SentAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        var participant = await _db.ConversationParticipants
            .FirstOrDefaultAsync(p => p.ConversationId == conversationId && p.UserId == currentUser.Id);

        var dtos = messages
            .OrderBy(m => m.SentAt)
            .Select(m => MapMessage(m, currentUser.Id, participant?.LastReadMessageId))
            .ToList();

        var otherReadTimes = await _db.ConversationParticipants
            .Where(p => p.ConversationId == conversationId && p.UserId != currentUser.Id && p.IsActive && p.LastReadAt != null)
            .Select(p => p.LastReadAt)
            .ToListAsync();

        foreach (var dto in dtos.Where(d => d.SenderId == currentUser.Id))
        {
            dto.IsRead = otherReadTimes.Any(readAt => readAt >= dto.SentAt);
        }

        return new Response<List<MessageDto>>(dtos);
    }

    public async Task<Response<MessageDto>> SendMessageAsync(Guid conversationId, SendMessageDto dto)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<MessageDto>("User not found.");

        var conversation = await _db.Conversations
            .Include(c => c.Participants)
            .Include(c => c.MessageRequest)
            .FirstOrDefaultAsync(c => c.Id == conversationId);

        if (conversation == null)
            return new Response<MessageDto>("Conversation not found.");

        var callerParticipant = conversation.Participants
            .FirstOrDefault(p => p.UserId == currentUser.Id && p.IsActive);

        if (callerParticipant == null)
            return new Response<MessageDto>("Access denied.");

        // ── Message request gate ──────────────────────────────────────────
        if (conversation.MessageRequest != null)
        {
            var req = conversation.MessageRequest;

            if (req.Status == MessageRequestStatus.Rejected)
                return new Response<MessageDto>("Message request was rejected.");

            if (req.Status == MessageRequestStatus.Pending && req.SenderId == currentUser.Id)
            {
                // Sender already used their 1-message allowance
                bool alreadySent = await _db.Messages
                    .AnyAsync(m => m.ConversationId == conversationId && m.SenderId == currentUser.Id);
                if (alreadySent)
                    return new Response<MessageDto>("Awaiting the recipient's response to your message request.");
            }

            if (req.Status == MessageRequestStatus.Pending && req.RecipientId == currentUser.Id)
                return new Response<MessageDto>("Accept the message request to reply.");
        }

        // ── Subscription gate ─────────────────────────────────────────────
        if (conversation.IsSubscriptionRequired)
        {
            // Placeholder: actual subscription check would use IPaidAccessService
            // For now, only the group admin (creator) can bypass this check
            bool isAdmin = callerParticipant.Role == GroupMemberRole.Admin;
            if (!isAdmin)
                return new Response<MessageDto>("An active subscription is required to send messages in this group.");
        }

        // ── Validate referenced message ───────────────────────────────────
        if (dto.ReplyToMessageId.HasValue)
        {
            bool replyExists = await _db.Messages
                .AnyAsync(m => m.Id == dto.ReplyToMessageId && m.ConversationId == conversationId);
            if (!replyExists)
                return new Response<MessageDto>("Reply target message not found.");
        }

        var message = new Message
        {
            ConversationId = conversationId,
            SenderId = currentUser.Id,
            Content = dto.Content,
            Type = dto.Type,
            SharedReferenceId = dto.SharedReferenceId,
            ReplyToMessageId = dto.ReplyToMessageId,
            SentAt = DateTime.UtcNow
        };

        _db.Messages.Add(message);

        // Update last message timestamp on conversation
        _db.Entry(conversation).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        conversation.LastMessageAt = message.SentAt;

        await _db.SaveChangesAsync();

        // Reload navigation props
        var saved = await _db.Messages
            .Include(m => m.Sender).ThenInclude(u => u.Profile)
            .Include(m => m.ReplyToMessage).ThenInclude(r => r!.Sender)
            .FirstAsync(m => m.Id == message.Id);

        var messageDto = MapMessage(saved, currentUser.Id, null);

        // ── Real-time delivery to participants ────────────────────────────
        foreach (var p in conversation.Participants.Where(p => p.UserId != currentUser.Id && p.IsActive))
        {
            var recipient = await _db.AppUsers.FirstOrDefaultAsync(u => u.Id == p.UserId);
            if (recipient != null)
            {
                await _realTime.SendToUserAsync(recipient.IdentityId, "ReceiveMessage", messageDto);

                var unreadCount = await CountUnreadForParticipantAsync(p);
                await _realTime.SendToUserAsync(recipient.IdentityId, "DirectUnreadCountUpdated",
                    new { conversationId, unreadCount });
            }
        }

        // ── Notify non-mutual recipient about message request ─────────────
        if (conversation.MessageRequest?.Status == MessageRequestStatus.Pending)
        {
            var recipientId = conversation.MessageRequest.RecipientId;
            var recipient = await _db.AppUsers.FirstOrDefaultAsync(u => u.Id == recipientId);
            if (recipient != null)
            {
                await _notifications.CreateNotificationAsync(
                    userId: recipientId,
                    actorId: currentUser.Id,
                    type: "message_request",
                    title: $"{currentUser.Name} sana mesaj isteği gönderdi",
                    message: dto.Content,
                    referenceType: "Conversation",
                    referenceId: conversationId);

                await _push.SendPushNotificationAsync(
                    userId: recipientId.ToString(),
                    title: "Yeni Mesaj İsteği",
                    message: $"{currentUser.Name} sana mesaj gönderdi.");
            }
        }

        return new Response<MessageDto>(messageDto, "Message sent.");
    }

    public async Task<Response<object>> DeleteMessageAsync(Guid conversationId, Guid messageId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var message = await _db.Messages
            .FirstOrDefaultAsync(m => m.Id == messageId && m.ConversationId == conversationId);

        if (message == null)
            return new Response<object>("Message not found.");

        if (message.SenderId != currentUser.Id)
            return new Response<object>("You can only delete your own messages.");

        _db.Entry(message).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        message.IsDeleted = true;
        await _db.SaveChangesAsync();

        var conversation = await _db.Conversations
            .Include(c => c.Participants)
            .FirstOrDefaultAsync(c => c.Id == conversationId);

        if (conversation != null)
        {
            foreach (var p in conversation.Participants.Where(p => p.UserId != currentUser.Id && p.IsActive))
            {
                var recipient = await _db.AppUsers.FirstOrDefaultAsync(u => u.Id == p.UserId);
                if (recipient != null)
                    await _realTime.SendToUserAsync(recipient.IdentityId, "MessageDeleted", new { messageId, conversationId });
            }
        }

        return new Response<object>(new { }, "Message deleted.");
    }

    public async Task<Response<MessageDto>> EditMessageAsync(Guid conversationId, Guid messageId, EditMessageDto dto)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<MessageDto>("User not found.");

        if (string.IsNullOrWhiteSpace(dto.Content))
            return new Response<MessageDto>("Message content is required.");

        var message = await _db.Messages
            .Include(m => m.Sender).ThenInclude(u => u.Profile)
            .Include(m => m.ReplyToMessage).ThenInclude(r => r!.Sender)
            .FirstOrDefaultAsync(m => m.Id == messageId && m.ConversationId == conversationId);

        if (message == null)
            return new Response<MessageDto>("Message not found.");

        if (message.SenderId != currentUser.Id)
            return new Response<MessageDto>("You can only edit your own messages.");

        if (message.IsDeleted)
            return new Response<MessageDto>("Deleted messages cannot be edited.");

        if (message.Type != MessageType.Text)
            return new Response<MessageDto>("Only text messages can be edited.");

        _db.Entry(message).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        message.Content = dto.Content.Trim();
        message.EditedAt = DateTime.UtcNow;

        await _db.SaveChangesAsync();

        var editedDto = MapMessage(message, currentUser.Id, null);

        var conversation = await _db.Conversations
            .Include(c => c.Participants)
            .FirstOrDefaultAsync(c => c.Id == conversationId);

        if (conversation != null)
        {
            foreach (var p in conversation.Participants.Where(p => p.UserId != currentUser.Id && p.IsActive))
            {
                var recipient = await _db.AppUsers.FirstOrDefaultAsync(u => u.Id == p.UserId);
                if (recipient != null)
                    await _realTime.SendToUserAsync(recipient.IdentityId, "MessageEdited", editedDto);
            }
        }

        return new Response<MessageDto>(editedDto, "Message edited.");
    }

    public async Task<Response<object>> MarkAsReadAsync(Guid conversationId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var participant = await _db.ConversationParticipants
            .FirstOrDefaultAsync(p => p.ConversationId == conversationId && p.UserId == currentUser.Id && p.IsActive);

        if (participant == null)
            return new Response<object>("Access denied.");

        var readUntil = DateTime.UtcNow;
        var hasUnreadIncomingMessages = await _db.Messages.AnyAsync(m =>
            m.ConversationId == conversationId &&
            m.SenderId != currentUser.Id &&
            (participant.LastReadAt == null || m.SentAt > participant.LastReadAt) &&
            m.SentAt <= readUntil);

        var lastMessage = await _db.Messages
            .Where(m => m.ConversationId == conversationId)
            .OrderByDescending(m => m.SentAt)
            .FirstOrDefaultAsync();

        _db.Entry(participant).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        participant.LastReadMessageId = lastMessage?.Id;
        participant.LastReadAt = readUntil;

        await _db.SaveChangesAsync();

        var unreadCount = await CountUnreadForParticipantAsync(participant);
        await _realTime.SendToUserAsync(currentUser.IdentityId, "DirectUnreadCountUpdated",
            new { conversationId, unreadCount });

        var conversation = await _db.Conversations
            .Include(c => c.Participants)
            .FirstOrDefaultAsync(c => c.Id == conversationId);

        if (conversation != null && hasUnreadIncomingMessages)
        {
            foreach (var p in conversation.Participants.Where(p => p.UserId != currentUser.Id && p.IsActive))
            {
                var recipient = await _db.AppUsers.FirstOrDefaultAsync(u => u.Id == p.UserId);
                if (recipient != null)
                    await _realTime.SendToUserAsync(recipient.IdentityId, "MessageRead",
                        new { conversationId, readerId = currentUser.Id, readAt = participant.LastReadAt });
            }
        }

        return new Response<object>(new { }, "Marked as read.");
    }

    // ── Message Requests ─────────────────────────────────────────────────

    public async Task<Response<List<MessageRequestDto>>> GetMessageRequestsAsync()
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<List<MessageRequestDto>>("User not found.");

        var requests = await _db.MessageRequests
            .Include(r => r.Sender).ThenInclude(u => u.Profile)
            .Where(r => r.RecipientId == currentUser.Id && r.Status == MessageRequestStatus.Pending)
            .OrderByDescending(r => r.SentAt)
            .ToListAsync();

        var result = new List<MessageRequestDto>();
        foreach (var r in requests)
        {
            var preview = await _db.Messages
                .Where(m => m.ConversationId == r.ConversationId)
                .OrderBy(m => m.SentAt)
                .Select(m => m.Content)
                .FirstOrDefaultAsync();

            result.Add(new MessageRequestDto
            {
                Id = r.Id,
                ConversationId = r.ConversationId,
                SenderId = r.SenderId,
                SenderName = $"{r.Sender?.Name} {r.Sender?.Surname}".Trim(),
                SenderAvatarUrl = r.Sender?.Profile?.AvatarUrl,
                Status = r.Status,
                SentAt = r.SentAt,
                RespondedAt = r.RespondedAt,
                PreviewContent = preview
            });
        }

        return new Response<List<MessageRequestDto>>(result);
    }

    public async Task<Response<object>> AcceptMessageRequestAsync(Guid requestId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var request = await _db.MessageRequests
            .Include(r => r.Sender)
            .FirstOrDefaultAsync(r => r.Id == requestId && r.RecipientId == currentUser.Id);

        if (request == null)
            return new Response<object>("Message request not found.");

        if (request.Status != MessageRequestStatus.Pending)
            return new Response<object>("Request is no longer pending.");

        _db.Entry(request).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        request.Status = MessageRequestStatus.Accepted;
        request.RespondedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();

        // Notify sender
        if (request.Sender != null)
        {
            await _realTime.SendToUserAsync(request.Sender.IdentityId, "MessageRequestAccepted",
                new { conversationId = request.ConversationId });

            await _push.SendPushNotificationAsync(
                userId: request.SenderId.ToString(),
                title: "Mesaj İsteğin Kabul Edildi",
                message: $"{currentUser.Name} mesaj isteğini kabul etti.");
        }

        return new Response<object>(new { conversationId = request.ConversationId }, "Message request accepted.");
    }

    public async Task<Response<object>> RejectMessageRequestAsync(Guid requestId)
    {
        var currentUser = await CurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var request = await _db.MessageRequests
            .Include(r => r.Sender)
            .FirstOrDefaultAsync(r => r.Id == requestId && r.RecipientId == currentUser.Id);

        if (request == null)
            return new Response<object>("Message request not found.");

        if (request.Status != MessageRequestStatus.Pending)
            return new Response<object>("Request is no longer pending.");

        _db.Entry(request).State = Microsoft.EntityFrameworkCore.EntityState.Modified;
        request.Status = MessageRequestStatus.Rejected;
        request.RespondedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();

        if (request.Sender != null)
            await _realTime.SendToUserAsync(request.Sender.IdentityId, "MessageRequestRejected",
                new { conversationId = request.ConversationId });

        return new Response<object>(new { }, "Message request rejected.");
    }
}
