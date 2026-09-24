#nullable enable
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Posts;
using CleanArchitecture.Core.Entities.Comments;
using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Entities.Interactions;
using CleanArchitecture.Core.Entities.Posts;
using CleanArchitecture.Core.Entities.Polls;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Posts;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Posts;

public class PostService : IPostService
{
    private readonly ApplicationDbContext _db;
    private readonly IUserContext _userContext;
    private readonly INotificationService _notificationService;

    public PostService(
        ApplicationDbContext db,
        IUserContext userContext,
        INotificationService notificationService)
    {
        _db = db;
        _userContext = userContext;
        _notificationService = notificationService;
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  CREATE / UPDATE / DELETE
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<PostDto>> CreatePostAsync(CreatePostDto dto)
    {
        var userId = _userContext.UserId;

        // Community üyelik kontrolü
        if (dto.CommunityId.HasValue)
        {
            var isMember = await _db.CommunityMembers
                .AnyAsync(m => m.CommunityId == dto.CommunityId.Value && m.UserId == userId);
            if (!isMember)
                return new Response<PostDto>("Bu community'de gönderi paylaşma yetkiniz yok.");
        }

        // Poll için en az 2 seçenek zorunlu
        if (dto.PostType == PostType.Poll)
        {
            if (dto.Poll == null || dto.Poll.Options.Count < 2)
                return new Response<PostDto>("Anket için en az 2 seçenek gereklidir.");
        }

        var post = new Post
        {
            UserId      = userId,
            CommunityId = dto.CommunityId,
            PostType    = dto.PostType,
            Title       = dto.Title,
            Content     = dto.Content,
            LinkedNoteId = dto.LinkedNoteId
        };

        // P0-10: Post + Poll + Options tek transaction içinde
        await using var tx = await _db.Database.BeginTransactionAsync();
        try
        {
            _db.Posts.Add(post);
            await _db.SaveChangesAsync();

            // Poll oluştur
            if (dto.PostType == PostType.Poll && dto.Poll != null)
            {
                if (dto.Poll.Options == null || dto.Poll.Options.Count < 2)
                    return new Response<PostDto>("Anket en az 2 seçenek içermelidir.");

                var poll = new Poll
                {
                    PostId           = post.Id,
                    Question         = dto.Poll.Question,
                    IsMultipleChoice = dto.Poll.IsMultipleChoice,
                    EndsAt           = dto.Poll.EndsAt
                };
                _db.Polls.Add(poll);

                foreach (var optionText in dto.Poll.Options)
                {
                    _db.PollOptions.Add(new PollOption
                    {
                        PollId     = poll.Id,
                        OptionText = optionText,
                        VoteCount  = 0
                    });
                }
                await _db.SaveChangesAsync();
            }

            await tx.CommitAsync();
        }
        catch
        {
            await tx.RollbackAsync();
            throw;
        }

        return new Response<PostDto>(await BuildPostDtoAsync(post.Id, userId), "Post oluşturuldu.");
    }

    public async Task<Response<PostDto>> UpdatePostAsync(Guid postId, UpdatePostDto dto)
    {
        var userId = _userContext.UserId;
        var post   = await _db.Posts.AsTracking().FirstOrDefaultAsync(p => p.Id == postId && p.DeletedAt == null);

        if (post == null) return new Response<PostDto>("Post bulunamadı.");
        if (post.UserId != userId) return new Response<PostDto>("Bu postu düzenleme yetkiniz yok.");

        if (!string.IsNullOrWhiteSpace(dto.Title))   post.Title   = dto.Title;
        if (dto.Content != null)                      post.Content = dto.Content;

        await _db.SaveChangesAsync();
        return new Response<PostDto>(await BuildPostDtoAsync(post.Id, userId));
    }

    public async Task<Response<bool>> DeletePostAsync(Guid postId)
    {
        var userId = _userContext.UserId;
        var post   = await _db.Posts.AsTracking().FirstOrDefaultAsync(p => p.Id == postId && p.DeletedAt == null);

        if (post == null) return new Response<bool>("Post bulunamadı.");

        // Sahibi veya community admin silebilir
        var isOwner = post.UserId == userId;
        var isAdmin = post.CommunityId.HasValue && await _db.CommunityMembers.AnyAsync(m =>
            m.CommunityId == post.CommunityId.Value &&
            m.UserId == userId &&
            (m.Role == CommunityMemberRole.Admin || m.Role == CommunityMemberRole.Moderator));

        if (!isOwner && !isAdmin)
            return new Response<bool>("Bu postu silme yetkiniz yok.");

        post.DeletedAt = DateTime.UtcNow;
        await _db.SaveChangesAsync();
        return new Response<bool>(true, "Post başarıyla silindi.");
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  GET
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<PostDto>> GetPostByIdAsync(Guid postId)
    {
        var userId = _userContext.UserId;
        var exists = await _db.Posts.AnyAsync(p => p.Id == postId && p.DeletedAt == null);
        if (!exists) return new Response<PostDto>("Post bulunamadı.");
        return new Response<PostDto>(await BuildPostDtoAsync(postId, userId));
    }

    public async Task<Response<List<PostDto>>> GetCommunityPostsAsync(Guid communityId, int page = 1, int pageSize = 20)
    {
        page     = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 50);
        var userId = _userContext.UserId;

        // P0-4: Private community için üyelik kontrolü
        var community = await _db.Communities
            .FirstOrDefaultAsync(c => c.Id == communityId && c.DeletedAt == null);
        if (community == null)
            return new Response<List<PostDto>>("Community bulunamadı.");
        if (community.Visibility == CleanArchitecture.Core.Enums.VisibilityType.Private)
        {
            var isMember = await _db.CommunityMembers
                .AnyAsync(m => m.CommunityId == communityId && m.UserId == userId && !m.IsBanned);
            if (!isMember)
                return new Response<List<PostDto>>("Bu community'ye erişim yetkiniz yok.");
        }

        var postIds = await _db.Posts
            .Where(p => p.CommunityId == communityId && p.DeletedAt == null)
            .OrderByDescending(p => p.IsPinned)
            .ThenByDescending(p => p.Created)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(p => p.Id)
            .ToListAsync();

        var dtos = new List<PostDto>();
        foreach (var id in postIds)
            dtos.Add(await BuildPostDtoAsync(id, userId));

        return new Response<List<PostDto>>(dtos);
    }

    public async Task<Response<List<PostDto>>> GetUserPostsAsync(Guid userId, int page = 1, int pageSize = 20)
    {
        page     = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 50);
        var currentUserId = _userContext.UserId;

        var postIds = await _db.Posts
            .Where(p => p.UserId == userId && p.CommunityId == null && p.DeletedAt == null)
            .OrderByDescending(p => p.Created)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(p => p.Id)
            .ToListAsync();

        var dtos = new List<PostDto>();
        foreach (var id in postIds)
            dtos.Add(await BuildPostDtoAsync(id, currentUserId));

        return new Response<List<PostDto>>(dtos);
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  LIKE / PIN
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<bool>> ToggleLikeAsync(Guid postId)
    {
        var userId = _userContext.UserId;
        var post   = await _db.Posts.AsTracking().FirstOrDefaultAsync(p => p.Id == postId && p.DeletedAt == null);
        if (post == null) return new Response<bool>("Post bulunamadı.");

        var existing = await _db.PostLikes.FirstOrDefaultAsync(l => l.PostId == postId && l.UserId == userId);
        bool isLiked;

        if (existing != null)
        {
            _db.PostLikes.Remove(existing);
            isLiked = false;
            // P0-9: Atomik SQL decrement
            await _db.Posts
                .Where(p => p.Id == postId)
                .ExecuteUpdateAsync(p => p.SetProperty(x => x.LikeCount, x => x.LikeCount > 0 ? x.LikeCount - 1 : 0));
        }
        else
        {
            _db.PostLikes.Add(new PostLike { PostId = postId, UserId = userId, CreatedAt = DateTime.UtcNow });
            isLiked = true;
            // P0-9: Atomik SQL increment
            await _db.Posts
                .Where(p => p.Id == postId)
                .ExecuteUpdateAsync(p => p.SetProperty(x => x.LikeCount, x => x.LikeCount + 1));

            if (post.UserId != userId)
                await _notificationService.CreateNotificationAsync(
                    userId: post.UserId, actorId: userId,
                    type: "PostLiked", title: "Postun beğenildi!",
                    message: $"\"{post.Title}\" adlı postun beğenildi.",
                    referenceType: "Post", referenceId: postId);
        }

        await _db.SaveChangesAsync();
        return new Response<bool>(isLiked, isLiked ? "Post beğenildi." : "Beğeni kaldırıldı.");
    }

    public async Task<Response<bool>> PinPostAsync(Guid postId)
        => await SetPinAsync(postId, true);

    public async Task<Response<bool>> UnpinPostAsync(Guid postId)
        => await SetPinAsync(postId, false);

    private async Task<Response<bool>> SetPinAsync(Guid postId, bool pin)
    {
        var userId = _userContext.UserId;
        var post   = await _db.Posts.AsTracking().FirstOrDefaultAsync(p => p.Id == postId && p.DeletedAt == null);
        if (post == null) return new Response<bool>("Post bulunamadı.");

        if (!post.CommunityId.HasValue)
            return new Response<bool>("Sadece community postları sabitlenebilir.");

        var isAdmin = await _db.CommunityMembers.AnyAsync(m =>
            m.CommunityId == post.CommunityId.Value && m.UserId == userId &&
            (m.Role == CommunityMemberRole.Admin || m.Role == CommunityMemberRole.Moderator));

        if (!isAdmin) return new Response<bool>("Bu işlem için admin/moderatör yetkisi gereklidir.");

        post.IsPinned = pin;
        await _db.SaveChangesAsync();
        return new Response<bool>(true, pin ? "Post sabitlendi." : "Post sabitlemesi kaldırıldı.");
    }

    public async Task<Response<bool>> ReportPostAsync(Guid postId, CreateReportRequest request)
    {
        var userId = _userContext.UserId;
        var post = await _db.Posts.FirstOrDefaultAsync(p => p.Id == postId && p.DeletedAt == null);
        if (post == null)
            return new Response<bool>("Post bulunamadı.");

        if (string.IsNullOrWhiteSpace(request?.Reason))
            return new Response<bool>("Şikayet gerekçesi belirtilmelidir.");

        var existingReport = await _db.PostReports
            .FirstOrDefaultAsync(pr => pr.PostId == postId && pr.ReportedBy == userId && pr.Status == ReportStatus.Pending);

        if (existingReport != null)
            return new Response<bool>("Bu post için henüz sonuçlanmamış bir şikayetiniz bulunmaktadır.");

        var report = new PostReport
        {
            PostId = postId,
            ReportedBy = userId,
            Reason = request.Reason.Trim(),
            Status = ReportStatus.Pending,
            Created = DateTime.UtcNow,
            CreatedBy = userId.ToString()
        };

        _db.PostReports.Add(report);
        await _db.SaveChangesAsync();

        return new Response<bool>(true, "Şikayetiniz başarıyla iletildi. İncelenecektir.");
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  COMMENTS
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<PostCommentDto>> AddCommentAsync(Guid postId, CreatePostCommentDto dto)
    {
        var userId = _userContext.UserId;
        var post   = await _db.Posts.FirstOrDefaultAsync(p => p.Id == postId && p.DeletedAt == null);
        if (post == null) return new Response<PostCommentDto>("Post bulunamadı.");

        var comment = new PostComment
        {
            PostId          = postId,
            UserId          = userId,
            Content         = dto.Content,
            ParentCommentId = dto.ParentCommentId
        };

        _db.PostComments.Add(comment);
        post.CommentCount++;
        await _db.SaveChangesAsync();

        // Bildirim: postun sahibine (kendi yorumunu sayma)
        if (post.UserId != userId)
            await _notificationService.CreateNotificationAsync(
                userId: post.UserId, actorId: userId,
                type: "PostCommented", title: "Postuna yorum yapıldı",
                message: $"\"{post.Title}\" adlı postuna yorum yapıldı.",
                referenceType: "Post", referenceId: postId);

        return new Response<PostCommentDto>(await BuildCommentDtoAsync(comment.Id, userId));
    }

    public async Task<Response<bool>> DeleteCommentAsync(Guid commentId)
    {
        var userId  = _userContext.UserId;
        var comment = await _db.PostComments.AsTracking()
            .Include(c => c.Post)
            .FirstOrDefaultAsync(c => c.Id == commentId && c.DeletedAt == null);

        if (comment == null) return new Response<bool>("Yorum bulunamadı.");

        var isOwner = comment.UserId == userId;
        var isAdmin = comment.Post.CommunityId.HasValue && await _db.CommunityMembers.AnyAsync(m =>
            m.CommunityId == comment.Post.CommunityId.Value && m.UserId == userId &&
            (m.Role == CommunityMemberRole.Admin || m.Role == CommunityMemberRole.Moderator));

        if (!isOwner && !isAdmin) return new Response<bool>("Bu yorumu silme yetkiniz yok.");

        comment.DeletedAt = DateTime.UtcNow;

        var post = await _db.Posts.AsTracking().FirstOrDefaultAsync(p => p.Id == comment.PostId);
        if (post != null) post.CommentCount = Math.Max(post.CommentCount - 1, 0);

        await _db.SaveChangesAsync();
        return new Response<bool>(true, "Yorum silindi.");
    }

    public async Task<Response<List<PostCommentDto>>> GetCommentsAsync(Guid postId)
    {
        var userId = _userContext.UserId;

        var topLevelIds = await _db.PostComments
            .Where(c => c.PostId == postId && c.ParentCommentId == null && c.DeletedAt == null)
            .OrderBy(c => c.Created)
            .Select(c => c.Id)
            .ToListAsync();

        var result = new List<PostCommentDto>();
        foreach (var id in topLevelIds)
            result.Add(await BuildCommentDtoAsync(id, userId));

        return new Response<List<PostCommentDto>>(result);
    }

    public async Task<Response<bool>> ToggleCommentLikeAsync(Guid commentId)
    {
        var userId  = _userContext.UserId;
        var comment = await _db.PostComments.FirstOrDefaultAsync(c => c.Id == commentId && c.DeletedAt == null);
        if (comment == null) return new Response<bool>("Yorum bulunamadı.");

        var existing = await _db.PostCommentLikes
            .FirstOrDefaultAsync(l => l.PostCommentId == commentId && l.UserId == userId);

        bool isLiked;
        if (existing != null)
        {
            _db.PostCommentLikes.Remove(existing);
            isLiked = false;
        }
        else
        {
            _db.PostCommentLikes.Add(new PostCommentLike { PostCommentId = commentId, UserId = userId });
            isLiked = true;
        }

        await _db.SaveChangesAsync();
        return new Response<bool>(isLiked, isLiked ? "Yorum beğenildi." : "Yorum beğenisi kaldırıldı.");
    }

    public async Task<Response<bool>> ReportCommentAsync(Guid commentId, CreateReportRequest request)
    {
        var userId = _userContext.UserId;
        var comment = await _db.PostComments.FirstOrDefaultAsync(c => c.Id == commentId && c.DeletedAt == null);
        if (comment == null)
            return new Response<bool>("Yorum bulunamadı.");

        if (string.IsNullOrWhiteSpace(request?.Reason))
            return new Response<bool>("Şikayet gerekçesi belirtilmelidir.");

        var existingReport = await _db.CommentReports
            .FirstOrDefaultAsync(cr => cr.CommentId == commentId && cr.ReportedBy == userId && cr.Status == ReportStatus.Pending);

        if (existingReport != null)
            return new Response<bool>("Bu yorum için henüz sonuçlanmamış bir şikayetiniz bulunmaktadır.");

        var report = new CommentReport
        {
            CommentId = commentId,
            ReportedBy = userId,
            Reason = request.Reason.Trim(),
            Status = ReportStatus.Pending,
            Created = DateTime.UtcNow,
            CreatedBy = userId.ToString()
        };

        _db.CommentReports.Add(report);
        await _db.SaveChangesAsync();

        return new Response<bool>(true, "Şikayetiniz başarıyla iletildi. İncelenecektir.");
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  POLL VOTE
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<bool>> RecordViewAsync(Guid postId)
    {
        var userId = _userContext.UserId;
        var today = DateTime.UtcNow.Date;

        // P0-8: Günde 1 kez deduplication
        var alreadyViewed = await _db.PostViews
            .AnyAsync(v => v.PostId == postId && v.UserId == userId && v.ViewedAt.Date == today);

        if (!alreadyViewed)
        {
            await _db.PostViews.AddAsync(new PostView
            {
                Id = Guid.NewGuid(),
                PostId   = postId,
                UserId   = userId,
                ViewedAt = DateTime.UtcNow
            });

            var post = await _db.Posts.AsTracking().FirstOrDefaultAsync(p => p.Id == postId);
            if (post != null) post.ViewCount++;

            await _db.SaveChangesAsync();
        }

        return new Response<bool>(true, "Görüntülenme kaydedildi.");
    }

    public async Task<Response<PollDto>> VoteAsync(Guid postId, VotePollDto dto)
    {
        var userId = _userContext.UserId;

        var poll = await _db.Polls.AsTracking()
            .Include(p => p.Options)
            .FirstOrDefaultAsync(p => p.PostId == postId);

        if (poll == null) return new Response<PollDto>("Bu post bir anket değil.");
        if (poll.EndsAt.HasValue && poll.EndsAt.Value < DateTime.UtcNow)
            return new Response<PollDto>("Anket süresi dolmuştur.");

        if (!poll.IsMultipleChoice && dto.OptionIds.Count > 1)
            return new Response<PollDto>("Bu ankette yalnızca bir seçenek seçilebilir.");

        // Kullanıcının mevcut oylarını çek
        var existingVotes = await _db.PollVotes
            .Where(v => poll.Options.Select(o => o.Id).Contains(v.PollOptionId) && v.UserId == userId)
            .ToListAsync();

        var existingOptionIds = existingVotes.Select(v => v.PollOptionId).ToList();

        // Toggle: zaten oy verilmişse kaldır
        var toRemove = existingVotes.Where(v => dto.OptionIds.Contains(v.PollOptionId)).ToList();
        var toAdd    = dto.OptionIds.Where(id => !existingOptionIds.Contains(id)).ToList();

        foreach (var vote in toRemove)
        {
            _db.PollVotes.Remove(vote);
        }
        await _db.SaveChangesAsync();

        // P0-9: Atomik SQL decrement (sıfırın altına düşmez)
        foreach (var vote in toRemove)
        {
            await _db.PollOptions
                .Where(o => o.Id == vote.PollOptionId)
                .ExecuteUpdateAsync(o => o.SetProperty(x => x.VoteCount, x => x.VoteCount > 0 ? x.VoteCount - 1 : 0));
        }

        // P0-9: Atomik SQL increment
        foreach (var optionId in toAdd)
        {
            var opt = poll.Options.FirstOrDefault(o => o.Id == optionId);
            if (opt == null) continue;
            _db.PollVotes.Add(new PollVote { PollOptionId = optionId, UserId = userId, VotedAt = DateTime.UtcNow });
            await _db.PollOptions
                .Where(o => o.Id == optionId)
                .ExecuteUpdateAsync(o => o.SetProperty(x => x.VoteCount, x => x.VoteCount + 1));
        }
        await _db.SaveChangesAsync();

        return new Response<PollDto>(await BuildPollDtoAsync(poll.Id, userId));
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  BUILDERS (shared projection helpers)
    // ─────────────────────────────────────────────────────────────────────────

    private async Task<PostDto> BuildPostDtoAsync(Guid postId, Guid currentUserId)
    {
        var p = await _db.Posts
            .Where(x => x.Id == postId)
            .Select(x => new
            {
                x.Id, x.Title, x.Content, x.ImageUrl, x.PostType, x.IsPinned,
                x.LikeCount, x.CommentCount, x.ViewCount,
                CreatedAt   = x.Created,
                x.UserId, x.CommunityId,
                x.LinkedNoteId,
                LinkedNoteTitle  = x.LinkedNote != null ? x.LinkedNote.Title : null,
                CommunityName    = x.Community != null ? x.Community.Name : null,
                AuthorName       = x.User.Name + " " + x.User.Surname,
                AuthorAvatarUrl  = x.User.Profile != null ? x.User.Profile.AvatarUrl : null,
                AuthorIdentityId = x.User.IdentityId,
                IsLikedByMe      = _db.PostLikes.Any(l => l.PostId == x.Id && l.UserId == currentUserId)
            })
            .FirstAsync();

        // Author username
        var authorUsername = await _db.Users
            .Where(u => u.Id == p.AuthorIdentityId)
            .Select(u => u.UserName)
            .FirstOrDefaultAsync();

        // Poll
        PollDto? pollDto = null;
        if (p.PostType == PostType.Poll)
        {
            var poll = await _db.Polls.Where(pl => pl.PostId == postId).Select(pl => pl.Id).FirstOrDefaultAsync();
            if (poll != default)
                pollDto = await BuildPollDtoAsync(poll, currentUserId);
        }

        return new PostDto
        {
            Id              = p.Id,
            Title           = p.Title,
            Content         = p.Content,
            ImageUrl        = p.ImageUrl,
            PostType        = p.PostType,
            IsPinned        = p.IsPinned,
            CreatedAt       = p.CreatedAt,
            LikeCount       = p.LikeCount,
            CommentCount    = p.CommentCount,
            ViewCount       = p.ViewCount,
            IsLikedByMe     = p.IsLikedByMe,
            AuthorId        = p.UserId,
            AuthorName      = p.AuthorName?.Trim(),
            AuthorUsername  = authorUsername,
            AuthorAvatarUrl = p.AuthorAvatarUrl,
            CommunityId     = p.CommunityId,
            CommunityName   = p.CommunityName,
            LinkedNoteId    = p.LinkedNoteId,
            LinkedNoteTitle = p.LinkedNoteTitle,
            Poll            = pollDto
        };
    }

    private async Task<PollDto> BuildPollDtoAsync(Guid pollId, Guid currentUserId)
    {
        var poll = await _db.Polls
            .Include(p => p.Options)
            .FirstAsync(p => p.Id == pollId);

        var myVotes = await _db.PollVotes
            .Where(v => poll.Options.Select(o => o.Id).Contains(v.PollOptionId) && v.UserId == currentUserId)
            .Select(v => v.PollOptionId)
            .ToListAsync();

        var totalVotes = poll.Options.Sum(o => o.VoteCount);

        return new PollDto
        {
            Id               = poll.Id,
            Question         = poll.Question,
            IsMultipleChoice = poll.IsMultipleChoice,
            EndsAt           = poll.EndsAt,
            TotalVotes       = totalVotes,
            MyVotedOptionIds = myVotes,
            Options = poll.Options.Select(o => new PollOptionDto
            {
                Id         = o.Id,
                OptionText = o.OptionText,
                VoteCount  = o.VoteCount,
                Percentage = totalVotes > 0 ? Math.Round((double)o.VoteCount / totalVotes * 100, 1) : 0
            }).ToList()
        };
    }

    private async Task<PostCommentDto> BuildCommentDtoAsync(Guid commentId, Guid currentUserId)
    {
        var c = await _db.PostComments
            .Where(x => x.Id == commentId)
            .Select(x => new
            {
                x.Id, x.PostId, x.ParentCommentId, x.Content,
                CreatedAt      = x.Created,
                x.UserId,
                AuthorName     = x.User.Name + " " + x.User.Surname,
                AuthorAvatar   = x.User.Profile != null ? x.User.Profile.AvatarUrl : null,
                AuthorIdentity = x.User.IdentityId,
                LikeCount      = _db.PostCommentLikes.Count(l => l.PostCommentId == x.Id),
                IsLikedByMe    = _db.PostCommentLikes.Any(l => l.PostCommentId == x.Id && l.UserId == currentUserId)
            })
            .FirstAsync();

        var authorUsername = await _db.Users
            .Where(u => u.Id == c.AuthorIdentity)
            .Select(u => u.UserName)
            .FirstOrDefaultAsync();

        // Replies
        var replyIds = await _db.PostComments
            .Where(r => r.ParentCommentId == commentId && r.DeletedAt == null)
            .OrderBy(r => r.Created)
            .Select(r => r.Id)
            .ToListAsync();

        var replies = new List<PostCommentDto>();
        foreach (var rid in replyIds)
            replies.Add(await BuildCommentDtoAsync(rid, currentUserId));

        return new PostCommentDto
        {
            Id              = c.Id,
            PostId          = c.PostId,
            ParentCommentId = c.ParentCommentId,
            Content         = c.Content,
            CreatedAt       = c.CreatedAt,
            LikeCount       = c.LikeCount,
            IsLikedByMe     = c.IsLikedByMe,
            AuthorId        = c.UserId,
            AuthorName      = c.AuthorName?.Trim(),
            AuthorUsername  = authorUsername,
            AuthorAvatarUrl = c.AuthorAvatar,
            Replies         = replies
        };
    }

}
