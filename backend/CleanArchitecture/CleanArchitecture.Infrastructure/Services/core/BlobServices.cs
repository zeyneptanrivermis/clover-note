using System;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Services.Storage;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;

namespace CleanArchitecture.Infrastructure.Services
{
    public class BlobStorageService : IBlobService
    {
        private readonly IFileStorage _fileStorage;
        private readonly ILogger<BlobStorageService> _logger;

        private static readonly List<string> DefaultAvatars = new()
        {
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/01.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/02.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/03.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/04.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/05.png"
        };

        public BlobStorageService(IFileStorage fileStorage, ILogger<BlobStorageService> logger)
        {
            _fileStorage = fileStorage;
            _logger = logger;
        }

        public async Task<string> UploadAsync(string containerName, IFormFile file, string blobName)
        {
            FileValidationService.ValidateDocument(file);
            var sanitizedName = FileValidationService.SanitizeFileName(blobName);
            var storageKey = $"{containerName.Trim('/')}/{sanitizedName.TrimStart('/')}";

            await using var stream = file.OpenReadStream();
            return await _fileStorage.UploadFileAsync(stream, storageKey, file.ContentType);
        }

        public async Task<string> UploadAvatarAsync(string userId, IFormFile file)
        {
            FileValidationService.ValidateImage(file);
            var storageKey = $"avatars/{userId}.jpg";

            await using var stream = file.OpenReadStream();
            return await _fileStorage.UploadOptimizedImageAsync(stream, storageKey, maxWidth: 300, maxHeight: 300, quality: 80);
        }

        public async Task<string> UploadBannerAsync(string userId, IFormFile file)
        {
            FileValidationService.ValidateImage(file);
            var storageKey = $"banners/{userId}.jpg";

            await using var stream = file.OpenReadStream();
            return await _fileStorage.UploadOptimizedImageAsync(stream, storageKey, maxWidth: 1200, maxHeight: 400, quality: 80);
        }

        public Task<List<string>> GetDefaultAvatarsAsync()
        {
            return Task.FromResult(DefaultAvatars);
        }

        public async Task<List<string>> GetBlobsAsync(string containerName, string prefix)
        {
            // For general listings, return known keys or empty list
            var results = new List<string>();
            return await Task.FromResult(results);
        }

        public async Task<string> GenerateSasUrlAsync(string containerName, string blobName, TimeSpan duration)
        {
            var storageKey = $"{containerName.Trim('/')}/{blobName.TrimStart('/')}";
            return await _fileStorage.GeneratePreSignedDownloadUrlAsync(storageKey, duration);
        }
    }
}