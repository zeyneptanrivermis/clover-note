using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Admin;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Comments;
using CleanArchitecture.Core.Entities.Posts;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Core.Interfaces.Admin;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Infrastructure.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace CleanArchitecture.Infrastructure.Services.Admin
{
    public class AdminService : IAdminService
    {
        private readonly UserManager<ApplicationUser> _userManager;
        private readonly RoleManager<IdentityRole> _roleManager;
        private readonly ApplicationDbContext _dbContext;
        private readonly IUserContext _userContext;
        private readonly ILogger<AdminService> _logger;

        public AdminService(
            UserManager<ApplicationUser> userManager,
            RoleManager<IdentityRole> roleManager,
            ApplicationDbContext dbContext,
            IUserContext userContext,
            ILogger<AdminService> logger)
        {
            _userManager = userManager;
            _roleManager = roleManager;
            _dbContext = dbContext;
            _userContext = userContext;
            _logger = logger;
        }

        public async Task<Response<AdminDashboardStatsDto>> GetDashboardStatsAsync()
        {
            var now = DateTime.UtcNow;
            var today = now.Date;

            var totalUsers = await _dbContext.AppUsers.CountAsync(u => u.DeletedAt == null);
            
            // Son 24 saat içinde giriş yapan / refresh token oluşturan tekil kullanıcı sayısı
            var activeUsersToday = await _dbContext.RefreshTokens
                .Where(rt => rt.Created >= today)
                .Select(rt => rt.UserId)
                .Distinct()
                .CountAsync();

            var totalNotes = await _dbContext.Notes.CountAsync(n => n.DeletedAt == null);
            var totalCommunities = await _dbContext.Communities.CountAsync(c => c.DeletedAt == null);
            var totalPosts = await _dbContext.Posts.CountAsync(p => p.DeletedAt == null);

            var pendingPostReports = await _dbContext.PostReports.CountAsync(pr => pr.Status == ReportStatus.Pending);
            var pendingCommentReports = await _dbContext.CommentReports.CountAsync(cr => cr.Status == ReportStatus.Pending);

            // Kilitli / askıya alınmış kullanıcılar
            var suspendedUsers = await _userManager.Users
                .CountAsync(u => u.LockoutEnd != null && u.LockoutEnd > DateTimeOffset.UtcNow);

            var stats = new AdminDashboardStatsDto
            {
                TotalUsers = totalUsers,
                ActiveUsersToday = activeUsersToday,
                SuspendedUsers = suspendedUsers,
                TotalNotes = totalNotes,
                TotalCommunities = totalCommunities,
                TotalPosts = totalPosts,
                PendingReportsCount = pendingPostReports + pendingCommentReports
            };

            return new Response<AdminDashboardStatsDto>(stats);
        }

        public async Task<PagedResponse<AdminUserListDto>> GetUsersAsync(AdminUserFilterRequest filter)
        {
            var query = _dbContext.AppUsers
                .Include(u => u.Profile)
                .AsQueryable();

            if (!string.IsNullOrWhiteSpace(filter.Status))
            {
                var status = filter.Status.Trim().ToLower();
                if (status == "deleted")
                {
                    query = query.IgnoreQueryFilters().Where(u => u.DeletedAt != null);
                }
                else if (status == "active")
                {
                    query = query.Where(u => u.IsActive && u.DeletedAt == null);
                }
            }

            if (!string.IsNullOrWhiteSpace(filter.Role))
            {
                var roleName = filter.Role.Trim();
                var role = await _roleManager.FindByNameAsync(roleName);
                if (role != null)
                {
                    var userIdsInRole = await _dbContext.UserRoles
                        .Where(ur => ur.RoleId == role.Id)
                        .Select(ur => ur.UserId)
                        .ToListAsync();

                    query = query.Where(u => userIdsInRole.Contains(u.IdentityId));
                }
                else
                {
                    query = query.Where(u => false);
                }
            }

            if (!string.IsNullOrWhiteSpace(filter.University))
            {
                if (Enum.TryParse<Universite>(filter.University, true, out var uniEnum))
                {
                    query = query.Where(u => u.Profile != null && u.Profile.University == uniEnum);
                }
            }

            if (!string.IsNullOrWhiteSpace(filter.SearchTerm))
            {
                var term = filter.SearchTerm.Trim().ToLower();
                query = query.Where(u => 
                    u.Name.ToLower().Contains(term) || 
                    u.Surname.ToLower().Contains(term));
            }

            var totalRecords = await query.CountAsync();

            query = (filter.SortBy?.ToLower()) switch
            {
                "name" => filter.IsDescending 
                    ? query.OrderByDescending(u => u.Name).ThenByDescending(u => u.Surname)
                    : query.OrderBy(u => u.Name).ThenBy(u => u.Surname),
                "created" => filter.IsDescending 
                    ? query.OrderByDescending(u => u.Created)
                    : query.OrderBy(u => u.Created),
                _ => filter.IsDescending 
                    ? query.OrderByDescending(u => u.Created)
                    : query.OrderBy(u => u.Created)
            };

            var pagedAppUsers = await query
                .Skip((filter.PageNumber - 1) * filter.PageSize)
                .Take(filter.PageSize)
                .ToListAsync();

            var validIdentityIds = pagedAppUsers
                .Select(u => u.IdentityId)
                .Where(id => !string.IsNullOrWhiteSpace(id))
                .Distinct()
                .ToList();

            var identityUsersList = await _userManager.Users
                .Where(u => validIdentityIds.Contains(u.Id))
                .ToListAsync();

            var identityUsers = identityUsersList
                .GroupBy(u => u.Id)
                .ToDictionary(g => g.Key, g => g.First());

            var rolesByUserId = new Dictionary<string, List<string>>();
            foreach (var idUser in identityUsersList)
            {
                var userRoles = await _userManager.GetRolesAsync(idUser);
                rolesByUserId[idUser.Id] = userRoles.ToList();
            }

            var userIds = pagedAppUsers.Select(u => u.Id).ToList();
            
            var noteCountsList = await _dbContext.Notes
                .Where(n => userIds.Contains(n.CreatorId) && n.DeletedAt == null)
                .GroupBy(n => n.CreatorId)
                .Select(g => new { UserId = g.Key, Count = g.Count() })
                .ToListAsync();
            var noteCounts = noteCountsList.ToDictionary(g => g.UserId, g => g.Count);

            var postCountsList = await _dbContext.Posts
                .Where(p => userIds.Contains(p.UserId) && p.DeletedAt == null)
                .GroupBy(p => p.UserId)
                .Select(g => new { UserId = g.Key, Count = g.Count() })
                .ToListAsync();
            var postCounts = postCountsList.ToDictionary(g => g.UserId, g => g.Count);

            var postReportsCountList = await _dbContext.PostReports
                .Where(pr => _dbContext.Posts.Any(p => p.Id == pr.PostId && userIds.Contains(p.UserId)))
                .GroupBy(pr => _dbContext.Posts.Where(p => p.Id == pr.PostId).Select(p => p.UserId).FirstOrDefault())
                .Select(g => new { UserId = g.Key, Count = g.Count() })
                .ToListAsync();
            var reportCounts = postReportsCountList.ToDictionary(g => g.UserId, g => g.Count);

            var resultList = new List<AdminUserListDto>();

            foreach (var appUser in pagedAppUsers)
            {
                ApplicationUser? idUser = null;
                if (!string.IsNullOrEmpty(appUser.IdentityId))
                {
                    identityUsers.TryGetValue(appUser.IdentityId, out idUser);
                }

                var roles = (idUser != null && rolesByUserId.TryGetValue(idUser.Id, out var rList))
                    ? rList
                    : new List<string>();

                bool isLockedOut = idUser?.LockoutEnd != null && idUser.LockoutEnd > DateTimeOffset.UtcNow;

                resultList.Add(new AdminUserListDto
                {
                    AppUserId = appUser.Id,
                    IdentityId = appUser.IdentityId ?? string.Empty,
                    FullName = $"{appUser.Name} {appUser.Surname}".Trim(),
                    Email = idUser?.Email ?? string.Empty,
                    UserName = idUser?.UserName ?? string.Empty,
                    University = appUser.Profile?.University?.ToString(),
                    Department = appUser.Profile?.Department?.ToString(),
                    AvatarUrl = appUser.Profile?.AvatarUrl,
                    Roles = roles,
                    IsActive = appUser.IsActive,
                    IsEmailConfirmed = idUser?.EmailConfirmed ?? false,
                    IsLockedOut = isLockedOut,
                    LockoutEnd = idUser?.LockoutEnd,
                    CreatedAt = appUser.Created,
                    NotesCount = noteCounts.TryGetValue(appUser.Id, out var nc) ? nc : 0,
                    PostsCount = postCounts.TryGetValue(appUser.Id, out var pc) ? pc : 0,
                    ReportsReceivedCount = reportCounts.TryGetValue(appUser.Id, out var rc) ? rc : 0
                });
            }

            return new PagedResponse<AdminUserListDto>(resultList, filter.PageNumber, filter.PageSize, totalRecords);
        }

        public async Task<Response<AdminUserDetailDto>> GetUserDetailAsync(Guid appUserId)
        {
            var appUser = await _dbContext.AppUsers
                .Include(u => u.Profile)
                .FirstOrDefaultAsync(u => u.Id == appUserId);

            if (appUser == null)
                throw new NotFoundException($"User with ID '{appUserId}' was not found.");

            var idUser = await _userManager.FindByIdAsync(appUser.IdentityId);
            var roles = idUser != null ? (await _userManager.GetRolesAsync(idUser)).ToList() : new List<string>();

            var notesCount = await _dbContext.Notes.CountAsync(n => n.CreatorId == appUserId && n.DeletedAt == null);
            var postsCount = await _dbContext.Posts.CountAsync(p => p.UserId == appUserId && p.DeletedAt == null);
            var commentsCount = await _dbContext.Comments.CountAsync(c => c.UserId == appUserId && c.DeletedAt == null);
            var communitiesJoined = await _dbContext.CommunityMembers.CountAsync(cm => cm.UserId == appUserId);
            var communitiesOwned = await _dbContext.Communities.CountAsync(c => c.OwnerId == appUserId && c.DeletedAt == null);

            var postReports = await _dbContext.PostReports
                .CountAsync(pr => _dbContext.Posts.Any(p => p.Id == pr.PostId && p.UserId == appUserId));
            var commentReports = await _dbContext.CommentReports
                .CountAsync(cr => _dbContext.Comments.Any(c => c.Id == cr.CommentId && c.UserId == appUserId));

            bool isLockedOut = idUser?.LockoutEnd != null && idUser.LockoutEnd > DateTimeOffset.UtcNow;

            var detail = new AdminUserDetailDto
            {
                AppUserId = appUser.Id,
                IdentityId = appUser.IdentityId,
                FullName = $"{appUser.Name} {appUser.Surname}".Trim(),
                Email = idUser?.Email ?? string.Empty,
                UserName = idUser?.UserName ?? string.Empty,
                Bio = appUser.Profile?.Bio,
                University = appUser.Profile?.University?.ToString(),
                Department = appUser.Profile?.Department?.ToString(),
                AvatarUrl = appUser.Profile?.AvatarUrl,
                BannerUrl = appUser.Profile?.BannerUrl,
                Roles = roles,
                IsActive = appUser.IsActive,
                IsEmailConfirmed = idUser?.EmailConfirmed ?? false,
                IsLockedOut = isLockedOut,
                LockoutEnd = idUser?.LockoutEnd,
                CreatedAt = appUser.Created,
                LastModified = appUser.LastModified,
                NotesCount = notesCount,
                PostsCount = postsCount,
                CommentsCount = commentsCount,
                CommunitiesJoinedCount = communitiesJoined,
                CommunitiesOwnedCount = communitiesOwned,
                ReportsReceivedCount = postReports + commentReports
            };

            return new Response<AdminUserDetailDto>(detail);
        }

        public async Task<Response<bool>> UpdateUserRolesAsync(Guid appUserId, UpdateUserRolesRequest request)
        {
            var callerAppUserId = _userContext.UserId;
            var callerAppUser = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.Id == callerAppUserId);
            if (callerAppUser == null)
                throw new UnauthorizedAccessException("Current user context could not be verified.");

            var callerIdentity = await _userManager.FindByIdAsync(callerAppUser.IdentityId);
            var callerRoles = callerIdentity != null ? await _userManager.GetRolesAsync(callerIdentity) : new List<string>();
            bool isCallerSuperAdmin = callerRoles.Contains(Roles.SuperAdmin.ToString());

            var targetAppUser = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.Id == appUserId);
            if (targetAppUser == null)
                throw new NotFoundException($"User with ID '{appUserId}' was not found.");

            var targetIdentity = await _userManager.FindByIdAsync(targetAppUser.IdentityId);
            if (targetIdentity == null)
                throw new NotFoundException("Identity record for user was not found.");

            var currentTargetRoles = await _userManager.GetRolesAsync(targetIdentity);

            // Self-demotion guard
            if (callerAppUserId == appUserId && currentTargetRoles.Contains(Roles.SuperAdmin.ToString()) && !request.Roles.Contains(Roles.SuperAdmin.ToString()))
            {
                throw new BusinessRuleException("A SuperAdmin cannot remove their own SuperAdmin role.");
            }

            // Normal Admin can only manage Basic and Moderator roles
            if (!isCallerSuperAdmin)
            {
                if (currentTargetRoles.Contains(Roles.SuperAdmin.ToString()) || currentTargetRoles.Contains(Roles.Admin.ToString()))
                {
                    throw new ForbiddenException("Only a SuperAdmin can modify Admin or SuperAdmin accounts.");
                }

                if (request.Roles.Contains(Roles.SuperAdmin.ToString()) || request.Roles.Contains(Roles.Admin.ToString()))
                {
                    throw new ForbiddenException("Only a SuperAdmin can grant Admin or SuperAdmin privileges.");
                }
            }

            // Validating valid roles
            var validRoleNames = Enum.GetNames(typeof(Roles));
            foreach (var role in request.Roles)
            {
                if (!validRoleNames.Contains(role, StringComparer.OrdinalIgnoreCase))
                    throw new BusinessRuleException($"Role '{role}' is not a valid platform role.");
            }

            var rolesToRemove = currentTargetRoles.Except(request.Roles, StringComparer.OrdinalIgnoreCase).ToList();
            var rolesToAdd = request.Roles.Except(currentTargetRoles, StringComparer.OrdinalIgnoreCase).ToList();

            if (rolesToRemove.Any())
                await _userManager.RemoveFromRolesAsync(targetIdentity, rolesToRemove);

            if (rolesToAdd.Any())
                await _userManager.AddToRolesAsync(targetIdentity, rolesToAdd);

            _logger.LogInformation("Admin '{Admin}' updated roles for user '{TargetUser}' to [{NewRoles}].",
                callerIdentity?.UserName, targetIdentity.UserName, string.Join(", ", request.Roles));

            return new Response<bool>(true, "User roles updated successfully.");
        }

        public async Task<Response<bool>> ToggleUserLockoutAsync(Guid appUserId, ToggleUserLockoutRequest request)
        {
            var callerAppUserId = _userContext.UserId;
            if (callerAppUserId == appUserId)
                throw new BusinessRuleException("You cannot suspend or ban your own account.");

            var targetAppUser = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.Id == appUserId);
            if (targetAppUser == null)
                throw new NotFoundException($"User with ID '{appUserId}' was not found.");

            var targetIdentity = await _userManager.FindByIdAsync(targetAppUser.IdentityId);
            if (targetIdentity == null)
                throw new NotFoundException("Identity record for user was not found.");

            var callerAppUser = await _dbContext.AppUsers.FirstOrDefaultAsync(u => u.Id == callerAppUserId);
            var callerIdentity = callerAppUser != null ? await _userManager.FindByIdAsync(callerAppUser.IdentityId) : null;
            var callerRoles = callerIdentity != null ? await _userManager.GetRolesAsync(callerIdentity) : new List<string>();
            bool isCallerSuperAdmin = callerRoles.Contains(Roles.SuperAdmin.ToString());

            var targetRoles = await _userManager.GetRolesAsync(targetIdentity);
            if (!isCallerSuperAdmin && (targetRoles.Contains(Roles.SuperAdmin.ToString()) || targetRoles.Contains(Roles.Admin.ToString())))
            {
                throw new ForbiddenException("Only a SuperAdmin can suspend another Administrator or SuperAdmin.");
            }

            if (request.Lockout)
            {
                DateTimeOffset lockoutEnd = request.LockoutDays.HasValue
                    ? DateTimeOffset.UtcNow.AddDays(request.LockoutDays.Value)
                    : DateTimeOffset.UtcNow.AddYears(100);

                await _userManager.SetLockoutEndDateAsync(targetIdentity, lockoutEnd);
                targetAppUser.IsActive = false;

                _logger.LogWarning("Admin '{Admin}' suspended user '{TargetUser}' until {LockoutEnd}. Reason: {Reason}",
                    callerIdentity?.UserName, targetIdentity.UserName, lockoutEnd, request.Reason ?? "Not specified");
            }
            else
            {
                await _userManager.SetLockoutEndDateAsync(targetIdentity, null);
                await _userManager.ResetAccessFailedCountAsync(targetIdentity);
                targetAppUser.IsActive = true;

                _logger.LogInformation("Admin '{Admin}' lifted suspension for user '{TargetUser}'.",
                    callerIdentity?.UserName, targetIdentity.UserName);
            }

            await _dbContext.SaveChangesAsync();
            return new Response<bool>(true, request.Lockout ? "User has been suspended." : "User suspension has been removed.");
        }

        public async Task<PagedResponse<AdminReportListDto>> GetPendingReportsAsync(int pageNumber, int pageSize)
        {
            var postReports = await _dbContext.PostReports
                .Where(pr => pr.Status == ReportStatus.Pending)
                .OrderByDescending(pr => pr.Created)
                .ToListAsync();

            var commentReports = await _dbContext.CommentReports
                .Where(cr => cr.Status == ReportStatus.Pending)
                .OrderByDescending(cr => cr.Created)
                .ToListAsync();

            var postIds = postReports.Select(pr => pr.PostId).Distinct().ToList();
            var posts = await _dbContext.Posts
                .Include(p => p.User)
                .Where(p => postIds.Contains(p.Id))
                .ToDictionaryAsync(p => p.Id, p => p);

            var commentIds = commentReports.Select(cr => cr.CommentId).Distinct().ToList();
            var postComments = await _dbContext.PostComments
                .Include(c => c.User)
                .Where(c => commentIds.Contains(c.Id))
                .ToDictionaryAsync(c => c.Id, c => c);
            var noteComments = await _dbContext.Comments
                .Include(c => c.User)
                .Where(c => commentIds.Contains(c.Id))
                .ToDictionaryAsync(c => c.Id, c => c);

            var reporterIds = postReports.Select(pr => pr.ReportedBy)
                .Concat(commentReports.Select(cr => cr.ReportedBy))
                .Distinct()
                .ToList();
            var reporters = await _dbContext.AppUsers
                .Where(u => reporterIds.Contains(u.Id))
                .ToDictionaryAsync(u => u.Id, u => u);

            var combinedList = new List<AdminReportListDto>();

            foreach (var pr in postReports)
            {
                posts.TryGetValue(pr.PostId, out var post);
                reporters.TryGetValue(pr.ReportedBy, out var reporter);

                combinedList.Add(new AdminReportListDto
                {
                    ReportId = pr.Id,
                    ReportType = "Post",
                    TargetId = pr.PostId,
                    TargetContentPreview = post?.Title ?? "[Post Not Found / Deleted]",
                    TargetAuthorId = post?.UserId ?? Guid.Empty,
                    TargetAuthorName = post?.User != null ? $"{post.User.Name} {post.User.Surname}".Trim() : "Unknown",
                    ReportedById = pr.ReportedBy,
                    ReportedByName = reporter != null ? $"{reporter.Name} {reporter.Surname}".Trim() : "Anonymous",
                    Reason = pr.Reason,
                    CreatedAt = pr.Created
                });
            }

            foreach (var cr in commentReports)
            {
                postComments.TryGetValue(cr.CommentId, out var postComment);
                noteComments.TryGetValue(cr.CommentId, out var noteComment);
                reporters.TryGetValue(cr.ReportedBy, out var reporter);

                var commentText = postComment?.Content ?? noteComment?.Content;
                var author = postComment?.User ?? noteComment?.User;
                var authorId = postComment?.UserId ?? noteComment?.UserId ?? Guid.Empty;

                combinedList.Add(new AdminReportListDto
                {
                    ReportId = cr.Id,
                    ReportType = "Comment",
                    TargetId = cr.CommentId,
                    TargetContentPreview = commentText != null && commentText.Length > 80 
                        ? commentText.Substring(0, 80) + "..." 
                        : commentText ?? "[Comment Deleted]",
                    TargetAuthorId = authorId,
                    TargetAuthorName = author != null ? $"{author.Name} {author.Surname}".Trim() : "Unknown",
                    ReportedById = cr.ReportedBy,
                    ReportedByName = reporter != null ? $"{reporter.Name} {reporter.Surname}".Trim() : "Anonymous",
                    Reason = cr.Reason,
                    CreatedAt = cr.Created
                });
            }

            var total = combinedList.Count;
            var paged = combinedList
                .OrderByDescending(r => r.CreatedAt)
                .Skip((pageNumber - 1) * pageSize)
                .Take(pageSize)
                .ToList();

            return new PagedResponse<AdminReportListDto>(paged, pageNumber, pageSize, total);
        }

        public async Task<Response<bool>> ResolveReportAsync(Guid reportId, ResolveReportRequest request)
        {
            var callerAppUserId = _userContext.UserId;

            var postReport = await _dbContext.PostReports.FirstOrDefaultAsync(pr => pr.Id == reportId);
            if (postReport != null)
            {
                if (request.DeleteContent)
                {
                    var post = await _dbContext.Posts.FirstOrDefaultAsync(p => p.Id == postReport.PostId);
                    if (post != null)
                    {
                        post.DeletedAt = DateTime.UtcNow;
                    }
                }
                postReport.Status = request.DeleteContent ? ReportStatus.Resolved : ReportStatus.Dismissed;
                postReport.ResolvedBy = callerAppUserId;
                postReport.ResolvedAt = DateTime.UtcNow;
                postReport.ActionNotes = request.ActionNotes;

                await _dbContext.SaveChangesAsync();
                return new Response<bool>(true, "Post report resolved successfully.");
            }

            var commentReport = await _dbContext.CommentReports.FirstOrDefaultAsync(cr => cr.Id == reportId);
            if (commentReport != null)
            {
                if (request.DeleteContent)
                {
                    var noteComment = await _dbContext.Comments.FirstOrDefaultAsync(c => c.Id == commentReport.CommentId);
                    if (noteComment != null)
                    {
                        noteComment.DeletedAt = DateTime.UtcNow;
                    }

                    var postComment = await _dbContext.PostComments.FirstOrDefaultAsync(c => c.Id == commentReport.CommentId);
                    if (postComment != null)
                    {
                        postComment.DeletedAt = DateTime.UtcNow;
                    }
                }
                commentReport.Status = request.DeleteContent ? ReportStatus.Resolved : ReportStatus.Dismissed;
                commentReport.ResolvedBy = callerAppUserId;
                commentReport.ResolvedAt = DateTime.UtcNow;
                commentReport.ActionNotes = request.ActionNotes;

                await _dbContext.SaveChangesAsync();
                return new Response<bool>(true, "Comment report resolved successfully.");
            }

            throw new NotFoundException($"Report with ID '{reportId}' was not found.");
        }

        public async Task<Response<bool>> DeletePostAsync(Guid postId, string? reason)
        {
            var post = await _dbContext.Posts.FirstOrDefaultAsync(p => p.Id == postId && p.DeletedAt == null);
            if (post == null)
                throw new NotFoundException($"Post with ID '{postId}' was not found or already deleted.");

            post.DeletedAt = DateTime.UtcNow;
            await _dbContext.SaveChangesAsync();

            _logger.LogWarning("Post '{PostId}' was administratively removed. Reason: {Reason}", postId, reason ?? "Violation of guidelines");
            return new Response<bool>(true, "Post was successfully removed.");
        }

        public async Task<Response<bool>> DeleteCommunityAsync(Guid communityId, string? reason)
        {
            var community = await _dbContext.Communities.FirstOrDefaultAsync(c => c.Id == communityId && c.DeletedAt == null);
            if (community == null)
                throw new NotFoundException($"Community with ID '{communityId}' was not found or already deleted.");

            community.DeletedAt = DateTime.UtcNow;
            await _dbContext.SaveChangesAsync();

            _logger.LogWarning("Community '{CommunityId}' was administratively closed. Reason: {Reason}", communityId, reason ?? "Violation of guidelines");
            return new Response<bool>(true, "Community was successfully removed.");
        }

        public async Task<Response<bool>> DeleteNoteAsync(Guid noteId, string? reason)
        {
            var note = await _dbContext.Notes.FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);
            if (note == null)
                throw new NotFoundException($"Note with ID '{noteId}' was not found or already deleted.");

            note.DeletedAt = DateTime.UtcNow;
            await _dbContext.SaveChangesAsync();

            _logger.LogWarning("Note '{NoteId}' was administratively removed. Reason: {Reason}", noteId, reason ?? "Violation of guidelines / copyright");
            return new Response<bool>(true, "Note was successfully removed.");
        }
    }
}
