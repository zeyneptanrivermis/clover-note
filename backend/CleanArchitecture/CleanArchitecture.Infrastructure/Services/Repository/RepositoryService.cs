using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.DTOs.Repositories;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces.Payment;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Interfaces.Service;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Application.Services
{
    public class RepositoryService : IRepositoryService
    {
        private readonly ApplicationDbContext _dbContext;
        private readonly IUserContext _userContext;
        private readonly IPaidAccessService _paidAccessService;

        public RepositoryService(
            ApplicationDbContext dbContext,
            IUserContext userContext,
            IPaidAccessService paidAccessService)
        {
            _dbContext = dbContext;
            _userContext = userContext;
            _paidAccessService = paidAccessService;
        }

        // ✅ CREATE
        public async Task<RepositoryListDto> CreateRepositoryAsync(
            string name,
            string? description,
            VisibilityType visibility,
            string? color)
        {
            var userId = _userContext.UserId;

            var repo = new Repository
            {
                Id = Guid.NewGuid(),
                OwnerId = userId,
                Name = name,
                Description = description,
                Visibility = visibility,
                Color = color,
            };

            var member = new RepositoryMember
            {
                RepositoryId = repo.Id,
                UserId = userId,
                Role = RepositoryMemberRole.Owner,
                JoinedAt = DateTime.UtcNow
            };

            repo.Members.Add(member);

            _dbContext.Repositories.Add(repo);
            await _dbContext.SaveChangesAsync();

            return new RepositoryListDto
            {
                Id = repo.Id,
                Name = repo.Name,
                Description = repo.Description,
                Visibility = repo.Visibility,
                Color = repo.Color,
                CreatedAt = repo.Created,
                MemberCount = 1,
                NoteCount = 0
            };
        }

        // ✅ GET BY ID (AUTH CHECK)
        public async Task<RepositoryListDto?> GetRepositoryByIdAsync(Guid repositoryId)
        {
            var userId = _userContext.UserId;

            var repo = await _dbContext.Repositories
                .FirstOrDefaultAsync(r => r.Id == repositoryId && r.DeletedAt == null);

            if (repo == null)
                return null;

            if (repo.Visibility != VisibilityType.Public)
            {
                var isMember = await _dbContext.RepositoryMembers
                    .AnyAsync(m => m.RepositoryId == repositoryId && m.UserId == userId);

                if (!isMember)
                    return null;
            }

            // 🔐 Ödeme Kontrolü (Paywall)
            var hasPaidAccess = await _paidAccessService.HasAccessAsync(PaidResourceType.Repository, repositoryId, userId);
            
            var dto = await MapToDto(repo);
            
            // Eğer visibility Public ise veya kullanıcı üye ise standart kontrol geçerli.
            // Ama eğer repo ÜCRETLİ ise (Pricing tanımlıysa), hasPaidAccess'e bakmalıyız.
            var pricingResponse = await _paidAccessService.GetPricingAsync(PaidResourceType.Repository, repositoryId);
            var pricing = pricingResponse.Data;

            dto.IsPaid = pricing != null;
            dto.HasAccess = hasPaidAccess;
            dto.Pricing = pricing;

            if (dto.IsPaid && !hasPaidAccess)
            {
                return null;
                // Ücretli ve erişim yoksa içeriği kısıtlı göster veya null dön
                // Şimdilik listeyi dönüyoruz ama HasAccess=false bilgisini veriyoruz
            }

            return dto;
        }

        // ✅ GET USER REPOSITORIES
        public async Task<IEnumerable<RepositoryListDto>> GetUserRepositoriesAsync()
        {
            var userId = _userContext.UserId;

            var repos = await _dbContext.RepositoryMembers
                .Where(m => m.UserId == userId && m.Repository.DeletedAt == null)
                .Select(m => new RepositoryListDto
                {
                    Id = m.Repository.Id,
                    Name = m.Repository.Name,
                    Description = m.Repository.Description,
                    Visibility = m.Repository.Visibility,
                    Color = m.Repository.Color,
                    CreatedAt = m.Repository.Created,
                    NoteCount = m.Repository.Notes.Count(n => n.DeletedAt == null),
                    MemberCount = m.Repository.Members.Count()
                })
                .ToListAsync();

            return repos;
        }

        // ✅ GET OTHER USER REPOSITORIES (PUBLIC OR SHARED)
        public async Task<IEnumerable<RepositoryListDto>> GetOtherUserRepositoriesAsync(Guid userId)
        {
            var currentUserId = _userContext.UserId;

            var repos = await _dbContext.RepositoryMembers
                .Where(m => m.UserId == userId && m.Repository.DeletedAt == null)
                .Select(m => m.Repository)
                .Distinct()
                .Where(r => r.Visibility == VisibilityType.Public || 
                            r.Members.Any(mm => mm.UserId == currentUserId))
                .Select(r => new RepositoryListDto
                {
                    Id = r.Id,
                    Name = r.Name,
                    Description = r.Description,
                    Visibility = r.Visibility,
                    Color = r.Color,
                    CreatedAt = r.Created,
                    NoteCount = r.Notes.Count(n => n.DeletedAt == null),
                    MemberCount = r.Members.Count()
                })
                .ToListAsync();

            return repos;
        }

        // ✅ GET COMMUNITY REPOSITORIES
        public async Task<IEnumerable<RepositoryListDto>> GetCommunityRepositoriesAsync(Guid communityId)
        {
            var userId = _userContext.UserId;

            // P0-4: Private community üyelik kontrolü
            var community = await _dbContext.Communities
                .FirstOrDefaultAsync(c => c.Id == communityId && c.DeletedAt == null);

            if (community == null)
                return Enumerable.Empty<RepositoryListDto>();

            if (community.Visibility == CleanArchitecture.Core.Enums.VisibilityType.Private)
            {
                var isMember = await _dbContext.CommunityMembers
                    .AnyAsync(m => m.CommunityId == communityId && m.UserId == userId && !m.IsBanned);
                if (!isMember)
                    return Enumerable.Empty<RepositoryListDto>();
            }

            var repos = await _dbContext.Repositories
                .Where(r => r.CommunityId == communityId && r.DeletedAt == null)
                .Select(r => new RepositoryListDto
                {
                    Id = r.Id,
                    Name = r.Name,
                    Description = r.Description,
                    Visibility = r.Visibility,
                    Color = r.Color,
                    CreatedAt = r.Created,
                    NoteCount = r.Notes.Count(n => n.DeletedAt == null),
                    MemberCount = r.Members.Count()
                })
                .ToListAsync();

            return repos;
        }

        // ✅ UPDATE (OWNER + ADMIN)
        public async Task<bool> UpdateRepositoryAsync(
            Guid repositoryId,
            string name,
            string? description,
            VisibilityType visibility,
            string? color)
        {
            var userId = _userContext.UserId;

            var repo = await _dbContext.Repositories
                .FirstOrDefaultAsync(r => r.Id == repositoryId && r.DeletedAt == null);

            if (repo == null)
                return false;

            var member = await _dbContext.RepositoryMembers
                .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == userId);

            if (member == null)
                return false;

            if (member.Role != RepositoryMemberRole.Owner &&
                member.Role != RepositoryMemberRole.Admin)
                return false;

            repo.Name = name;
            repo.Description = description;
            repo.Visibility = visibility;
            repo.Color = color;

            _dbContext.Repositories.Update(repo);
            await _dbContext.SaveChangesAsync();

            return true;
        }

        // ✅ DELETE (ONLY OWNER)
        public async Task<bool> DeleteRepositoryAsync(Guid repositoryId)
        {
            var userId = _userContext.UserId;

            var repo = await _dbContext.Repositories
                .FirstOrDefaultAsync(r => r.Id == repositoryId && r.DeletedAt == null);

            if (repo == null)
                return false;

            var member = await _dbContext.RepositoryMembers
                .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == userId);

            if (member?.Role != RepositoryMemberRole.Owner)
                return false;

            repo.DeletedAt = DateTime.UtcNow;

            _dbContext.Repositories.Update(repo);
            await _dbContext.SaveChangesAsync();

            return true;
        }

        public async Task<bool> AddNoteToRepositoryAsync(Guid repositoryId, Guid noteId)
        {
            var userId = _userContext.UserId;

            var member = await _dbContext.RepositoryMembers
                .FirstOrDefaultAsync(m => m.RepositoryId == repositoryId && m.UserId == userId);

            if (!HasWritePermission(member?.Role))
                return false;

            var note = await _dbContext.Notes
                .FirstOrDefaultAsync(n => n.Id == noteId && n.DeletedAt == null);

            if (note == null)
                return false;

            // P0-3: Sadece notun sahibi başka bir repoya taşıyabilir
            if (note.CreatorId != userId)
                return false;

            // Not zaten bu repository'de mi?
            if (note.RepositoryId == repositoryId)
                return false;

            note.RepositoryId = repositoryId;

            _dbContext.Notes.Update(note);
            await _dbContext.SaveChangesAsync();

            return true;
        }
        
        // 🔒 HELPER: WRITE PERMISSION
        private bool HasWritePermission(RepositoryMemberRole? role)
        {
            return role == RepositoryMemberRole.Owner ||
                   role == RepositoryMemberRole.Admin ||
                   role == RepositoryMemberRole.Contributor;
        }

        private async Task<RepositoryListDto> MapToDto(Repository repo)
        {
            var noteCount = await _dbContext.Notes
                .CountAsync(n => n.RepositoryId == repo.Id && n.DeletedAt == null);

            var memberCount = await _dbContext.RepositoryMembers
                .CountAsync(m => m.RepositoryId == repo.Id);

            return new RepositoryListDto
            {
                Id = repo.Id,
                Name = repo.Name,
                Description = repo.Description,
                Visibility = repo.Visibility,
                Color = repo.Color,
                CreatedAt = repo.Created,
                NoteCount = noteCount,
                MemberCount = memberCount
            };
        }
    }
}