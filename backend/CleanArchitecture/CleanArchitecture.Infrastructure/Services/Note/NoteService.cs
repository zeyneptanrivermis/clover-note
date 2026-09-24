using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.IO;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Notes;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Entities.Interactions;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using System.Linq;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Payment;
namespace CleanArchitecture.Infrastructure.Services;

public class NoteService : INoteService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IBlobService _blobService;
    private readonly IUserContext _userContext;
    private readonly INotificationService _notificationService;
    private readonly IPaidAccessService _paidAccessService;

    public NoteService(
        ApplicationDbContext dbContext,
        IBlobService blobService,
        IUserContext userContext,
        INotificationService notificationService,
        IPaidAccessService paidAccessService)
    {
        _dbContext = dbContext;
        _blobService = blobService;
        _userContext = userContext;
        _notificationService = notificationService;
        _paidAccessService = paidAccessService;
    }

    public async Task<Response<NoteCreateResultDto>> CreateNoteAsync(CreateNoteDto dto)
    {
        var userId = _userContext.UserId;

        // P0-6: Dosya tipi ve boyut validasyonu — upload'dan önce
        if (dto.File == null || dto.File.Length == 0)
            return new Response<NoteCreateResultDto>("Dosya boş olamaz.");
        if (dto.File.Length > 50 * 1024 * 1024)
            return new Response<NoteCreateResultDto>("Dosya 50 MB sınırını aşıyor.");
        var allowedTypes = new[] { "application/pdf", "image/jpeg", "image/png", "image/webp" };
        if (!allowedTypes.Contains(dto.File.ContentType))
            return new Response<NoteCreateResultDto>($"'{dto.File.ContentType}' dosya tipi desteklenmiyor. İzin verilenler: PDF, JPEG, PNG, WebP.");

        // P0-5: Repository kontrolü upload'dan ÖNCE yapılıyor
        if (dto.RepositoryId.HasValue)
        {
            var member = await _dbContext.RepositoryMembers
                .FirstOrDefaultAsync(m => m.RepositoryId == dto.RepositoryId.Value
                                    && m.UserId == userId);

            if (member == null)
                return new Response<NoteCreateResultDto>("Bu repoya erişiminiz yok.");

            if (member.Role.Equals(CommunityMemberRole.Member))
                return new Response<NoteCreateResultDto>("Not eklemek için yetkiniz yok. En az Contributor rolü gereklidir.");
        }

        // 🔹 1. Tüm kontroller geçtikten sonra dosyayı yükle
        var noteId = Guid.NewGuid();
        var extension = Path.GetExtension(dto.File.FileName);
        var blobName = $"{userId}/{noteId}{extension}";

        var fileUrl = await _blobService.UploadAsync("notes", dto.File, blobName);

        // 🔹 2. Note oluştur
        var note = new CleanArchitecture.Core.Entities.Notes.Note
        {
            Id = noteId,
            RepositoryId = dto.RepositoryId,
            CreatorId = userId,
            Title = dto.Title,
            Description = dto.Description,
            FileUrl = fileUrl,
            FileType = dto.File.ContentType,
            Visibility = dto.Visibility
        };

        // 🔹 3. Version oluştur
        var version = new NoteVersion
        {
            Id = Guid.NewGuid(),
            NoteId = note.Id,
            CreatorId = userId,
            VersionNumber = 1,
            FileUrl = fileUrl,
            Created = DateTime.UtcNow
        };

        note.Versions.Add(version);

        // 🔹 4. Tag ekle
        if (dto.TagIds != null && dto.TagIds.Any())
        {
            var validTagIds = await _dbContext.Tags
                .Where(t => dto.TagIds.Contains(t.Id))
                .Select(t => t.Id)
                .ToListAsync();

            note.Tags = validTagIds.Select(tagId => new NoteTag
            {
                NoteId = note.Id,
                TagId = tagId
            }).ToList();
        }

        // 🔹 5. Kaydet
        _dbContext.Notes.Add(note);
        await _dbContext.SaveChangesAsync();

        // 🔹 6. Ücretli not ise fiyatlandırma ayarla
        if (dto.IsPaid && dto.Price.HasValue && dto.Price.Value > 0)
        {
            await _paidAccessService.SetPricingAsync(new CreatePricingDto
            {
                ResourceType = PaidResourceType.Note,
                ResourceId = note.Id,
                UnitAmount = (long)(dto.Price.Value * 100),
                Currency = "try"
            });
        }

        // 🔹 7. Minimal response dön
        var result = new NoteCreateResultDto
        {
            Id = note.Id,
            Title = note.Title,
            FileUrl = note.FileUrl
        };

        return new Response<NoteCreateResultDto>(result);
    }

    public async Task<Response<List<NoteListDto>>> GetMyNotesAsync(Guid? repositoryId = null)
    {
        var userId = _userContext.UserId;

        var query = _dbContext.Notes
            .Where(n => n.CreatorId == userId && n.DeletedAt == null);

        if (repositoryId.HasValue)
        {
            query = query.Where(n => n.RepositoryId == repositoryId.Value);
        }

        var notes = await query
            .Include(n => n.Repository)
            .Include(n => n.Creator)
                .ThenInclude(u => u.Profile)
            .OrderByDescending(n => n.Created)
            .Select(n => new NoteListDto
            {
                Id = n.Id,
                Title = n.Title,
                Description = n.Description,
                FileUrl = n.FileUrl,
                FileType = n.FileType,
                Visibility = n.Visibility.ToString(),
                RepositoryId = n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                CreatorId = n.CreatorId,
                CreatorName = $"{n.Creator.Name} {n.Creator.Surname}".Trim(),
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt = n.Created,
                LikeCount = n.Likes.Count,
                ViewCount = n.ViewCount,
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = n.Likes.Any(l => l.UserId == userId),
                IsPaid = _dbContext.ResourcePricings.Any(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive),
                HasAccess = true, // Kendi notu olduğu için her zaman erişimi var
            })
            .ToListAsync();

        return new Response<List<NoteListDto>>(notes);
    }

    public async Task<Response<NoteCreateResultDto>> UpdateNoteAsync(Guid noteId, UpdateNoteDto dto)
    {
        var userId = _userContext.UserId;

        // 🔹 1. Note'u bul, tagler ve versionlar ile birlikte
        var note = await _dbContext.Notes
            .Include(n => n.Tags)
            .Include(n => n.Versions)
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<NoteCreateResultDto>("Note not found");

        if (note.CreatorId != userId)
            return new Response<NoteCreateResultDto>("Unauthorized");

        bool isUpdated = false;

        // 🔹 2. Title ve Visibility güncelle
        if (!string.IsNullOrEmpty(dto.Title) && note.Title != dto.Title)
        {
            note.Title = dto.Title;
            isUpdated = true;
        }

        if (dto.Description != null && note.Description != dto.Description)
        {
            note.Description = dto.Description;
            isUpdated = true;
        }

        if (dto.Visibility.HasValue && note.Visibility != dto.Visibility.Value)
        {
            note.Visibility = dto.Visibility.Value;
            isUpdated = true;
        }

        if (dto.RepositoryId.HasValue && note.RepositoryId != dto.RepositoryId.Value)
        {
            note.RepositoryId = dto.RepositoryId.Value;
            isUpdated = true;
        }

        // 🔹 3. Tag güncelleme
        if (dto.TagIds != null)
        {
            var existingTagIds = note.Tags.Select(t => t.TagId).ToList();
            var tagsToRemove = note.Tags.Where(t => !dto.TagIds.Contains(t.TagId)).ToList();
            var tagsToAdd = dto.TagIds.Where(id => !existingTagIds.Contains(id)).ToList();

            if (tagsToRemove.Any())
            {
                _dbContext.RemoveRange(tagsToRemove);
                isUpdated = true;
            }

            if (tagsToAdd.Any())
            {
                var validTagIds = await _dbContext.Tags
                    .Where(t => tagsToAdd.Contains(t.Id))
                    .Select(t => t.Id)
                    .ToListAsync();

                foreach (var tagId in validTagIds)
                {
                    note.Tags.Add(new NoteTag
                    {
                        NoteId = note.Id,
                        TagId = tagId
                    });
                }
                if (validTagIds.Any()) isUpdated = true;
            }
        }

        // 🔹 4. File upload ve yeni version oluştur
        if (dto.File != null)
        {
            var extension = Path.GetExtension(dto.File.FileName);
            var blobName = $"{userId}/{note.Id}_{DateTime.UtcNow.Ticks}{extension}";

            var fileUrl = await _blobService.UploadAsync("notes", dto.File, blobName);

            note.FileUrl = fileUrl;
            note.FileType = dto.File.ContentType;

            var maxVersion = note.Versions.Any() ? note.Versions.Max(v => v.VersionNumber) : 0;

            var version = new NoteVersion
            {
                Id = Guid.NewGuid(),
                NoteId = note.Id,
                CreatorId = userId,
                VersionNumber = maxVersion + 1,
                FileUrl = fileUrl,
                Created = DateTime.UtcNow
            };

            note.Versions.Add(version);
            isUpdated = true;
        }

        // 🔹 5. Kaydet
        if (isUpdated)
        {
            _dbContext.Notes.Update(note);
            await _dbContext.SaveChangesAsync();
        }

        // 🔹 6. Ücretli not güncelleme
        if (dto.IsPaid.HasValue && dto.Price.HasValue)
        {
            if (dto.IsPaid.Value && dto.Price.Value > 0)
            {
                await _paidAccessService.SetPricingAsync(new CreatePricingDto
                {
                    ResourceType = PaidResourceType.Note,
                    ResourceId = note.Id,
                    UnitAmount = (long)(dto.Price.Value * 100),
                    Currency = "try"
                });
            }
            else
            {
                await _paidAccessService.DeactivatePricingAsync(PaidResourceType.Note, note.Id);
            }
        }

        // 🔹 7. Minimal response dön
        var result = new NoteCreateResultDto
        {
            Id = note.Id,
            Title = note.Title,
            FileUrl = note.FileUrl
        };

        return new Response<NoteCreateResultDto>(result);
    }

    public async Task<Response<NoteListDto>> OpenNoteByIdAsync(Guid noteId)
    {
        var userId = _userContext.UserId;

        // 🔹 1. Note çek
        var note = await _dbContext.Notes
            .Include(n => n.Repository)
            .Include(n => n.Creator)
                .ThenInclude(u => u.Profile)
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<NoteListDto>("Note not found");

        // 🔐 Repository Authorization
        if (note.RepositoryId.HasValue)
        {
            // Repository bilgisini garanti et
            if (note.Repository == null)
            {
                note.Repository = await _dbContext.Repositories
                    .AsNoTracking()
                    .FirstOrDefaultAsync(r => r.Id == note.RepositoryId.Value);
            }
            
            // Repository silinmiş veya bulunamıyorsa
            if (note.Repository == null)
                return new Response<NoteListDto>("Repository not found or deleted.");
            
            // Public değilse member kontrolü
            if (note.Repository.Visibility != VisibilityType.Public)
            {
                var isMember = await _dbContext.RepositoryMembers
                    .AnyAsync(m => m.RepositoryId == note.RepositoryId.Value && m.UserId == userId);
                
                if (!isMember)
                    return new Response<NoteListDto>("Unauthorized: You are not a member of this repository.");
            }
        }

        // 🔐 Authorization
        if (note.Visibility == CleanArchitecture.Core.Enums.VisibilityType.Private)
        {
            if (note.CreatorId != userId)
                return new Response<NoteListDto>("Unauthorized");
        }
        else if (note.Visibility == CleanArchitecture.Core.Enums.VisibilityType.Shared)
        {
            if (note.CreatorId != userId)
            {
                var hasAccess = await _dbContext.NotePermissions.AnyAsync(np => np.NoteId == noteId && np.InvitedUserId == userId);
                if (!hasAccess)
                    return new Response<NoteListDto>("Unauthorized");
            }
        }
        else if (note.Visibility == CleanArchitecture.Core.Enums.VisibilityType.FollowersOnly)
        {
            if (note.CreatorId != userId)
            {
                var isFollowing = await _dbContext.Follows.AnyAsync(f => f.FollowerId == userId && f.FollowingId == note.CreatorId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);
                if (!isFollowing)
                    return new Response<NoteListDto>("Unauthorized");
            }
        }
        // Public - everyone has access
        
        // 🔐 Ödeme Kontrolü (Paywall)
        var hasAccess_Paid = await _paidAccessService.HasAccessAsync(PaidResourceType.Note, noteId, userId);
        
        // Fiyat Bilgisini Çek (Frontend'de "Satın Al" butonu göstermek için lazım)
        var pricingResponse = await _paidAccessService.GetPricingAsync(PaidResourceType.Note, noteId);
        var pricing = pricingResponse.Data;

        // 🔹 2. Azure file list (Sadece erişimi varsa veya sahibi ise)
        var prefix = $"{note.CreatorId}/{note.Id}/";
        var files = new List<string>();

        if (hasAccess_Paid) 
        {
            files = await _blobService.GetBlobsAsync("notes", prefix);
            
            // 🔹 3. fallback (eski sistem)
            if (!files.Any() && !string.IsNullOrEmpty(note.FileUrl))
            {
                files.Add(note.FileUrl);
            }
        }

        // 🔹 4. DTO hazırlığı
        string fileUrl_Result = "";
        if (hasAccess_Paid && !string.IsNullOrEmpty(note.FileUrl))
        {
            fileUrl_Result = note.FileUrl;
            try
            {
                var uri = new Uri(fileUrl_Result);
                var notesIdx = uri.AbsolutePath.IndexOf("/notes/");
                var blobName = notesIdx >= 0
                    ? uri.AbsolutePath.Substring(notesIdx + 7)
                    : uri.AbsolutePath.TrimStart('/');
                
                var sasUrl = await _blobService.GenerateSasUrlAsync("notes", blobName, TimeSpan.FromMinutes(15));
                if (!string.IsNullOrEmpty(sasUrl))
                {
                    fileUrl_Result = sasUrl;
                }
            }
            catch { /* SAS hatası */ }
        }

        // 🔹 4. Performanlı istatistik çekimi (Subquery)
        var stats = await _dbContext.Notes
            .Where(n => n.Id == noteId)
            .Select(n => new {
                LikeCount = n.Likes.Count,
                ViewCount = n.ViewCount,
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = n.Likes.Any(l => l.UserId == userId)
            })
            .FirstOrDefaultAsync();

        var dto = new NoteListDto
        {
            Id = note.Id,
            Title = note.Title,
            Description = note.Description,
            FileUrl = fileUrl_Result, // Yetki yoksa boş döner
            FileType = note.FileType,
            Visibility = note.Visibility.ToString(),
            RepositoryId = note.RepositoryId,
            RepositoryName = note.Repository?.Name,
            CreatorId = note.CreatorId,
            CreatorName = $"{note.Creator.Name} {note.Creator.Surname}".Trim(),
            CreatorAvatarUrl = note.Creator.Profile?.AvatarUrl,
            CreatedAt = note.Created,
            Tags = new List<string>(),
            LikeCount = stats?.LikeCount ?? 0,
            ViewCount = stats?.ViewCount ?? 0,
            CommentCount = stats?.CommentCount ?? 0,
            IsLikedByMe = stats?.IsLikedByMe ?? false,
            
            // ── Paywall DTO Alanları ──
            IsPaid = pricing != null,
            HasAccess = hasAccess_Paid,
            Pricing = pricing
        };

        return new Response<NoteListDto>(dto);
    }

    public async Task<Response<bool>> DeleteNoteAsync(Guid noteId)
    {
        var userId = _userContext.UserId;

        // 🔹 1. Notu bul (soft delete filter bypass'ı gerekmez, silinmemiş olanı buluyoruz zaten)
        var note = await _dbContext.Notes
            .AsTracking()
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<bool>("Note not found");

        // 🔐 Sadece sahibi silebilir
        if (note.CreatorId != userId)
            return new Response<bool>("Unauthorized");

        // 🔒 Community içinde paylaşılmış mı? (herhangi bir Post'a LinkedNoteId olarak bağlıysa)
        var isLinkedToCommunity = await _dbContext.Posts
            .AnyAsync(p => p.LinkedNoteId == noteId && p.DeletedAt == null);

        if (isLinkedToCommunity)
            return new Response<bool>(
                "Bu not bir community içinde paylaşılmış. " +
                "Community silinmeden notu silemezsiniz.");

        // ✅ Güvenli — soft delete uygula
        note.DeletedAt = DateTime.UtcNow;

        _dbContext.Notes.Update(note);
        await _dbContext.SaveChangesAsync();

        return new Response<bool>(true, "Not başarıyla silindi.");
    }

    public async Task<Response<bool>> ShareNoteAsync(Guid noteId, ShareNoteDto dto)
    {
        var userId = _userContext.UserId;

        var note = await _dbContext.Notes
            .Include(n => n.Permissions)
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null)
            return new Response<bool>("Note not found");

        if (note.CreatorId != userId)
            return new Response<bool>("Unauthorized");

        if (note.Visibility != CleanArchitecture.Core.Enums.VisibilityType.Shared)
        {
            return new Response<bool>("Note must be \"Shared\" to invite people");
        }

        var currentPermissions = note.Permissions.ToList();
        
        // Remove permissions that are not in dto.UserIds anymore
        var toRemove = currentPermissions.Where(p => !dto.UserIds.Contains(p.InvitedUserId)).ToList();
        if (toRemove.Any())
        {
            _dbContext.NotePermissions.RemoveRange(toRemove);
        }

        // Add new permissions
        var existingUserIds = currentPermissions.Select(p => p.InvitedUserId).ToList();
        var toAdd = dto.UserIds.Where(id => !existingUserIds.Contains(id)).ToList();
        
        if (toAdd.Any())
        {
            var validUserIds = await _dbContext.AppUsers
                .Where(u => toAdd.Contains(u.Id) && u.IsActive && u.DeletedAt == null)
                .Select(u => u.Id)
                .ToListAsync();

            foreach (var uid in validUserIds)
            {
                _dbContext.NotePermissions.Add(new NotePermission
                {
                    NoteId = noteId,
                    InvitedUserId = uid,
                    InvitedByUserId = userId
                });

                // Bildirim gönder
                await _notificationService.CreateNotificationAsync(
                    userId: uid,
                    actorId: userId,
                    type: "NoteShared",
                    title: "Bir not sizinle paylaşıldı",
                    message: $"{note.Title} isimli not sizinle paylaşıldı. Bir göz atın!",
                    referenceType: "Note",
                    referenceId: noteId
                );
            }
        }

        await _dbContext.SaveChangesAsync();

        return new Response<bool>(true, "Note shared successfully");
    }

    public async Task<Response<bool>> ToggleLikeAsync(Guid noteId)
    {
        var userId = _userContext.UserId;

        // Note çek (CreatorId ve Title lazım bildirim için)
        var note = await _dbContext.Notes
            .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

        if (note == null) return new Response<bool>("Note not found");

        var existingLike = await _dbContext.NoteLikes
            .FirstOrDefaultAsync(l => l.NoteId == noteId && l.UserId == userId);

        bool isLiked;
        if (existingLike != null)
        {
            _dbContext.NoteLikes.Remove(existingLike);
            isLiked = false;
        }
        else
        {
            await _dbContext.NoteLikes.AddAsync(new NoteLike
            {
                NoteId = noteId,
                UserId = userId,
                CreatedAt = DateTime.UtcNow
            });
            isLiked = true;

            // Bildirim gönder (Kendi notunu beğenmediyse)
            if (note.CreatorId != userId)
            {
                var currentUser = await _dbContext.AppUsers.FindAsync(userId);
                var actorName = currentUser != null ? $"{currentUser.Name} {currentUser.Surname}" : "Bir kullanıcı";

                await _notificationService.CreateNotificationAsync(
                    userId: note.CreatorId,
                    actorId: userId,
                    type: "NoteLiked",
                    title: "Notun Beğenildi!",
                    message: $"{actorName}, \"{note.Title}\" isimli notunu beğendi.",
                    referenceType: "Note",
                    referenceId: noteId
                );
            }
        }

        await _dbContext.SaveChangesAsync();

        return new Response<bool>(isLiked, isLiked ? "Not beğenildi." : "Beğeni kaldırıldı.");
    }

    public async Task<Response<bool>> RecordViewAsync(Guid noteId)
    {
        var userId = _userContext.UserId;
        var today = DateTime.UtcNow.Date;

        // P0-8: Aynı kullanıcı bugün bu notu zaten gördüyse tekrar sayma
        var alreadyViewedToday = await _dbContext.NoteViews
            .AnyAsync(v => v.NoteId == noteId && v.UserId == userId && v.ViewedAt.Date == today);

        if (!alreadyViewedToday)
        {
            await _dbContext.NoteViews.AddAsync(new NoteView
            {
                Id = Guid.NewGuid(),
                NoteId = noteId,
                UserId = userId,
                ViewedAt = DateTime.UtcNow
            });

            // ViewCount artırımı
            var note = await _dbContext.Notes.AsTracking().FirstOrDefaultAsync(n => n.Id == noteId);
            if (note != null) note.ViewCount++;

            await _dbContext.SaveChangesAsync();
        }

        return new Response<bool>(true, "Görüntülenme kaydedildi.");
    }

    public async Task<Response<List<NoteListDto>>> GetUserNotesAsync(Guid targetUserId)
    {
        var currentUserId = _userContext.UserId;

        // Shared note ID'leri
        var sharedNoteIds = await _dbContext.NotePermissions
            .Where(np => np.InvitedUserId == currentUserId)
            .Select(np => np.NoteId)
            .ToListAsync();

        // Following kontrolü
        var isFollowing = await _dbContext.Follows
            .AnyAsync(f => f.FollowerId == currentUserId
                        && f.FollowingId == targetUserId
                        && f.Status == FollowStatus.Following);

        // 🔥 Performans: Erişilebilir repository ID'leri önceden çek
        var accessibleRepositoryIds = await _dbContext.RepositoryMembers
            .Where(m => m.UserId == currentUserId)
            .Select(m => m.RepositoryId)
            .ToListAsync();

        var notes = await _dbContext.Notes
            .Where(n => n.CreatorId == targetUserId && n.DeletedAt == null)
            .Where(n =>
                // Note visibility kontrolü
                (n.Visibility == VisibilityType.Public ||
                n.CreatorId == currentUserId ||
                (n.Visibility == VisibilityType.FollowersOnly && isFollowing) ||
                (n.Visibility == VisibilityType.Shared && sharedNoteIds.Contains(n.Id)))
                &&
                // Repository visibility kontrolü
                (n.RepositoryId == null || // Repository yok
                n.Repository.Visibility == VisibilityType.Public || // Public repo
                accessibleRepositoryIds.Contains(n.RepositoryId.Value)) // Member olduğu repo
            )
            .Include(n => n.Repository)
            .Include(n => n.Creator)
                .ThenInclude(u => u.Profile)
            .OrderByDescending(n => n.Created)
            .Select(n => new NoteListDto
            {
                Id = n.Id,
                Title = n.Title,
                Description = n.Description,
                FileUrl = n.FileUrl,
                FileType = n.FileType,
                Visibility = n.Visibility.ToString(),
                RepositoryId = n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                CreatorId = n.CreatorId,
                CreatorName = $"{n.Creator.Name} {n.Creator.Surname}".Trim(),
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt = n.Created,
                Tags = new List<string>(),
                LikeCount = n.Likes.Count,
                ViewCount = n.ViewCount,
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = n.Likes.Any(l => l.UserId == currentUserId),
                IsPaid = _dbContext.ResourcePricings.Any(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive),
                HasAccess = n.CreatorId == currentUserId || _dbContext.PaidResourceAccesses.Any(a => a.UserId == currentUserId && a.ResourceType == PaidResourceType.Note && a.ResourceId == n.Id && a.Status != PaidAccessStatus.Refunded),
            })
            .ToListAsync();

        return new Response<List<NoteListDto>>(notes);
    }

    public async Task<Response<List<NoteListDto>>> GetRepositoryNotesAsync(Guid repositoryId)
    {
        var userId = _userContext.UserId;

        var isMember = await _dbContext.RepositoryMembers
            .AnyAsync(m => m.RepositoryId == repositoryId && m.UserId == userId);

        if (!isMember)
            return new Response<List<NoteListDto>>("Bu depoya erişim izniniz yok.");

        var notes = await _dbContext.Notes
            .Where(n => n.RepositoryId == repositoryId && n.DeletedAt == null)
            .Include(n => n.Repository)
            .Include(n => n.Creator)
                .ThenInclude(u => u.Profile)
            .OrderByDescending(n => n.Created)
            .Select(n => new NoteListDto
            {
                Id = n.Id,
                Title = n.Title,
                Description = n.Description,
                FileUrl = n.FileUrl,
                FileType = n.FileType,
                Visibility = n.Visibility.ToString(),
                RepositoryId = n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                CreatorId = n.CreatorId,
                CreatorName = $"{n.Creator.Name} {n.Creator.Surname}".Trim(),
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt = n.Created,
                Tags = new List<string>(),
                LikeCount = n.Likes.Count,
                ViewCount = n.ViewCount,
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = n.Likes.Any(l => l.UserId == userId),
                IsPaid = _dbContext.ResourcePricings.Any(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive),
                HasAccess = n.CreatorId == userId || _dbContext.PaidResourceAccesses.Any(a => a.UserId == userId && a.ResourceType == PaidResourceType.Note && a.ResourceId == n.Id && a.Status != PaidAccessStatus.Refunded),
            })
            .ToListAsync();

        return new Response<List<NoteListDto>>(notes);
    }

    public async Task<Response<List<NoteListDto>>> GetCommunityNotesAsync(Guid communityId)
    {
        var userId = _userContext.UserId;

        var isMember = await _dbContext.CommunityMembers
            .AnyAsync(m => m.CommunityId == communityId && m.UserId == userId && !m.IsBanned);

        if (!isMember)
            return new Response<List<NoteListDto>>("Bu topluluğun üyesi değilsiniz.");

        var communityRepoIds = await _dbContext.Repositories
            .Where(r => r.CommunityId == communityId && r.DeletedAt == null)
            .Select(r => r.Id)
            .ToListAsync();

        if (!communityRepoIds.Any())
            return new Response<List<NoteListDto>>(new List<NoteListDto>());

        var notes = await _dbContext.Notes
            .Where(n => n.RepositoryId != null
                        && communityRepoIds.Contains(n.RepositoryId.Value)
                        && n.DeletedAt == null)
            .Include(n => n.Repository)
            .Include(n => n.Creator)
                .ThenInclude(u => u.Profile)
            .OrderByDescending(n => n.Created)
            .Select(n => new NoteListDto
            {
                Id = n.Id,
                Title = n.Title,
                Description = n.Description,
                FileUrl = n.FileUrl,
                FileType = n.FileType,
                Visibility = n.Visibility.ToString(),
                RepositoryId = n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                CreatorId = n.CreatorId,
                CreatorName = $"{n.Creator.Name} {n.Creator.Surname}".Trim(),
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt = n.Created,
                Tags = new List<string>(),
                LikeCount = n.Likes.Count,
                ViewCount = n.ViewCount,
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = n.Likes.Any(l => l.UserId == userId),
                IsPaid = _dbContext.ResourcePricings.Any(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive),
                HasAccess = n.CreatorId == userId || _dbContext.PaidResourceAccesses.Any(a => a.UserId == userId && a.ResourceType == PaidResourceType.Note && a.ResourceId == n.Id && a.Status != PaidAccessStatus.Refunded),
            })
            .ToListAsync();

        return new Response<List<NoteListDto>>(notes);
    }

    public async Task<Response<List<NoteListDto>>> GetLikedNotesAsync()
    {
        var userId = _userContext.UserId;

        var likedNoteIds = await _dbContext.NoteLikes
            .Where(l => l.UserId == userId)
            .Select(l => l.NoteId)
            .ToListAsync();

        // 🔥 Performans: Erişilebilir repository ID'leri
        var accessibleRepositoryIds = await _dbContext.RepositoryMembers
            .Where(m => m.UserId == userId)
            .Select(m => m.RepositoryId)
            .ToListAsync();

        var notes = await _dbContext.Notes
            .Where(n => likedNoteIds.Contains(n.Id) && n.DeletedAt == null)
            .Where(n => n.CreatorId == userId || 
                        (
                            (n.Visibility == VisibilityType.Public ||
                            (n.Visibility == VisibilityType.FollowersOnly && _dbContext.Follows.Any(f => f.FollowerId == userId && f.FollowingId == n.CreatorId && f.Status == FollowStatus.Following)) ||
                            (n.Visibility == VisibilityType.Shared && _dbContext.NotePermissions.Any(np => np.NoteId == n.Id && np.InvitedUserId == userId)))
                            &&
                            (n.RepositoryId == null || 
                            n.Repository.Visibility == VisibilityType.Public || 
                            accessibleRepositoryIds.Contains(n.RepositoryId.Value)) // ✅ Düzeltildi
                        )
            )
            .Include(n => n.Repository)
            .Include(n => n.Creator)
                .ThenInclude(u => u.Profile)
            .OrderByDescending(n => n.Created)
            .Select(n => new NoteListDto
            {
                Id = n.Id,
                Title = n.Title,
                Description = n.Description,
                FileUrl = n.FileUrl,
                FileType = n.FileType,
                Visibility = n.Visibility.ToString(),
                RepositoryId = n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                CreatorId = n.CreatorId,
                CreatorName = $"{n.Creator.Name} {n.Creator.Surname}".Trim(),
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt = n.Created,
                Tags = new List<string>(),
                LikeCount = n.Likes.Count,
                ViewCount = n.Views.Count,
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = true,
                IsPaid = _dbContext.ResourcePricings.Any(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive),
                HasAccess = n.CreatorId == userId || _dbContext.PaidResourceAccesses.Any(a => a.UserId == userId && a.ResourceType == PaidResourceType.Note && a.ResourceId == n.Id && a.Status != PaidAccessStatus.Refunded),
            })
            .ToListAsync();

        return new Response<List<NoteListDto>>(notes);
    }

    public async Task<PagedResponse<NoteListDto>> SearchNotesAsync(string query, int pageNumber, int pageSize)
    {
        var currentUserId = _userContext.UserId;

        if (string.IsNullOrWhiteSpace(query))
            return new PagedResponse<NoteListDto>(new List<NoteListDto>(), pageNumber, pageSize);

        var searchTerm = query.Trim();

        var sharedNoteIds = await _dbContext.NotePermissions
            .Where(np => np.InvitedUserId == currentUserId)
            .Select(np => np.NoteId)
            .ToListAsync();

        var followingUserIds = await _dbContext.Follows
            .Where(f => f.FollowerId == currentUserId && f.Status == FollowStatus.Following)
            .Select(f => f.FollowingId)
            .ToListAsync();

        var accessibleRepositoryIds = await _dbContext.RepositoryMembers
            .Where(m => m.UserId == currentUserId)
            .Select(m => m.RepositoryId)
            .ToListAsync();

        var baseQuery = _dbContext.Notes
            .Where(n => n.DeletedAt == null)
            .Where(n =>
                (n.Visibility == VisibilityType.Public ||
                n.CreatorId == currentUserId ||
                (n.Visibility == VisibilityType.FollowersOnly && followingUserIds.Contains(n.CreatorId)) ||
                (n.Visibility == VisibilityType.Shared && sharedNoteIds.Contains(n.Id)))
                &&
                (n.RepositoryId == null ||
                n.Repository.Visibility == VisibilityType.Public ||
                accessibleRepositoryIds.Contains(n.RepositoryId.Value))
            )
            .Where(n => EF.Functions.ILike(n.Title, $"%{searchTerm}%") ||
                        (n.Description != null && EF.Functions.ILike(n.Description, $"%{searchTerm}%")) ||
                        n.Tags.Any(nt => EF.Functions.ILike(nt.Tag.Name, $"%{searchTerm}%")));

        var notes = await baseQuery
            .Include(n => n.Repository)
            .Include(n => n.Creator)
                .ThenInclude(u => u.Profile)
            .OrderByDescending(n => n.Created)
            .Skip((pageNumber - 1) * pageSize)
            .Take(pageSize)
            .Select(n => new NoteListDto
            {
                Id = n.Id,
                Title = n.Title,
                Description = n.Description,
                FileUrl = n.FileUrl,
                FileType = n.FileType,
                Visibility = n.Visibility.ToString(),
                RepositoryId = n.RepositoryId,
                RepositoryName = n.Repository != null ? n.Repository.Name : null,
                CreatorId = n.CreatorId,
                CreatorName = $"{n.Creator.Name} {n.Creator.Surname}".Trim(),
                CreatorAvatarUrl = n.Creator.Profile != null ? n.Creator.Profile.AvatarUrl : null,
                CreatedAt = n.Created,
                Tags = new List<string>(),
                LikeCount = n.Likes.Count,
                ViewCount = n.Views.Count,
                CommentCount = n.Comments.Count(c => c.DeletedAt == null),
                IsLikedByMe = n.Likes.Any(l => l.UserId == currentUserId),
                IsPaid = _dbContext.ResourcePricings.Any(p => p.ResourceType == PaidResourceType.Note && p.ResourceId == n.Id && p.IsActive),
                HasAccess = n.CreatorId == currentUserId || _dbContext.PaidResourceAccesses.Any(a => a.UserId == currentUserId && a.ResourceType == PaidResourceType.Note && a.ResourceId == n.Id && a.Status != PaidAccessStatus.Refunded),
            })
            .ToListAsync();

        return new PagedResponse<NoteListDto>(notes, pageNumber, pageSize);
    }
}