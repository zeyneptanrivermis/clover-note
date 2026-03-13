using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace CleanArchitecture.Core.DTOs.Account
{
    public class AuthenticationResponse
    {
        public string Id { get; set; } = null!;
        public string UserName { get; set; } = null!;
        public string Email { get; set; } = null!;
        public List<string> Roles { get; set; } = null!;
        public bool IsVerified { get; set; }
        public string JWToken { get; set; } = null!;
        [JsonIgnore]
        public string RefreshToken { get; set; } = null!;
    }
}
