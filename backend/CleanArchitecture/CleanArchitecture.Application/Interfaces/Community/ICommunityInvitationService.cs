using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Community;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Community
{
    public interface ICommunityInvitationService
    {
        Task<Response<bool>> InviteUserAsync(Guid communityId, Guid invitedUserId, CommunityMemberRole role);
        Task<Response<bool>> AcceptInvitationAsync(Guid invitationId);
        Task<Response<bool>> DeclineInvitationAsync(Guid invitationId);
        Task<Response<IEnumerable<CommunityInvitationDto>>> GetUserInvitationsAsync();
        Task<Response<bool>> CancelInvitationAsync(Guid invitationId);
    }
}
