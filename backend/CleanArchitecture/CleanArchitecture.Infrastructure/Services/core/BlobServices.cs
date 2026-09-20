using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Settings;
using CleanArchitecture.Infrastructure.Services.Storage;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace CleanArchitecture.Infrastructure.Services
{
    public class BlobStorageService : IBlobService
    {
        private readonly IFileStorage _fileStorage;
        private readonly ILogger<BlobStorageService> _logger;
        private readonly IHttpClientFactory _httpClientFactory;
        private readonly SupabaseSettings _supabaseSettings;
        private readonly IMemoryCache _memoryCache;

        private static readonly List<string> FallbackAvatars = new()
        {
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/01.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/02.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/03.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/04.png",
            "https://raw.githubusercontent.com/shadcn-ui/ui/main/apps/www/public/avatars/05.png"
        };

        private static readonly List<string> FallbackBanners = new();

        public BlobStorageService(
            IFileStorage fileStorage,
            ILogger<BlobStorageService> logger,
            IHttpClientFactory httpClientFactory,
            IOptions<SupabaseSettings> supabaseOptions,
            IMemoryCache memoryCache)
        {
            _fileStorage = fileStorage;
            _logger = logger;
            _httpClientFactory = httpClientFactory;
            _supabaseSettings = supabaseOptions?.Value ?? new SupabaseSettings();
            _memoryCache = memoryCache;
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

        public async Task<List<string>> GetDefaultAvatarsAsync()
        {
            return await ListSupabaseFilesAsync(
                _supabaseSettings.AvatarsBucket,
                "supabase_default_avatars",
                FallbackAvatars);
        }

        public async Task<List<string>> GetDefaultBannersAsync()
        {
            return await ListSupabaseFilesAsync(
                _supabaseSettings.BannersBucket,
                "supabase_default_banners",
                FallbackBanners);
        }

        private async Task<List<string>> ListSupabaseFilesAsync(string bucketName, string cacheKey, List<string> fallback)
        {
            if (_memoryCache.TryGetValue(cacheKey, out List<string>? cached) && cached != null && cached.Count > 0)
            {
                return cached;
            }

            if (string.IsNullOrWhiteSpace(_supabaseSettings.Url) ||
                string.IsNullOrWhiteSpace(_supabaseSettings.AnonKey) ||
                string.IsNullOrWhiteSpace(bucketName))
            {
                return fallback;
            }

            try
            {
                var client = _httpClientFactory.CreateClient();
                var endpoint = $"{_supabaseSettings.Url.TrimEnd('/')}/storage/v1/object/list/{bucketName.Trim('/')}";

                using var request = new HttpRequestMessage(HttpMethod.Post, endpoint);
                request.Headers.Add("apikey", _supabaseSettings.AnonKey);
                request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _supabaseSettings.AnonKey);
                request.Content = new StringContent(
                    JsonSerializer.Serialize(new { prefix = "", limit = 100, sortBy = new { column = "name", order = "asc" } }),
                    Encoding.UTF8,
                    "application/json");

                var response = await client.SendAsync(request);
                if (!response.IsSuccessStatusCode)
                {
                    _logger.LogWarning("Supabase Storage list returned {StatusCode} for bucket {Bucket}", response.StatusCode, bucketName);
                    return fallback;
                }

                var content = await response.Content.ReadAsStringAsync();
                using var doc = JsonDocument.Parse(content);

                var urls = new List<string>();
                if (doc.RootElement.ValueKind == JsonValueKind.Array)
                {
                    foreach (var element in doc.RootElement.EnumerateArray())
                    {
                        if (element.TryGetProperty("name", out var nameProp))
                        {
                            var name = nameProp.GetString();
                            if (!string.IsNullOrWhiteSpace(name) && !name.EndsWith(".emptyFolderPlaceholder", StringComparison.OrdinalIgnoreCase))
                            {
                                var publicUrl = $"{_supabaseSettings.Url.TrimEnd('/')}/storage/v1/object/public/{bucketName.Trim('/')}/{name.TrimStart('/')}";
                                urls.Add(publicUrl);
                            }
                        }
                    }
                }

                if (urls.Count > 0)
                {
                    _memoryCache.Set(cacheKey, urls, TimeSpan.FromMinutes(10));
                    return urls;
                }

                return fallback;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to list Supabase files from bucket {Bucket}", bucketName);
                return fallback;
            }
        }

        public async Task<List<string>> GetBlobsAsync(string containerName, string prefix)
        {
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