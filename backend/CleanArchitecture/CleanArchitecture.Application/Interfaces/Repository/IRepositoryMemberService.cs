using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Enums;


namespace CleanArchitecture.Core.Interfaces
{
    public interface IRepositoryMemberService
    {
        Task<IEnumerable<RepositoryMember>> GetRepositoryMembersAsync(Guid repositoryId);

        Task<bool> ChangeMemberRoleAsync(Guid repositoryId, Guid userId, RepositoryMemberRole newRole);

        Task<bool> RemoveMemberAsync(Guid repositoryId, Guid userId);

        Task<bool> LeaveRepositoryAsync(Guid repositoryId, Guid userId);
    }
}