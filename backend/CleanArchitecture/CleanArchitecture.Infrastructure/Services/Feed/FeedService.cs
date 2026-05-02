#nullable enable
using System;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Collections.Generic;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Feed;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Entities.Posts;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Feed;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services.Feed;

public class FeedService : IFeedService
{
    private const int MaxPageSize = 50;
    private const int DefaultPageSize = 15;

    private readonly ApplicationDbContext _db;
    private readonly IUserContext _userContext;

    public FeedService(ApplicationDbContext db, IUserContext userContext)
    {
        _db = db;
        _userContext = userContext;
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  PUBLIC
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<FeedResponseDto>> GetFollowingFeedAsync(
        string? cursor,
        int pageSize = DefaultPageSize)
    {
        pageSize = Math.Clamp(pageSize, 1, MaxPageSize);

        var userId = _userContext.UserId;

        // 1. Takip edilen kullanıcı ID'lerini çek (sadece kabul edilmiş follow'lar)
        var followingIds = await _db.Follows
            .Where(f => f.FollowerId == userId && f.Status == FollowStatus.Following)
            .Select(f => f.FollowingId)
            .ToListAsync();

        if (followingIds.Count == 0)
        {
            return new Response<FeedResponseDto>(new FeedResponseDto());
        }

        // 2. Cursor'u parse et
        (DateTime? afterCreatedAt, Guid? afterId, int postPage) = ParseCursor(cursor);

        // 3. Feed query
        //    Sıralama: CreatedAt DESC, Id DESC (tie-breaker — UUID v1mc sıraya yakın ama garanti değil)
        //    Cursor: son gelen paketin en eski elemanından (yani listenin sonundaki) devam et
        var query = _db.Notes
            .Where(n =>
                followingIds.Contains(n.CreatorId) &&
                n.DeletedAt == null &&
                (n.Visibility == VisibilityType.Public ||
                 n.Visibility == VisibilityType.FollowersOnly))
            .AsQueryable();

        // Cursor filtresi — "bu cursor'dan daha eski" kayıtları getir
        if (afterCreatedAt.HasValue && afterId.HasValue)
        {
            query = query.Where(n =>
                n.Created < afterCreatedAt.Value ||
                (n.Created == afterCreatedAt.Value && n.Id.CompareTo(afterId.Value) < 0));
        }

        // pageSize + 1 çekiyoruz: +1 ile daha fazla veri olup olmadığını anlıyoruz
        var rawNotes = await query
            .OrderByDescending(n => n.Created)
            .ThenByDescending(n => n.Id)
            .Take(pageSize + 1)
            .Select(n => new
            {
                n.Id,
                n.Title,
                n.Description,
                n.FileUrl,
                n.FileType,
                n.Visibility,
                n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                n.CreatorId,
                CreatorName = n.Creator.Name + " " + n.Creator.Surname,
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt = n.Created,
                LikeCount = n.Likes.Count(),
                ViewCount = n.Views.Count(),
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = n.Likes.Any(l => l.UserId == userId),
                IsPaid = _db.ResourcePricings.Any(p =>
                    p.ResourceType == PaidResourceType.Note &&
                    p.ResourceId == n.Id &&
                    p.IsActive),
                HasAccess = _db.PaidResourceAccesses.Any(a =>
                    a.UserId == userId &&
                    a.ResourceType == PaidResourceType.Note &&
                    a.ResourceId == n.Id &&
                    a.Status != PaidAccessStatus.Refunded),
                Pricing = _db.ResourcePricings
                    .Where(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive)
                    .Select(p => new ResourcePricingDto
                    {
                        Id = p.Id,
                        ResourceType = p.ResourceType,
                        ResourceId = p.ResourceId,
                        UnitAmount = p.UnitAmount,
                        Currency = p.Currency,
                        IsActive = p.IsActive
                    })
                    .FirstOrDefault()
            })
            .ToListAsync();

        // 4. Creator username'lerini çek (Identity tablosundan, toplu join)
        var creatorIds = rawNotes.Select(n => n.CreatorId).Distinct().ToList();

        var usernameMap = await (
            from appUser in _db.AppUsers
            join identity in _db.Users on appUser.IdentityId equals identity.Id
            where creatorIds.Contains(appUser.Id)
            select new { appUser.Id, identity.UserName }
        ).ToDictionaryAsync(x => x.Id, x => x.UserName);

        // 5. HasMore tespiti
        var hasMore = rawNotes.Count > pageSize;
        var pageItems = hasMore ? rawNotes.Take(pageSize).ToList() : rawNotes;
        var pageItemCount = pageItems.Count;

        // 6. DTO dönüşümü
        var items = pageItems.Select(n => new FeedNoteDto
        {
            Id = n.Id,
            Title = n.Title,
            Description = n.Description,
            FileUrl = n.FileUrl,
            FileType = n.FileType,
            Visibility = n.Visibility.ToString(),
            RepositoryId = n.RepositoryId,
            RepositoryName = n.RepositoryName,
            CreatorId = n.CreatorId,
            CreatorName = n.CreatorName?.Trim(),
            CreatorUsername = usernameMap.TryGetValue(n.CreatorId, out var uname) ? uname : null,
            CreatorAvatarUrl = n.CreatorAvatarUrl,
            CreatedAt = n.CreatedAt,
            LikeCount = n.LikeCount,
            ViewCount = n.ViewCount,
            CommentCount = n.CommentCount,
            IsLikedByMe = n.IsLikedByMe,
            IsPaid = n.IsPaid,
            HasAccess = !n.IsPaid || n.HasAccess,
            Pricing = n.IsPaid ? n.Pricing : null,
        }).ToList();

        // 7. Takip edilen kullanıcıların paylaşımlarını çek (offset-based, postPage cursor'a gömülü)
        var postsQuery = _db.Posts
            .Where(p => followingIds.Contains(p.UserId) && p.DeletedAt == null)
            .OrderByDescending(p => p.Created)
            .ThenByDescending(p => p.Id)
            .Skip((postPage - 1) * pageSize)
            .Take(pageSize);

        var posts = await FetchPostDtosAsync(postsQuery, userId);

        // 8. NextCursor oluştur (son notun createdAt + id + bir sonraki post sayfası)
        string? nextCursor = null;
        if (hasMore && pageItemCount > 0)
        {
            var last = pageItems[^1];
            nextCursor = BuildCursor(last.CreatedAt, last.Id, postPage + 1);
        }

        return new Response<FeedResponseDto>(new FeedResponseDto
        {
            Items = items,
            Posts = posts,
            NextCursor = nextCursor
        });
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  TRENDING FEED
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<TrendingFeedResponseDto>> GetTrendingFeedAsync(
        FeedSortBy sortBy = FeedSortBy.Trending,
        int? withinDays = 7,
        int? minLikeCount = null,
        int? minViewCount = null,
        int page = 1,
        int pageSize = 20)
    {
        pageSize = Math.Clamp(pageSize, 1, 50);
        if (withinDays.HasValue)
            withinDays = Math.Clamp(withinDays.Value, 1, 3650);
        if (minLikeCount.HasValue)
            minLikeCount = Math.Max(minLikeCount.Value, 0);
        if (minViewCount.HasValue)
            minViewCount = Math.Max(minViewCount.Value, 0);
        page = Math.Max(page, 1);

        var userId = _userContext.UserId;

        // Sadece herkese açık, silinmemiş notlar
        var baseQuery = _db.Notes
            .Where(n =>
                n.DeletedAt == null &&
                n.Visibility == VisibilityType.Public);

        // Zaman penceresi — null ise tüm zamanlar
        var cutoff = withinDays.HasValue ? DateTime.UtcNow.AddDays(-withinDays.Value) : (DateTime?)null;
        if (cutoff.HasValue)
            baseQuery = baseQuery.Where(n => n.Created >= cutoff.Value);

        // Minimum beğeni / görüntüleme filtreleri
        // EF bunları SQL'e correlated subquery olarak çevirir:
        //   WHERE (SELECT COUNT(*) FROM NoteLikes WHERE NoteId = n.Id) >= @minLikeCount
        if (minLikeCount.HasValue)
            baseQuery = baseQuery.Where(n => n.Likes.Count() >= minLikeCount.Value);
        if (minViewCount.HasValue)
            baseQuery = baseQuery.Where(n => n.Views.Count() >= minViewCount.Value);

        // Toplam sayıyı çek (TotalPages için)
        var totalCount = await baseQuery.CountAsync();

        // Skor hesabını projection içinde yapıyoruz
        // EF bunu SQL'e çevirir: ORDER BY (likes*2 + views) DESC
        var scoredQuery = baseQuery.Select(n => new
        {
            n.Id,
            n.Title,
            n.Description,
            n.FileUrl,
            n.FileType,
            n.Visibility,
            n.RepositoryId,
            RepositoryName    = n.Repository != null ? n.Repository.Name : null,
            n.CreatorId,
            CreatorName       = n.Creator.Name + " " + n.Creator.Surname,
            CreatorAvatarUrl  = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
            CreatedAt         = n.Created,
            LikeCount         = n.Likes.Count(),
            ViewCount         = n.Views.Count(),
            CommentCount      = n.Comments.Count(c => c.DeletedAt == null),
            IsLikedByMe       = n.Likes.Any(l => l.UserId == userId),
            IsPaid = _db.ResourcePricings.Any(p =>
                p.ResourceType == PaidResourceType.Note &&
                p.ResourceId == n.Id &&
                p.IsActive),
            HasAccess = _db.PaidResourceAccesses.Any(a =>
                a.UserId == userId &&
                a.ResourceType == PaidResourceType.Note &&
                a.ResourceId == n.Id &&
                a.Status != PaidAccessStatus.Refunded),
            Pricing = _db.ResourcePricings
                .Where(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive)
                .Select(p => new ResourcePricingDto
                {
                    Id            = p.Id,
                    ResourceType  = p.ResourceType,
                    ResourceId    = p.ResourceId,
                    UnitAmount    = p.UnitAmount,
                    Currency      = p.Currency,
                    IsActive      = p.IsActive
                })
                .FirstOrDefault()
        });

        // Sıralama
        var orderedQuery = sortBy switch
        {
            FeedSortBy.MostLiked  => scoredQuery.OrderByDescending(n => n.LikeCount)
                                                 .ThenByDescending(n => n.CreatedAt),
            FeedSortBy.MostViewed => scoredQuery.OrderByDescending(n => n.ViewCount)
                                                 .ThenByDescending(n => n.CreatedAt),
            _                     => scoredQuery.OrderByDescending(n => n.LikeCount * 2 + n.ViewCount)
                                                 .ThenByDescending(n => n.CreatedAt)
        };

        var rawNotes = await orderedQuery
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        // Creator username'lerini toplu çek
        var creatorIds   = rawNotes.Select(n => n.CreatorId).Distinct().ToList();
        var usernameMap  = await (
            from appUser in _db.AppUsers
            join identity in _db.Users on appUser.IdentityId equals identity.Id
            where creatorIds.Contains(appUser.Id)
            select new { appUser.Id, identity.UserName }
        ).ToDictionaryAsync(x => x.Id, x => x.UserName);

        var items = rawNotes.Select(n => new FeedNoteDto
        {
            Id               = n.Id,
            Title            = n.Title,
            Description      = n.Description,
            FileUrl          = n.FileUrl,
            FileType         = n.FileType,
            Visibility       = n.Visibility.ToString(),
            RepositoryId     = n.RepositoryId,
            RepositoryName   = n.RepositoryName,
            CreatorId        = n.CreatorId,
            CreatorName      = n.CreatorName?.Trim(),
            CreatorUsername  = usernameMap.TryGetValue(n.CreatorId, out var uname) ? uname : null,
            CreatorAvatarUrl = n.CreatorAvatarUrl,
            CreatedAt        = n.CreatedAt,
            LikeCount        = n.LikeCount,
            ViewCount        = n.ViewCount,
            CommentCount     = n.CommentCount,
            IsLikedByMe      = n.IsLikedByMe,
            IsPaid           = n.IsPaid,
            HasAccess        = !n.IsPaid || n.HasAccess,
            Pricing          = n.IsPaid ? n.Pricing : null,
        }).ToList();

        // Trending postları çek
        var postBaseQuery = _db.Posts.Where(p => p.DeletedAt == null);
        if (cutoff.HasValue)
            postBaseQuery = postBaseQuery.Where(p => p.Created >= cutoff.Value);

        var orderedPostQuery = sortBy switch
        {
            FeedSortBy.MostLiked  => postBaseQuery.OrderByDescending(p => p.LikeCount).ThenByDescending(p => p.Created),
            FeedSortBy.MostViewed => postBaseQuery.OrderByDescending(p => p.ViewCount).ThenByDescending(p => p.Created),
            _                     => postBaseQuery.OrderByDescending(p => p.LikeCount * 2 + p.ViewCount).ThenByDescending(p => p.Created)
        };

        var posts = await FetchPostDtosAsync(
            orderedPostQuery.Skip((page - 1) * pageSize).Take(pageSize),
            userId);

        return new Response<TrendingFeedResponseDto>(new TrendingFeedResponseDto
        {
            Items      = items,
            Posts      = posts,
            TotalCount = totalCount,
            Page       = page,
            PageSize   = pageSize
        });
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  FOR YOU FEED
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<TrendingFeedResponseDto>> GetForYouFeedAsync(
        int page = 1,
        int pageSize = 20)
    {
        pageSize = Math.Clamp(pageSize, 1, 50);
        page     = Math.Max(page, 1);

        var userId = _userContext.UserId;

        // ── 1. Kullanıcının son 100 beğenisini çek ────────────────────────────
        var likedNoteIds = await _db.NoteLikes
            .Where(l => l.UserId == userId)
            .OrderByDescending(l => l.CreatedAt)
            .Take(100)
            .Select(l => l.NoteId)
            .ToListAsync();

        // Hiç beğeni yoksa trending'e fallback et
        if (likedNoteIds.Count == 0)
            return await GetTrendingFeedAsync(FeedSortBy.Trending, 30, page, pageSize);

        // ── 2. İlgi sinyallerini çıkar ────────────────────────────────────────

        // 2a. Tag sinyali — beğenilen notlardaki tüm tag ID'leri
        var likedTagIds = await _db.NoteTags
            .Where(nt => likedNoteIds.Contains(nt.NoteId))
            .Select(nt => nt.TagId)
            .Distinct()
            .ToListAsync();

        // 2b. Creator sinyali — beğenilen notların yaratıcıları
        var likedCreatorIds = await _db.Notes
            .Where(n => likedNoteIds.Contains(n.Id))
            .Select(n => n.CreatorId)
            .Distinct()
            .ToListAsync();

        // 2c. Co-liker sinyali — aynı notları beğenen diğer kullanıcılar (maks 300)
        var coLikerIds = await _db.NoteLikes
            .Where(l => likedNoteIds.Contains(l.NoteId) && l.UserId != userId)
            .Select(l => l.UserId)
            .Distinct()
            .Take(300)
            .ToListAsync();

        // 2d. Co-liker'ların beğendiği notlar (henüz beğenilmemişler, maks 600)
        var coLikerLikedNoteIds = await _db.NoteLikes
            .Where(l => coLikerIds.Contains(l.UserId) && !likedNoteIds.Contains(l.NoteId))
            .Select(l => l.NoteId)
            .Distinct()
            .Take(600)
            .ToListAsync();

        // ── 3. Aday notları çek + ham skoru hesapla (DB'de) ──────────────────
        //    Public, silinmemiş, kendi notları değil, zaten beğenilmemiş
        var candidates = await _db.Notes
            .Where(n =>
                n.DeletedAt == null &&
                n.Visibility == VisibilityType.Public &&
                n.CreatorId != userId &&
                !likedNoteIds.Contains(n.Id) &&
                (
                    _db.NoteTags.Any(nt => nt.NoteId == n.Id && likedTagIds.Contains(nt.TagId)) ||
                    likedCreatorIds.Contains(n.CreatorId) ||
                    coLikerLikedNoteIds.Contains(n.Id)
                ))
            .Select(n => new
            {
                n.Id,
                CreatedAt    = n.Created,
                TagScore     = _db.NoteTags.Count(nt => nt.NoteId == n.Id && likedTagIds.Contains(nt.TagId)),
                CreatorBonus = likedCreatorIds.Contains(n.CreatorId) ? 2 : 0,
                CoLikerBonus = coLikerLikedNoteIds.Contains(n.Id)   ? 1 : 0,
            })
            .Take(800) // upper bound — sonrası memory'de sıralanacak
            .ToListAsync();

        // ── 4. Memory'de ağırlıklı skor hesapla & sırala ─────────────────────
        //    tagScore × 3  +  creatorBonus × 2  +  coLikerBonus × 1
        //    Eşitlikte en yeni not önce gelir
        var totalCount = candidates.Count;

        var pagedIds = candidates
            .Select(c => new
            {
                c.Id,
                c.CreatedAt,
                Score = c.TagScore * 3 + c.CreatorBonus + c.CoLikerBonus
            })
            .OrderByDescending(c => c.Score)
            .ThenByDescending(c => c.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(c => c.Id)
            .ToList();

        if (pagedIds.Count == 0)
        {
            return new Response<TrendingFeedResponseDto>(new TrendingFeedResponseDto
            {
                Items      = new List<FeedNoteDto>(),
                TotalCount = 0,
                Page       = page,
                PageSize   = pageSize
            });
        }

        // ── 5. Seçilen ID'ler için tam not detaylarını çek ───────────────────
        var noteDetails = await _db.Notes
            .Where(n => pagedIds.Contains(n.Id))
            .Select(n => new
            {
                n.Id,
                n.Title,
                n.Description,
                n.FileUrl,
                n.FileType,
                n.Visibility,
                n.RepositoryId,
                RepositoryName   = n.Repository != null ? n.Repository.Name : null,
                n.CreatorId,
                CreatorName      = n.Creator.Name + " " + n.Creator.Surname,
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt        = n.Created,
                LikeCount        = n.Likes.Count(),
                ViewCount        = n.Views.Count(),
                CommentCount     = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe      = n.Likes.Any(l => l.UserId == userId),
                IsPaid = _db.ResourcePricings.Any(p =>
                    p.ResourceType == PaidResourceType.Note &&
                    p.ResourceId == n.Id &&
                    p.IsActive),
                HasAccess = _db.PaidResourceAccesses.Any(a =>
                    a.UserId == userId &&
                    a.ResourceType == PaidResourceType.Note &&
                    a.ResourceId == n.Id &&
                    a.Status != PaidAccessStatus.Refunded),
                Pricing = _db.ResourcePricings
                    .Where(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive)
                    .Select(p => new ResourcePricingDto
                    {
                        Id           = p.Id,
                        ResourceType = p.ResourceType,
                        ResourceId   = p.ResourceId,
                        UnitAmount   = p.UnitAmount,
                        Currency     = p.Currency,
                        IsActive     = p.IsActive
                    })
                    .FirstOrDefault()
            })
            .ToListAsync();

        // ID sırasını koru (skor sırası)
        var detailMap = noteDetails.ToDictionary(n => n.Id);

        // Creator username'leri toplu çek
        var creatorIds  = noteDetails.Select(n => n.CreatorId).Distinct().ToList();
        var usernameMap = await (
            from appUser in _db.AppUsers
            join identity in _db.Users on appUser.IdentityId equals identity.Id
            where creatorIds.Contains(appUser.Id)
            select new { appUser.Id, identity.UserName }
        ).ToDictionaryAsync(x => x.Id, x => x.UserName);

        // Skor sırasına göre DTO'ya dönüştür
        var items = pagedIds
            .Where(id => detailMap.ContainsKey(id))
            .Select(id =>
            {
                var n = detailMap[id];
                return new FeedNoteDto
                {
                    Id               = n.Id,
                    Title            = n.Title,
                    Description      = n.Description,
                    FileUrl          = n.FileUrl,
                    FileType         = n.FileType,
                    Visibility       = n.Visibility.ToString(),
                    RepositoryId     = n.RepositoryId,
                    RepositoryName   = n.RepositoryName,
                    CreatorId        = n.CreatorId,
                    CreatorName      = n.CreatorName?.Trim(),
                    CreatorUsername  = usernameMap.TryGetValue(n.CreatorId, out var uname) ? uname : null,
                    CreatorAvatarUrl = n.CreatorAvatarUrl,
                    CreatedAt        = n.CreatedAt,
                    LikeCount        = n.LikeCount,
                    ViewCount        = n.ViewCount,
                    CommentCount     = n.CommentCount,
                    IsLikedByMe      = n.IsLikedByMe,
                    IsPaid           = n.IsPaid,
                    HasAccess        = !n.IsPaid || n.HasAccess,
                    Pricing          = n.IsPaid ? n.Pricing : null,
                };
            })
            .ToList();

        // For You postları: üye olunan topluluklar + takip edilen kullanıcılar
        var forYouFollowingIds = await _db.Follows
            .Where(f => f.FollowerId == userId && f.Status == FollowStatus.Following)
            .Select(f => f.FollowingId)
            .ToListAsync();

        var forYouCommunityIds = await _db.CommunityMembers
            .Where(cm => cm.UserId == userId && !cm.IsBanned)
            .Select(cm => cm.CommunityId)
            .ToListAsync();

        List<FeedPostDto> posts;
        if (forYouFollowingIds.Count > 0 || forYouCommunityIds.Count > 0)
        {
            var postQuery = _db.Posts
                .Where(p => p.DeletedAt == null && (
                    forYouFollowingIds.Contains(p.UserId) ||
                    (p.CommunityId.HasValue && forYouCommunityIds.Contains(p.CommunityId.Value))
                ))
                .OrderByDescending(p => p.LikeCount * 2 + p.ViewCount)
                .ThenByDescending(p => p.Created)
                .Skip((page - 1) * pageSize)
                .Take(pageSize);

            posts = await FetchPostDtosAsync(postQuery, userId);
        }
        else
        {
            // Fallback: son 30 günün popüler postları
            var fallbackCutoff = DateTime.UtcNow.AddDays(-30);
            var fallbackPostQuery = _db.Posts
                .Where(p => p.DeletedAt == null && p.Created >= fallbackCutoff)
                .OrderByDescending(p => p.LikeCount * 2 + p.ViewCount)
                .ThenByDescending(p => p.Created)
                .Skip((page - 1) * pageSize)
                .Take(pageSize);

            posts = await FetchPostDtosAsync(fallbackPostQuery, userId);
        }

        return new Response<TrendingFeedResponseDto>(new TrendingFeedResponseDto
        {
            Items      = items,
            Posts      = posts,
            TotalCount = totalCount,
            Page       = page,
            PageSize   = pageSize
        });
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  COMMUNITY FEED
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<TrendingFeedResponseDto>> GetCommunityFeedAsync(
        int page = 1,
        int pageSize = 20)
    {
        pageSize = Math.Clamp(pageSize, 1, 50);
        page = Math.Max(page, 1);

        var userId = _userContext.UserId;

        var communityIds = await _db.CommunityMembers
            .Where(cm => cm.UserId == userId && !cm.IsBanned)
            .Select(cm => cm.CommunityId)
            .ToListAsync();

        if (communityIds.Count == 0)
        {
            return new Response<TrendingFeedResponseDto>(new TrendingFeedResponseDto
            {
                Page = page, PageSize = pageSize
            });
        }

        // Topluluk repolarındaki notlar
        var communityRepoIds = await _db.Repositories
            .Where(r => r.CommunityId != null && communityIds.Contains(r.CommunityId.Value) && r.DeletedAt == null)
            .Select(r => r.Id)
            .ToListAsync();

        var noteBaseQuery = _db.Notes
            .Where(n =>
                n.DeletedAt == null &&
                n.Visibility == VisibilityType.Public &&
                n.RepositoryId != null &&
                communityRepoIds.Contains(n.RepositoryId.Value));

        var totalCount = await noteBaseQuery.CountAsync();

        var rawNotes = await noteBaseQuery
            .OrderByDescending(n => n.Created)
            .ThenByDescending(n => n.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(n => new
            {
                n.Id,
                n.Title,
                n.Description,
                n.FileUrl,
                n.FileType,
                n.Visibility,
                n.RepositoryId,
                RepositoryName   = n.Repository != null ? n.Repository.Name : null,
                n.CreatorId,
                CreatorName      = n.Creator.Name + " " + n.Creator.Surname,
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt        = n.Created,
                LikeCount        = n.Likes.Count(),
                ViewCount        = n.Views.Count(),
                CommentCount     = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe      = n.Likes.Any(l => l.UserId == userId),
                IsPaid = _db.ResourcePricings.Any(p =>
                    p.ResourceType == PaidResourceType.Note &&
                    p.ResourceId == n.Id &&
                    p.IsActive),
                HasAccess = _db.PaidResourceAccesses.Any(a =>
                    a.UserId == userId &&
                    a.ResourceType == PaidResourceType.Note &&
                    a.ResourceId == n.Id &&
                    a.Status != PaidAccessStatus.Refunded),
                Pricing = _db.ResourcePricings
                    .Where(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive)
                    .Select(p => new ResourcePricingDto
                    {
                        Id           = p.Id,
                        ResourceType = p.ResourceType,
                        ResourceId   = p.ResourceId,
                        UnitAmount   = p.UnitAmount,
                        Currency     = p.Currency,
                        IsActive     = p.IsActive
                    })
                    .FirstOrDefault()
            })
            .ToListAsync();

        var creatorIds  = rawNotes.Select(n => n.CreatorId).Distinct().ToList();
        var usernameMap = await (
            from appUser in _db.AppUsers
            join identity in _db.Users on appUser.IdentityId equals identity.Id
            where creatorIds.Contains(appUser.Id)
            select new { appUser.Id, identity.UserName }
        ).ToDictionaryAsync(x => x.Id, x => x.UserName);

        var items = rawNotes.Select(n => new FeedNoteDto
        {
            Id               = n.Id,
            Title            = n.Title,
            Description      = n.Description,
            FileUrl          = n.FileUrl,
            FileType         = n.FileType,
            Visibility       = n.Visibility.ToString(),
            RepositoryId     = n.RepositoryId,
            RepositoryName   = n.RepositoryName,
            CreatorId        = n.CreatorId,
            CreatorName      = n.CreatorName?.Trim(),
            CreatorUsername  = usernameMap.TryGetValue(n.CreatorId, out var uname) ? uname : null,
            CreatorAvatarUrl = n.CreatorAvatarUrl,
            CreatedAt        = n.CreatedAt,
            LikeCount        = n.LikeCount,
            ViewCount        = n.ViewCount,
            CommentCount     = n.CommentCount,
            IsLikedByMe      = n.IsLikedByMe,
            IsPaid           = n.IsPaid,
            HasAccess        = !n.IsPaid || n.HasAccess,
            Pricing          = n.IsPaid ? n.Pricing : null,
        }).ToList();

        // Topluluk postları
        var postsQuery = _db.Posts
            .Where(p => p.CommunityId.HasValue && communityIds.Contains(p.CommunityId.Value) && p.DeletedAt == null)
            .OrderByDescending(p => p.Created)
            .ThenByDescending(p => p.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize);

        var posts = await FetchPostDtosAsync(postsQuery, userId);

        return new Response<TrendingFeedResponseDto>(new TrendingFeedResponseDto
        {
            Items      = items,
            Posts      = posts,
            TotalCount = totalCount,
            Page       = page,
            PageSize   = pageSize
        });
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  CURSOR HELPERS
    // ─────────────────────────────────────────────────────────────────────────


    // ─────────────────────────────────────────────────────────────────────────
    //  POST HELPER
    // ─────────────────────────────────────────────────────────────────────────

    private async Task<List<FeedPostDto>> FetchPostDtosAsync(IQueryable<Post> query, Guid userId)
    {
        var rawPosts = await query
            .Select(p => new
            {
                p.Id,
                p.Title,
                p.Content,
                p.ImageUrl,
                PostType         = (int)p.PostType,
                p.IsPinned,
                CreatedAt        = p.Created,
                p.LikeCount,
                p.CommentCount,
                p.ViewCount,
                IsLikedByMe      = _db.PostLikes.Any(l => l.PostId == p.Id && l.UserId == userId),
                AuthorId         = p.UserId,
                AuthorName       = p.User.Name + " " + p.User.Surname,
                AuthorAvatarUrl  = p.User.Profile != null ? p.User.Profile.AvatarUrl : null,
                p.CommunityId,
                CommunityName    = p.Community != null ? p.Community.Name : null,
                p.LinkedNoteId,
                LinkedNoteTitle  = p.LinkedNote != null ? p.LinkedNote.Title : null,
            })
            .ToListAsync();

        if (rawPosts.Count == 0) return new List<FeedPostDto>();

        var authorIds   = rawPosts.Select(p => p.AuthorId).Distinct().ToList();
        var usernameMap = await (
            from appUser in _db.AppUsers
            join identity in _db.Users on appUser.IdentityId equals identity.Id
            where authorIds.Contains(appUser.Id)
            select new { appUser.Id, identity.UserName }
        ).ToDictionaryAsync(x => x.Id, x => x.UserName);

        return rawPosts.Select(p => new FeedPostDto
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
            AuthorId        = p.AuthorId,
            AuthorName      = p.AuthorName?.Trim(),
            AuthorUsername  = usernameMap.TryGetValue(p.AuthorId, out var uname) ? uname : null,
            AuthorAvatarUrl = p.AuthorAvatarUrl,
            CommunityId     = p.CommunityId,
            CommunityName   = p.CommunityName,
            LinkedNoteId    = p.LinkedNoteId,
            LinkedNoteTitle = p.LinkedNoteTitle,
        }).ToList();
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  CURSOR HELPERS
    // ─────────────────────────────────────────────────────────────────────────

    /// <summary>
    /// Cursor formatı: Base64( "yyyy-MM-ddTHH:mm:ss.fffffffZ|guid|postPage" )
    /// </summary>
    private static string BuildCursor(DateTime createdAt, Guid id, int postPage)
    {
        var raw = $"{createdAt.ToUniversalTime():O}|{id}|{postPage}";
        return Convert.ToBase64String(Encoding.UTF8.GetBytes(raw));
    }

    private static (DateTime? createdAt, Guid? id, int postPage) ParseCursor(string? cursor)
    {
        if (string.IsNullOrWhiteSpace(cursor))
            return (null, null, 1);

        try
        {
            var raw   = Encoding.UTF8.GetString(Convert.FromBase64String(cursor));
            var parts = raw.Split('|');
            if (parts.Length < 2) return (null, null, 1);

            if (!DateTime.TryParse(parts[0], null,
                    System.Globalization.DateTimeStyles.RoundtripKind, out var dt))
                return (null, null, 1);

            if (!Guid.TryParse(parts[1], out var guid))
                return (null, null, 1);

            var postPage = 1;
            if (parts.Length >= 3) int.TryParse(parts[2], out postPage);

            return (dt, guid, Math.Max(postPage, 1));
        }
        catch
        {
            return (null, null, 1);
        }
    }
}
