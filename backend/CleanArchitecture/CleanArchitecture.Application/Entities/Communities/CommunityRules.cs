using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Communities{
    public class CommunityRule : AuditableEntity
    {
        public Guid CommunityId { get; set; }
        public int DisplayOrder { get; set; }
        public string RuleName { get; set; } = null!;
        public string RuleDescription { get; set; } = null!;
    }
}