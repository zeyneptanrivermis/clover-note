using System;
using CleanArchitecture.Core.DTOs.Payment;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Repositories
{   
    public class RepositoryListDto
    {
        public Guid Id { get; set; }
        public string Name { get; set; } = null!;
        public string? Description { get; set; }
        public VisibilityType Visibility { get; set; } = VisibilityType.Public;
        public string? Color { get; set; }
        public int NoteCount { get; set; }
        public int MemberCount { get; set; }
        public DateTime CreatedAt { get; set; }

        // ── Ücretli Erişim ──────────────────────────────────────

        /// <summary>Bu repo ücretli mi?</summary>
        public bool IsPaid { get; set; }

        /// <summary>Mevcut kullanıcının bu repoya erişimi var mı?</summary>
        public bool HasAccess { get; set; }

        /// <summary>Fiyat bilgisi; IsPaid == true ise dolu olur.</summary>
        public ResourcePricingDto? Pricing { get; set; }
    }
}