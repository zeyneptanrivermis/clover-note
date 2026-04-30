using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.WebApi.Controllers.Notes
{
    [Authorize]
    [ApiController]
    [Route("api/[controller]")]
    public class NoteBookmarkController : ControllerBase
    {
        private readonly INoteBookmarkService _bookmarkService;
        private readonly IUserContext _userContext;

        public NoteBookmarkController(INoteBookmarkService bookmarkService, IUserContext userContext)
        {
            _bookmarkService = bookmarkService;
            _userContext = userContext;
        }

        private Guid GetUserId()
        {
            return _userContext.UserId;
        }

        /// <summary>
        /// Bookmark a note
        /// </summary>
        [HttpPost("{noteId}")]
        public async Task<IActionResult> BookmarkNote(Guid noteId)
        {
            var userId = GetUserId();
            var result = await _bookmarkService.BookmarkNoteAsync(userId, noteId);

            if (!result)
                return NotFound(new { message = "Note not found" });

            return Ok(new { message = "Note bookmarked successfully" });
        }

        /// <summary>
        /// Remove bookmark from a note
        /// </summary>
        [HttpDelete("{noteId}")]
        public async Task<IActionResult> RemoveBookmark(Guid noteId)
        {
            var userId = GetUserId();
            var result = await _bookmarkService.RemoveBookmarkAsync(userId, noteId);

            if (!result)
                return NotFound(new { message = "Bookmark not found" });

            return Ok(new { message = "Bookmark removed successfully" });
        }

        /// <summary>
        /// Check if a note is bookmarked by current user
        /// </summary>
        [HttpGet("{noteId}/status")]
        public async Task<IActionResult> IsBookmarked(Guid noteId)
        {
            var userId = GetUserId();
            var isBookmarked = await _bookmarkService.IsBookmarkedAsync(userId, noteId);

            return Ok(new { isBookmarked });
        }

        /// <summary>
        /// Get user's bookmarked notes
        /// </summary>
        [HttpGet("my-bookmarks")]
        public async Task<IActionResult> GetMyBookmarks([FromQuery] int page = 1, [FromQuery] int pageSize = 20)
        {
            var userId = GetUserId();
            var bookmarks = await _bookmarkService.GetUserBookmarksAsync(userId, page, pageSize);

            var result = bookmarks.Select(b => new
            {
                noteId = b.NoteId,
                savedAt = b.SavedAt,
                note = new
                {
                    id = b.Note.Id,
                    title = b.Note.Title,
                    description = b.Note.Description,
                    fileUrl = b.Note.FileUrl,
                    fileType = b.Note.FileType,
                    visibility = b.Note.Visibility.ToString(),
                    createdAt = b.Note.Created,  // AuditableEntity'den geliyor
                    creator = new
                    {
                        id = b.Note.Creator.Id,
                        name = b.Note.Creator.Name,
                        surname = b.Note.Creator.Surname,
                        // Profile varsa avatar'ı ekle
                        avatarUrl = b.Note.Creator.Profile?.AvatarUrl
                    }
                }
            });

            return Ok(result);
        }

        /// <summary>
        /// Get bookmark count for a note
        /// </summary>
        [HttpGet("{noteId}/count")]
        [AllowAnonymous]
        public async Task<IActionResult> GetBookmarkCount(Guid noteId)
        {
            var count = await _bookmarkService.GetBookmarkCountAsync(noteId);
            return Ok(new { count });
        }
    }
}