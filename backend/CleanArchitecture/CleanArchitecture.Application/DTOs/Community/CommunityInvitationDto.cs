using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Community
{
    public class CommunityInvitationDto
    {
        public Guid Id { get; set; }
        public Guid CommunityId { get; set; }
        public string CommunityName { get; set; }
        public Guid InvitedUserId { get; set; }
        public Guid InvitedBy { get; set; }
        public string InvitedByName { get; set; }
        public CommunityMemberRole InvitedRole { get; set; }
        public InvitationStatus Status { get; set; }
        public DateTime ExpiresAt { get; set; }
    }
}
