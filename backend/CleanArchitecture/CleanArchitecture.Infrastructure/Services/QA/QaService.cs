using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.QA;
using CleanArchitecture.Core.Entities.QA;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Core.Interfaces.QA;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.QA;

public class QaService : IQaService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IUserContext _userContext;

    public QaService(ApplicationDbContext dbContext, IUserContext userContext)
    {
        _dbContext = dbContext;
        _userContext = userContext;
    }

    public async Task<Response<QaAnswerDto>> AddAnswerAsync(CreateQaAnswerDto dto)
    {
        var userId = _userContext.UserId;

        var post = await _dbContext.Posts
            .FirstOrDefaultAsync(p => p.Id == dto.PostId);

        if (post == null)
        {
            throw new NotFoundException("Post", dto.PostId);
        }

        var answer = new QaAnswer
        {
            Id = Guid.NewGuid(),
            PostId = dto.PostId,
            UserId = userId,
            Content = dto.Content.Trim(),
            VoteCount = 0,
            IsAccepted = false
        };

        _dbContext.QaAnswers.Add(answer);

        post.CommentCount++;
        post.LastModified = DateTime.UtcNow;

        await _dbContext.SaveChangesAsync();

        var user = await _dbContext.AppUsers
            .Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.Id == userId);

        var answerDto = new QaAnswerDto
        {
            Id = answer.Id,
            PostId = answer.PostId,
            UserId = answer.UserId,
            UserName = user != null ? $"{user.Name} {user.Surname}".Trim() : null,
            UserAvatarUrl = user?.Profile?.AvatarUrl,
            Content = answer.Content,
            VoteCount = answer.VoteCount,
            IsAccepted = answer.IsAccepted,
            CurrentUserVote = null,
            Created = answer.Created,
            LastModified = answer.LastModified
        };

        return new Response<QaAnswerDto>(answerDto, "Answer posted successfully.");
    }

    public async Task<Response<QaAnswerDto>> UpdateAnswerAsync(Guid answerId, UpdateQaAnswerDto dto)
    {
        var userId = _userContext.UserId;

        var answer = await _dbContext.QaAnswers
            .Include(a => a.User)
                .ThenInclude(u => u.Profile)
            .FirstOrDefaultAsync(a => a.Id == answerId);

        if (answer == null)
        {
            throw new NotFoundException(nameof(QaAnswer), answerId);
        }

        if (answer.UserId != userId)
        {
            throw new ForbiddenException("You can only edit your own answers.");
        }

        answer.Content = dto.Content.Trim();
        answer.LastModified = DateTime.UtcNow;

        await _dbContext.SaveChangesAsync();

        var existingVote = await _dbContext.QaAnswerVotes
            .FirstOrDefaultAsync(v => v.AnswerId == answerId && v.UserId == userId);

        var answerDto = new QaAnswerDto
        {
            Id = answer.Id,
            PostId = answer.PostId,
            UserId = answer.UserId,
            UserName = answer.User != null ? $"{answer.User.Name} {answer.User.Surname}".Trim() : null,
            UserAvatarUrl = answer.User?.Profile?.AvatarUrl,
            Content = answer.Content,
            VoteCount = answer.VoteCount,
            IsAccepted = answer.IsAccepted,
            CurrentUserVote = existingVote?.VoteValue,
            Created = answer.Created,
            LastModified = answer.LastModified
        };

        return new Response<QaAnswerDto>(answerDto, "Answer updated successfully.");
    }

    public async Task<Response<bool>> DeleteAnswerAsync(Guid answerId)
    {
        var userId = _userContext.UserId;

        var answer = await _dbContext.QaAnswers
            .Include(a => a.Post)
            .FirstOrDefaultAsync(a => a.Id == answerId);

        if (answer == null)
        {
            throw new NotFoundException(nameof(QaAnswer), answerId);
        }

        if (answer.UserId != userId && answer.Post?.UserId != userId)
        {
            throw new ForbiddenException("You are not authorized to delete this answer.");
        }

        answer.DeletedAt = DateTime.UtcNow;
        answer.LastModified = DateTime.UtcNow;

        if (answer.Post != null && answer.Post.CommentCount > 0)
        {
            answer.Post.CommentCount--;
        }

        await _dbContext.SaveChangesAsync();
        return new Response<bool>(true, "Answer deleted successfully.");
    }

    public async Task<Response<List<QaAnswerDto>>> GetAnswersByPostIdAsync(Guid postId)
    {
        var userId = _userContext.UserId;

        var answers = await _dbContext.QaAnswers
            .Include(a => a.User)
                .ThenInclude(u => u.Profile)
            .Where(a => a.PostId == postId)
            .OrderByDescending(a => a.IsAccepted)
            .ThenByDescending(a => a.VoteCount)
            .ThenBy(a => a.Created)
            .ToListAsync();

        var answerIds = answers.Select(a => a.Id).ToList();

        var userVotes = await _dbContext.QaAnswerVotes
            .Where(v => answerIds.Contains(v.AnswerId) && v.UserId == userId)
            .ToDictionaryAsync(v => v.AnswerId, v => v.VoteValue);

        var dtos = answers.Select(a => new QaAnswerDto
        {
            Id = a.Id,
            PostId = a.PostId,
            UserId = a.UserId,
            UserName = a.User != null ? $"{a.User.Name} {a.User.Surname}".Trim() : null,
            UserAvatarUrl = a.User?.Profile?.AvatarUrl,
            Content = a.Content,
            VoteCount = a.VoteCount,
            IsAccepted = a.IsAccepted,
            CurrentUserVote = userVotes.TryGetValue(a.Id, out var vote) ? vote : null,
            Created = a.Created,
            LastModified = a.LastModified
        }).ToList();

        return new Response<List<QaAnswerDto>>(dtos);
    }

    public async Task<Response<int>> VoteAnswerAsync(Guid answerId, int voteValue)
    {
        if (voteValue != -1 && voteValue != 0 && voteValue != 1)
        {
            throw new BusinessRuleException("Invalid vote value. Allowed values are -1, 0, or 1.");
        }

        var userId = _userContext.UserId;

        var answer = await _dbContext.QaAnswers
            .FirstOrDefaultAsync(a => a.Id == answerId);

        if (answer == null)
        {
            throw new NotFoundException(nameof(QaAnswer), answerId);
        }

        var existingVote = await _dbContext.QaAnswerVotes
            .FirstOrDefaultAsync(v => v.AnswerId == answerId && v.UserId == userId);

        if (voteValue == 0)
        {
            if (existingVote != null)
            {
                answer.VoteCount -= existingVote.VoteValue;
                _dbContext.QaAnswerVotes.Remove(existingVote);
            }
        }
        else
        {
            if (existingVote == null)
            {
                var newVote = new QaAnswerVote
                {
                    AnswerId = answerId,
                    UserId = userId,
                    VoteValue = voteValue,
                    CreatedAt = DateTime.UtcNow
                };
                _dbContext.QaAnswerVotes.Add(newVote);
                answer.VoteCount += voteValue;
            }
            else if (existingVote.VoteValue != voteValue)
            {
                var diff = voteValue - existingVote.VoteValue;
                existingVote.VoteValue = voteValue;
                answer.VoteCount += diff;
            }
        }

        await _dbContext.SaveChangesAsync();
        return new Response<int>(answer.VoteCount, "Vote recorded successfully.");
    }

    public async Task<Response<bool>> AcceptAnswerAsync(Guid answerId)
    {
        var userId = _userContext.UserId;

        var answer = await _dbContext.QaAnswers
            .Include(a => a.Post)
            .FirstOrDefaultAsync(a => a.Id == answerId);

        if (answer == null)
        {
            throw new NotFoundException(nameof(QaAnswer), answerId);
        }

        if (answer.Post == null || answer.Post.UserId != userId)
        {
            throw new ForbiddenException("Only the author of the question can accept an answer.");
        }

        var otherAccepted = await _dbContext.QaAnswers
            .Where(a => a.PostId == answer.PostId && a.IsAccepted && a.Id != answerId)
            .ToListAsync();

        foreach (var previous in otherAccepted)
        {
            previous.IsAccepted = false;
        }

        answer.IsAccepted = !answer.IsAccepted;
        await _dbContext.SaveChangesAsync();

        return new Response<bool>(answer.IsAccepted, answer.IsAccepted ? "Answer accepted." : "Answer unaccepted.");
    }
}
