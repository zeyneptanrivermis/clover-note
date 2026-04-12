using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Repositories;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Interfaces
{
    public interface IRepositoryInvitationService
    {
        Task<bool> InviteUserAsync(Guid repositoryId, Guid invitedUserId, Guid invitedBy, RepositoryMemberRole role);

        Task<bool> AcceptInvitationAsync(Guid invitationId, Guid userId);

        Task<bool> RejectInvitationAsync(Guid invitationId, Guid userId);

        Task<IEnumerable<RepositoryInvitationDto>> GetUserInvitationsAsync(Guid userId);
    }
}