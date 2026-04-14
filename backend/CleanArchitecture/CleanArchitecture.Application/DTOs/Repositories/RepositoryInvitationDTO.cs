using System;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Repositories
{
    public class RepositoryInvitationDto
    {
        public Guid Id { get; set; }
        public Guid RepositoryId { get; set; }
        public string RepositoryName { get; set; } = null!;
        public Guid InvitedUserId { get; set; }
        public string InvitedUserName { get; set; } = null!;
        public Guid InvitedBy { get; set; }
        public string InvitedByName { get; set; } = null!;
        public RepositoryMemberRole Role { get; set; }
        public InvitationStatus Status { get; set; }
        public DateTime ExpiresAt { get; set; }
    }
}