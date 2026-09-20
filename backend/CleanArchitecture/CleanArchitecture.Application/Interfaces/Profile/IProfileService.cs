using System.Collections.Generic;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Profile;
using CleanArchitecture.Core.DTOs.User;
using CleanArchitecture.Core.Wrappers;
using Microsoft.AspNetCore.Http;

namespace CleanArchitecture.Core.Interfaces;

public interface IProfileService
{
    Task<Response<string>> UpdateProfileAsync(UpdateProfileRequest request);
    Task<Response<object>> GetProfileAsync();
    Task<Response<object>> GetProfileAsync(string userIdOrUsername);
    Task<Response<string>> UploadAvatarAsync(Microsoft.AspNetCore.Http.IFormFile file);
    Task<Response<string>> UploadBannerAsync(Microsoft.AspNetCore.Http.IFormFile file);

    Task<Response<string>> UpdateInterestsAsync(UpdateInterestsRequest request);
    Task<Response<string>> DeleteUserAsync();
    Task<Response<List<int>>> GetInterestsAsync();
     Task<Response<List<string>>> GetDefaultAvatarsAsync();
    Task<Response<string>> SetDefaultAvatarAsync(string avatarUrl);
    Task<Response<List<string>>> GetDefaultBannersAsync();
    Task<Response<string>> SetDefaultBannerAsync(string bannerUrl);
}
