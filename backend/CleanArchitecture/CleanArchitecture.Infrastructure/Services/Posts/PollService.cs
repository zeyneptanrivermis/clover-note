#nullable enable
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Posts;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Entities.Polls;
using CleanArchitecture.Core.Entities.Posts;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Posts;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Posts;

public class PollService : IPollService
{
    private readonly ApplicationDbContext _db;
    private readonly IUserContext _userContext;
    private readonly IPostService _postService;

    public PollService(ApplicationDbContext db, IUserContext userContext, IPostService postService)
    {
        _db          = db;
        _userContext = userContext;
        _postService = postService;
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  CREATE
    // ─────────────────────────────────────────────────────────────────────────

    public Task<Response<PostDto>> CreatePollAsync(CreatePollStandaloneDto dto)
    {
        if (dto.Options.Count < 2)
            return Task.FromResult(new Response<PostDto>("Anket için en az 2 seçenek gereklidir."));

        // PollService, PostService'in CreatePostAsync metodunu kullanır
        var createDto = new CreatePostDto
        {
            Title       = dto.Title,
            Content     = dto.Description,
            CommunityId = dto.CommunityId,
            PostType    = PostType.Poll,
            Poll        = new CreatePollDto
            {
                Question         = dto.Question,
                IsMultipleChoice = dto.IsMultipleChoice,
                EndsAt           = dto.EndsAt,
                Options          = dto.Options
            }
        };

        return _postService.CreatePostAsync(createDto);
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  GET
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<PostDto>> GetPollByPostIdAsync(Guid postId)
    {
        var isPoll = await _db.Posts.AnyAsync(p => p.Id == postId && p.PostType == PostType.Poll && p.DeletedAt == null);
        if (!isPoll) return new Response<PostDto>("Anket bulunamadı.");
        return await _postService.GetPostByIdAsync(postId);
    }

    public async Task<Response<List<PostDto>>> GetCommunityPollsAsync(Guid communityId, int page = 1, int pageSize = 20)
    {
        page     = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 50);
        var userId = _userContext.UserId;

        var postIds = await _db.Posts
            .Where(p => p.CommunityId == communityId && p.PostType == PostType.Poll && p.DeletedAt == null)
            .OrderByDescending(p => p.IsPinned)
            .ThenByDescending(p => p.Created)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(p => p.Id)
            .ToListAsync();

        return new Response<List<PostDto>>(
            await BuildDtoListAsync(postIds, userId));
    }

    public async Task<Response<List<PostDto>>> GetUserPollsAsync(Guid userId, int page = 1, int pageSize = 20)
    {
        page     = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 50);
        var currentUserId = _userContext.UserId;

        var postIds = await _db.Posts
            .Where(p => p.UserId == userId && p.CommunityId == null && p.PostType == PostType.Poll && p.DeletedAt == null)
            .OrderByDescending(p => p.Created)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(p => p.Id)
            .ToListAsync();

        return new Response<List<PostDto>>(
            await BuildDtoListAsync(postIds, currentUserId));
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  VOTE
    // ─────────────────────────────────────────────────────────────────────────

    public Task<Response<PollDto>> VoteAsync(Guid postId, VotePollDto dto)
        => _postService.VoteAsync(postId, dto);

    // ─────────────────────────────────────────────────────────────────────────
    //  CLOSE
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<object>> ClosePollAsync(Guid postId)
    {
        var userId = _userContext.UserId;

        var post = await _db.Posts.FirstOrDefaultAsync(p => p.Id == postId && p.PostType == PostType.Poll && p.DeletedAt == null);
        if (post == null) return new Response<object>("Anket bulunamadı.");

        // Yetki: sahibi veya community admin/moderatör
        var isOwner = post.UserId == userId;
        var isAdmin = post.CommunityId.HasValue && await _db.CommunityMembers.AnyAsync(m =>
            m.CommunityId == post.CommunityId.Value && m.UserId == userId &&
            (m.Role == CommunityMemberRole.Admin || m.Role == CommunityMemberRole.Moderator));

        if (!isOwner && !isAdmin)
            return new Response<object>("Bu anketi kapatma yetkiniz yok.");

        var poll = await _db.Polls.AsTracking().FirstOrDefaultAsync(p => p.PostId == postId);
        if (poll == null) return new Response<object>("Anket verisi bulunamadı.");

        poll.EndsAt = DateTime.UtcNow;  // şimdiye çek → hemen kapanmış sayılır
        await _db.SaveChangesAsync();

        return new Response<object>(new { postId, closed = true, closedAt = poll.EndsAt });
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  DELETE
    // ─────────────────────────────────────────────────────────────────────────

    public Task<Response<object>> DeletePollAsync(Guid postId)
        => _postService.DeletePostAsync(postId);

    // ─────────────────────────────────────────────────────────────────────────
    //  HELPERS
    // ─────────────────────────────────────────────────────────────────────────

    private async Task<List<PostDto>> BuildDtoListAsync(List<Guid> postIds, Guid currentUserId)
    {
        var dtos = new List<PostDto>();
        foreach (var id in postIds)
        {
            var result = await _postService.GetPostByIdAsync(id);
            if (result.Succeeded && result.Data != null)
                dtos.Add(result.Data);
        }
        return dtos;
    }
}
