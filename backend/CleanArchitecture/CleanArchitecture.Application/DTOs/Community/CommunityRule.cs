// DTOs/Communities/CommunityRuleDto.cs
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace CleanArchitecture.Core.DTOs.Community
{
    public class CommunityRuleDto
    {
        public Guid Id { get; set; }
        public string RuleName { get; set; } = null!;
        public string RuleDescription { get; set; } = null!;
        public int DisplayOrder { get; set; }
    }
    public class UpdateCommunityRulesDto
    {
        [Required]
        [MaxLength(5, ErrorMessage = "Maksimum 5 kural ekleyebilirsiniz")]
        public List<UpdateCommunityRuleRequest> Rules { get; set; } = new();
    }

    public class UpdateCommunityRuleRequest
    {
        [Required(ErrorMessage = "Kural başlığı zorunludur")]
        [StringLength(100, MinimumLength = 3, ErrorMessage = "Kural başlığı 3-100 karakter arası olmalıdır")]
        public string RuleName { get; set; } = null!;
        
        [Required(ErrorMessage = "Kural açıklaması zorunludur")]
        [StringLength(500, MinimumLength = 10, ErrorMessage = "Kural açıklaması 10-500 karakter arası olmalıdır")]
        public string RuleDescription { get; set; } = null!;
    }
}