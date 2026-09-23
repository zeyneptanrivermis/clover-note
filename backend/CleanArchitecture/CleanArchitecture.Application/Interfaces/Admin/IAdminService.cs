using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Admin;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Admin
{
    public interface IAdminService
    {
        Task<PagedResponse<AdminUserListDto>> GetUsersAsync(AdminUserFilterRequest filter);
        Task<Response<AdminUserDetailDto>> GetUserDetailAsync(Guid appUserId);
        Task<Response<bool>> UpdateUserRolesAsync(Guid appUserId, UpdateUserRolesRequest request);
        Task<Response<bool>> ToggleUserLockoutAsync(Guid appUserId, ToggleUserLockoutRequest request);
        Task<Response<AdminDashboardStatsDto>> GetDashboardStatsAsync();
        Task<PagedResponse<AdminReportListDto>> GetPendingReportsAsync(int pageNumber, int pageSize);
        Task<Response<bool>> ResolveReportAsync(Guid reportId, ResolveReportRequest request);
        Task<Response<bool>> DeletePostAsync(Guid postId, string? reason);
        Task<Response<bool>> DeleteCommunityAsync(Guid communityId, string? reason);
        Task<Response<bool>> DeleteNoteAsync(Guid noteId, string? reason);
    }
}
