using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;

namespace CleanArchitecture.Core.Interfaces;

public interface IBlobService
{
    Task<string> UploadAsync(string containerName, IFormFile file, string blobName);
    Task<string> GenerateSasUrlAsync(string containerName, string blobName, TimeSpan duration);
    Task<List<string>> GetDefaultAvatarsAsync();
    Task<List<string>> GetDefaultBannersAsync();
    Task<string> UploadAvatarAsync(string userId, IFormFile file);
    Task<string> UploadBannerAsync(string userId, IFormFile file);
    Task<List<string>> GetBlobsAsync(string containerName, string prefix);
}
