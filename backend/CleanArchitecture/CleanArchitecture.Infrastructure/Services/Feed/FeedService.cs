#nullable enable
using System;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Collections.Generic;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Feed;
using CleanArchitecture.Core.DTOs.Payment;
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
        (DateTime? afterCreatedAt, Guid? afterId) = ParseCursor(cursor);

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

        // 7. NextCursor oluştur (son elemanın createdAt + id'si)
        string? nextCursor = null;
        if (hasMore && pageItemCount > 0)
        {
            var last = pageItems[^1];
            nextCursor = BuildCursor(last.CreatedAt, last.Id);
        }

        return new Response<FeedResponseDto>(new FeedResponseDto
        {
            Items = items,
            NextCursor = nextCursor
        });
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  TRENDING FEED
    // ─────────────────────────────────────────────────────────────────────────

    public async Task<Response<TrendingFeedResponseDto>> GetTrendingFeedAsync(
        FeedSortBy sortBy = FeedSortBy.Trending,
        int? withinDays = 7,
        int page = 1,
        int pageSize = 20)
    {
        pageSize = Math.Clamp(pageSize, 1, 50);
        if (withinDays.HasValue)
            withinDays = Math.Clamp(withinDays.Value, 1, 3650);
        page = Math.Max(page, 1);

        var userId = _userContext.UserId;

        // Sadece herkese açık, silinmemiş notlar
        var baseQuery = _db.Notes
            .Where(n =>
                n.DeletedAt == null &&
                n.Visibility == VisibilityType.Public);

        // Zaman penceresi — null ise tüm zamanlar
        if (withinDays.HasValue)
        {
            var cutoff = DateTime.UtcNow.AddDays(-withinDays.Value);
            baseQuery = baseQuery.Where(n => n.Created >= cutoff);
        }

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

        return new Response<TrendingFeedResponseDto>(new TrendingFeedResponseDto
        {
            Items      = items,
            TotalCount = totalCount,
            Page       = page,
            PageSize   = pageSize
        });
    }

    // ─────────────────────────────────────────────────────────────────────────
    //  CURSOR HELPERS
    // ─────────────────────────────────────────────────────────────────────────

    /// <summary>
    /// Cursor formatı: Base64( "yyyy-MM-ddTHH:mm:ss.fffffffZ|guid" )
    /// </summary>
    private static string BuildCursor(DateTime createdAt, Guid id)
    {
        var raw = $"{createdAt.ToUniversalTime():O}|{id}";
        return Convert.ToBase64String(Encoding.UTF8.GetBytes(raw));
    }

    private static (DateTime? createdAt, Guid? id) ParseCursor(string? cursor)
    {
        if (string.IsNullOrWhiteSpace(cursor))
            return (null, null);

        try
        {
            var raw = Encoding.UTF8.GetString(Convert.FromBase64String(cursor));
            var parts = raw.Split('|');
            if (parts.Length != 2)
                return (null, null);

            if (!DateTime.TryParse(parts[0], null,
                    System.Globalization.DateTimeStyles.RoundtripKind, out var dt))
                return (null, null);

            if (!Guid.TryParse(parts[1], out var guid))
                return (null, null);

            return (dt, guid);
        }
        catch
        {
            return (null, null);
        }
    }
}
