using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Core.DTOs.User; // DTO'yu buraya taşıyacağım

namespace CleanArchitecture.Core.Interfaces;

public interface IUserService
{
    Task<PagedResponse<UserSearchResultDto>> SearchUsersAsync(string query, int pageNumber, int pageSize);
}
