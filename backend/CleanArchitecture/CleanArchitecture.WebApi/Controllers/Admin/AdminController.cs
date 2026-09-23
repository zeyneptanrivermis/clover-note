using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Admin;
using CleanArchitecture.Core.Interfaces.Admin;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers.Admin
{
    [Authorize(Roles = "SuperAdmin,Admin,Moderator")]
    [Route("api/[controller]")]
    [ApiController]
    public class AdminController : ControllerBase
    {
        private readonly IAdminService _adminService;

        public AdminController(IAdminService adminService)
        {
            _adminService = adminService;
        }

        /// <summary>
        /// Retrieves high-level dashboard metrics (Total users, active daily users, notes, communities, posts, and pending reports).
        /// </summary>
        [HttpGet("stats")]
        public async Task<IActionResult> GetDashboardStats()
        {
            return Ok(await _adminService.GetDashboardStatsAsync());
        }

        /// <summary>
        /// Retrieves a paginated list of users with search and filtering capabilities.
        /// </summary>
        [HttpGet("users")]
        [Authorize(Roles = "SuperAdmin,Admin")]
        public async Task<IActionResult> GetUsers([FromQuery] AdminUserFilterRequest filter)
        {
            return Ok(await _adminService.GetUsersAsync(filter));
        }

        /// <summary>
        /// Retrieves comprehensive details and activity statistics for a specific user.
        /// </summary>
        [HttpGet("users/{id}")]
        [Authorize(Roles = "SuperAdmin,Admin")]
        public async Task<IActionResult> GetUserDetail(Guid id)
        {
            return Ok(await _adminService.GetUserDetailAsync(id));
        }

        /// <summary>
        /// Updates system roles (Basic, Moderator, Admin) for a specified user.
        /// </summary>
        [HttpPut("users/{id}/roles")]
        [Authorize(Roles = "SuperAdmin,Admin")]
        public async Task<IActionResult> UpdateUserRoles(Guid id, [FromBody] UpdateUserRolesRequest request)
        {
            return Ok(await _adminService.UpdateUserRolesAsync(id, request));
        }

        /// <summary>
        /// Suspends (bans) or unlocks a specified user account.
        /// </summary>
        [HttpPost("users/{id}/toggle-lockout")]
        [Authorize(Roles = "SuperAdmin,Admin")]
        public async Task<IActionResult> ToggleUserLockout(Guid id, [FromBody] ToggleUserLockoutRequest request)
        {
            return Ok(await _adminService.ToggleUserLockoutAsync(id, request));
        }

        /// <summary>
        /// Retrieves pending content reports for posts and comments.
        /// </summary>
        [HttpGet("reports")]
        public async Task<IActionResult> GetPendingReports([FromQuery] int pageNumber = 1, [FromQuery] int pageSize = 20)
        {
            return Ok(await _adminService.GetPendingReportsAsync(pageNumber, pageSize));
        }

        /// <summary>
        /// Resolves a content report by either deleting the offending content or dismissing the report.
        /// </summary>
        [HttpPost("reports/{id}/resolve")]
        public async Task<IActionResult> ResolveReport(Guid id, [FromBody] ResolveReportRequest request)
        {
            return Ok(await _adminService.ResolveReportAsync(id, request));
        }

        /// <summary>
        /// Administratively soft-deletes a post that violates community guidelines.
        /// </summary>
        [HttpDelete("posts/{id}")]
        public async Task<IActionResult> DeletePost(Guid id, [FromQuery] string? reason = null)
        {
            return Ok(await _adminService.DeletePostAsync(id, reason));
        }

        /// <summary>
        /// Administratively soft-deletes/closes a community.
        /// </summary>
        [HttpDelete("communities/{id}")]
        [Authorize(Roles = "SuperAdmin,Admin")]
        public async Task<IActionResult> DeleteCommunity(Guid id, [FromQuery] string? reason = null)
        {
            return Ok(await _adminService.DeleteCommunityAsync(id, reason));
        }

        /// <summary>
        /// Administratively soft-deletes a note due to copyright or guidelines violations.
        /// </summary>
        [HttpDelete("notes/{id}")]
        public async Task<IActionResult> DeleteNote(Guid id, [FromQuery] string? reason = null)
        {
            return Ok(await _adminService.DeleteNoteAsync(id, reason));
        }
    }
}
