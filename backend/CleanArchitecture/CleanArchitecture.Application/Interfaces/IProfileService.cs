using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Profile;
using CleanArchitecture.Core.Wrappers;
using Microsoft.AspNetCore.Http;

namespace CleanArchitecture.Core.Interfaces;

public interface IProfileService
{
    Task<Response<string>> UpdateProfileAsync(UpdateProfileRequest request);
    Task<Response<object>> GetProfileAsync();
    Task<Response<string>> UploadAvatarAsync(Microsoft.AspNetCore.Http.IFormFile file);

    Task<Response<string>> UpdateInterestsAsync(UpdateInterestsRequest request);
    Task<Response<List<int>>> GetInterestsAsync();
}
