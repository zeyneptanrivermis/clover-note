using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Comments;
using CleanArchitecture.Core.Entities.Comments;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.WebApi.Controllers.Notes
{
    [ApiController]
    [Route("api/notes/{noteId:guid}/comments")]
    [Authorize]
    public class NoteCommentController : ControllerBase
    {
        private readonly ApplicationDbContext _dbContext;
        private readonly IUserContext _userContext;

        public NoteCommentController(ApplicationDbContext dbContext, IUserContext userContext)
        {
            _dbContext = dbContext;
            _userContext = userContext;
        }

        [HttpGet]
        public async Task<IActionResult> GetComments(Guid noteId)
        {
            var comments = await _dbContext.Comments
                .Where(c => c.NoteId == noteId && c.DeletedAt == null)
                .OrderBy(c => c.Created)
                .Select(c => new CommentDto
                {
                    Id = c.Id,
                    NoteId = c.NoteId,
                    UserId = c.UserId,
                    UserName = c.User.Name + " " + c.User.Surname,
                    UserAvatarUrl = c.User.Profile.AvatarUrl,
                    Content = c.Content,
                    Created = c.Created,
                    ParentCommentId = c.ParentCommentId
                })
                .ToListAsync();

            return Ok(comments);
        }

        [HttpPost]
        public async Task<IActionResult> AddComment(Guid noteId, [FromBody] CreateCommentDto dto)
        {
            if (string.IsNullOrWhiteSpace(dto.Content))
                return BadRequest("Yorum içeriği boş olamaz.");

            var userId = _userContext.UserId;

            var comment = new Comment
            {
                Id = Guid.NewGuid(),
                NoteId = noteId,
                UserId = userId,
                Content = dto.Content,
                ParentCommentId = dto.ParentCommentId,
                Created = DateTime.UtcNow,
                CreatedBy = userId.ToString()
            };

            _dbContext.Comments.Add(comment);
            await _dbContext.SaveChangesAsync();

            // Fetch with user info to return complete object
            var result = await _dbContext.Comments
                .Where(c => c.Id == comment.Id)
                .Select(c => new CommentDto
                {
                    Id = c.Id,
                    NoteId = c.NoteId,
                    UserId = c.UserId,
                    UserName = c.User.Name + " " + c.User.Surname,
                    UserAvatarUrl = c.User.Profile.AvatarUrl,
                    Content = c.Content,
                    Created = c.Created,
                    ParentCommentId = c.ParentCommentId
                })
                .FirstOrDefaultAsync();

            return Ok(result);
        }

        [HttpDelete("{commentId:guid}")]
        public async Task<IActionResult> DeleteComment(Guid noteId, Guid commentId)
        {
            var userId = _userContext.UserId;

            var comment = await _dbContext.Comments
                .FirstOrDefaultAsync(c => c.Id == commentId && c.NoteId == noteId);

            if (comment == null)
                return NotFound();

            if (comment.UserId != userId)
                return Forbid();

            comment.DeletedAt = DateTime.UtcNow;
            _dbContext.Comments.Update(comment);
            await _dbContext.SaveChangesAsync();

            return Ok(new { message = "Yorum silindi." });
        }
    }
}
