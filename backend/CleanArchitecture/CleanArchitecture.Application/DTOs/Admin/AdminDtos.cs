using System;
using System.Collections.Generic;

namespace CleanArchitecture.Core.DTOs.Admin
{
    public class AdminUserListDto
    {
        public Guid AppUserId { get; set; }
        public string IdentityId { get; set; } = null!;
        public string FullName { get; set; } = null!;
        public string Email { get; set; } = null!;
        public string UserName { get; set; } = null!;
        public string? University { get; set; }
        public string? Department { get; set; }
        public string? AvatarUrl { get; set; }
        public List<string> Roles { get; set; } = new();
        public bool IsActive { get; set; }
        public bool IsEmailConfirmed { get; set; }
        public bool IsLockedOut { get; set; }
        public DateTimeOffset? LockoutEnd { get; set; }
        public DateTime CreatedAt { get; set; }
        public int NotesCount { get; set; }
        public int PostsCount { get; set; }
        public int ReportsReceivedCount { get; set; }
    }

    public class AdminUserDetailDto
    {
        public Guid AppUserId { get; set; }
        public string IdentityId { get; set; } = null!;
        public string FullName { get; set; } = null!;
        public string Email { get; set; } = null!;
        public string UserName { get; set; } = null!;
        public string? Bio { get; set; }
        public string? University { get; set; }
        public string? Department { get; set; }
        public string? AvatarUrl { get; set; }
        public string? BannerUrl { get; set; }
        public List<string> Roles { get; set; } = new();
        public bool IsActive { get; set; }
        public bool IsEmailConfirmed { get; set; }
        public bool IsLockedOut { get; set; }
        public DateTimeOffset? LockoutEnd { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? LastModified { get; set; }
        public int NotesCount { get; set; }
        public int PostsCount { get; set; }
        public int CommentsCount { get; set; }
        public int CommunitiesJoinedCount { get; set; }
        public int CommunitiesOwnedCount { get; set; }
        public int ReportsReceivedCount { get; set; }
    }

    public class AdminUserFilterRequest
    {
        public string? SearchTerm { get; set; }
        public string? Role { get; set; }
        public string? Status { get; set; } // "active", "locked", "deleted", "unverified"
        public string? University { get; set; }
        public int PageNumber { get; set; } = 1;
        public int PageSize { get; set; } = 20;
        public string? SortBy { get; set; } // "created", "name", "email", "notes"
        public bool IsDescending { get; set; } = true;
    }

    public class UpdateUserRolesRequest
    {
        public List<string> Roles { get; set; } = new();
    }

    public class ToggleUserLockoutRequest
    {
        public bool Lockout { get; set; }
        public int? LockoutDays { get; set; } // null = permanent lockout (until 9999)
        public string? Reason { get; set; }
    }

    public class AdminDashboardStatsDto
    {
        public int TotalUsers { get; set; }
        public int ActiveUsersToday { get; set; }
        public int SuspendedUsers { get; set; }
        public int TotalNotes { get; set; }
        public int TotalCommunities { get; set; }
        public int TotalPosts { get; set; }
        public int PendingReportsCount { get; set; }
    }

    public class AdminReportListDto
    {
        public Guid ReportId { get; set; }
        public string ReportType { get; set; } = null!; // "Post" or "Comment"
        public Guid TargetId { get; set; }
        public string TargetContentPreview { get; set; } = null!;
        public Guid TargetAuthorId { get; set; }
        public string TargetAuthorName { get; set; } = null!;
        public Guid ReportedById { get; set; }
        public string ReportedByName { get; set; } = null!;
        public string Reason { get; set; } = null!;
        public DateTime CreatedAt { get; set; }
    }

    public class ResolveReportRequest
    {
        public bool DeleteContent { get; set; }
        public string? ActionNotes { get; set; }
    }
}
