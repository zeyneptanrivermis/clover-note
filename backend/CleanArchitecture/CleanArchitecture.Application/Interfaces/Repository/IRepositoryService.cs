using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Repositories;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Interfaces.Service
{
    public interface IRepositoryService
    {
        Task<RepositoryListDto> CreateRepositoryAsync(string name, string? description, VisibilityType visibility, string? color);

        Task<RepositoryListDto?> GetRepositoryByIdAsync(Guid repositoryId);

        Task<IEnumerable<RepositoryListDto>> GetUserRepositoriesAsync();
        Task<IEnumerable<RepositoryListDto>> GetOtherUserRepositoriesAsync(Guid userId);
        Task<IEnumerable<RepositoryListDto>> GetCommunityRepositoriesAsync(Guid communityId);

        Task<bool> UpdateRepositoryAsync(Guid repositoryId, string name, string? description, VisibilityType visibility, string? color);

        Task<bool> DeleteRepositoryAsync(Guid repositoryId);
        Task<bool> AddNoteToRepositoryAsync(Guid repositoryId, Guid noteId);
    }
}