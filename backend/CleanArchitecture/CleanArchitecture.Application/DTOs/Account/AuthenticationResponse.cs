using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace CleanArchitecture.Core.DTOs.Account
{
    public class AuthenticationResponse
    {
        public Guid Id { get; set; } = Guid.NewGuid();
        /// <summary>Domain Users tablosundaki AppUser.Id (creatorId ile karşılaştırmak için)</summary>
        public Guid AppUserId { get; set; } = Guid.Empty;
        public string UserName { get; set; } = null!;
        public string Email { get; set; } = null!;
        public List<string> Roles { get; set; } = null!;
        public bool IsVerified { get; set; }
        public string JWToken { get; set; } = null!;
        [JsonIgnore]
        public string RefreshToken { get; set; } = null!;
    }
}
