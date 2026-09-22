using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Comments;
using CleanArchitecture.Core.Entities.Comments;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Note;

public class InlineCommentService : IInlineCommentService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IUserContext _userContext;

    public InlineCommentService(ApplicationDbContext dbContext, IUserContext userContext)
    {
        _dbContext = dbContext;
        _userContext = userContext;
    }

    public async Task<Response<InlineCommentDto>> AddInlineCommentAsync(CreateInlineCommentDto dto)
    {
        var userId = _userContext.UserId;

        var note = await _dbContext.Notes
            .FirstOrDefaultAsync(n => n.Id == dto.NoteId);

        if (note == null)
        {
            throw new NotFoundException("Note", dto.NoteId);
        }

        if (dto.OffsetEnd < dto.OffsetStart)
        {
            throw new BusinessRuleException("OffsetEnd cannot be less than OffsetStart.");
        }

        var comment = new InlineComment
        {
            Id = Guid.NewGuid(),
            NoteId = dto.NoteId,
            UserId = userId,
            LineNumber = dto.LineNumber,
            OffsetStart = dto.OffsetStart,
            OffsetEnd = dto.OffsetEnd,
            Content = dto.Content.Trim(),
            IsResolved = false
        };

        _dbContext.InlineComments.Add(comment);
        await _dbContext.SaveChangesAsync();

        var user = await _dbContext.AppUsers
            .Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.Id == userId);

        var commentDto = new InlineCommentDto
        {
            Id = comment.Id,
            NoteId = comment.NoteId,
            UserId = comment.UserId,
            UserName = user != null ? $"{user.Name} {user.Surname}".Trim() : null,
            UserAvatarUrl = user?.Profile?.AvatarUrl,
            LineNumber = comment.LineNumber,
            OffsetStart = comment.OffsetStart,
            OffsetEnd = comment.OffsetEnd,
            Content = comment.Content,
            IsResolved = comment.IsResolved,
            Created = comment.Created,
            LastModified = comment.LastModified
        };

        return new Response<InlineCommentDto>(commentDto, "Inline comment added successfully.");
    }

    public async Task<Response<InlineCommentDto>> UpdateInlineCommentAsync(Guid commentId, UpdateInlineCommentDto dto)
    {
        var userId = _userContext.UserId;

        var comment = await _dbContext.InlineComments
            .Include(c => c.User)
                .ThenInclude(u => u.Profile)
            .FirstOrDefaultAsync(c => c.Id == commentId);

        if (comment == null)
        {
            throw new NotFoundException(nameof(InlineComment), commentId);
        }

        if (comment.UserId != userId)
        {
            throw new ForbiddenException("You can only edit your own comments.");
        }

        if (dto.Content != null)
            comment.Content = dto.Content.Trim();

        if (dto.IsResolved.HasValue)
            comment.IsResolved = dto.IsResolved.Value;

        comment.LastModified = DateTime.UtcNow;

        await _dbContext.SaveChangesAsync();

        var commentDto = new InlineCommentDto
        {
            Id = comment.Id,
            NoteId = comment.NoteId,
            UserId = comment.UserId,
            UserName = comment.User != null ? $"{comment.User.Name} {comment.User.Surname}".Trim() : null,
            UserAvatarUrl = comment.User?.Profile?.AvatarUrl,
            LineNumber = comment.LineNumber,
            OffsetStart = comment.OffsetStart,
            OffsetEnd = comment.OffsetEnd,
            Content = comment.Content,
            IsResolved = comment.IsResolved,
            Created = comment.Created,
            LastModified = comment.LastModified
        };

        return new Response<InlineCommentDto>(commentDto, "Inline comment updated successfully.");
    }

    public async Task<Response<bool>> DeleteInlineCommentAsync(Guid commentId)
    {
        var userId = _userContext.UserId;

        var comment = await _dbContext.InlineComments
            .Include(c => c.Note)
            .FirstOrDefaultAsync(c => c.Id == commentId);

        if (comment == null)
        {
            throw new NotFoundException(nameof(InlineComment), commentId);
        }

        // Allow comment creator or note creator to delete comment
        if (comment.UserId != userId && comment.Note?.CreatorId != userId)
        {
            throw new ForbiddenException("You are not authorized to delete this comment.");
        }

        _dbContext.InlineComments.Remove(comment);
        await _dbContext.SaveChangesAsync();

        return new Response<bool>(true, "Inline comment deleted successfully.");
    }

    public async Task<Response<bool>> ResolveInlineCommentAsync(Guid commentId)
    {
        var userId = _userContext.UserId;

        var comment = await _dbContext.InlineComments
            .Include(c => c.Note)
            .FirstOrDefaultAsync(c => c.Id == commentId);

        if (comment == null)
        {
            throw new NotFoundException(nameof(InlineComment), commentId);
        }

        // Allow comment creator or note creator to resolve
        if (comment.UserId != userId && comment.Note?.CreatorId != userId)
        {
            throw new ForbiddenException("You are not authorized to resolve this comment.");
        }

        comment.IsResolved = !comment.IsResolved;
        comment.LastModified = DateTime.UtcNow;

        await _dbContext.SaveChangesAsync();
        return new Response<bool>(comment.IsResolved, comment.IsResolved ? "Comment marked as resolved." : "Comment reopened.");
    }

    public async Task<Response<List<InlineCommentDto>>> GetInlineCommentsByNoteIdAsync(Guid noteId, int? lineNumber)
    {
        var query = _dbContext.InlineComments
            .Include(c => c.User)
                .ThenInclude(u => u.Profile)
            .Where(c => c.NoteId == noteId);

        if (lineNumber.HasValue)
        {
            query = query.Where(c => c.LineNumber == lineNumber.Value);
        }

        var comments = await query
            .OrderBy(c => c.LineNumber)
            .ThenBy(c => c.OffsetStart)
            .ThenBy(c => c.Created)
            .ToListAsync();

        var dtos = comments.Select(c => new InlineCommentDto
        {
            Id = c.Id,
            NoteId = c.NoteId,
            UserId = c.UserId,
            UserName = c.User != null ? $"{c.User.Name} {c.User.Surname}".Trim() : null,
            UserAvatarUrl = c.User?.Profile?.AvatarUrl,
            LineNumber = c.LineNumber,
            OffsetStart = c.OffsetStart,
            OffsetEnd = c.OffsetEnd,
            Content = c.Content,
            IsResolved = c.IsResolved,
            Created = c.Created,
            LastModified = c.LastModified
        }).ToList();

        return new Response<List<InlineCommentDto>>(dtos);
    }
}
