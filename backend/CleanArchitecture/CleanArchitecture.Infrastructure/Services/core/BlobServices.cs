using System;
using System.Collections.Generic;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Azure.Storage.Blobs;
using Azure.Storage.Blobs.Models;
using Azure.Storage.Sas;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Formats.Jpeg;
using SixLabors.ImageSharp.Processing;

using CleanArchitecture.Core.Interfaces;

namespace CleanArchitecture.Infrastructure.Services
{
    public class BlobStorageService : IBlobService
    {
        private readonly BlobServiceClient _blobServiceClient;

        public BlobStorageService(IConfiguration config)
        {
            var connStr = config.GetSection("ConnectionStrings")["AzureStorage"];
            Console.WriteLine($"Connection string: {connStr}");  // ekle
            
            _blobServiceClient = new BlobServiceClient(connStr);
            InitializeContainersAsync().GetAwaiter().GetResult();
        }

        private async Task InitializeContainersAsync(){
            {
                var containers = new[]
                {
                    ("avatars",     PublicAccessType.Blob),
                    ("notes",       PublicAccessType.None),
                    ("repos",       PublicAccessType.None),
                    ("communities", PublicAccessType.None),
                };

                foreach (var (name, accessType) in containers)
                {
                    await _blobServiceClient
                        .GetBlobContainerClient(name)
                        .CreateIfNotExistsAsync(accessType);
                }
            }
        }

        public async Task<string> UploadAsync(string containerName, IFormFile file, string blobName)
        {
            var containerClient = _blobServiceClient.GetBlobContainerClient(containerName);

            var blobClient = containerClient.GetBlobClient(blobName);

            await blobClient.UploadAsync(file.OpenReadStream(), new BlobHttpHeaders
            {
                ContentType = file.ContentType
            });
            return blobClient.Uri.ToString();
        }

        public async Task<string> UploadAvatarAsync(string userId, IFormFile file){
            var containerClient = _blobServiceClient.GetBlobContainerClient("avatars");

            var blobName = $"{userId}.jpg";
            var blobClient = containerClient.GetBlobClient(blobName);

            using var image = await Image.LoadAsync(file.OpenReadStream());

            // (opsiyonel) resize 
            image.Mutate(x => x.Resize(new ResizeOptions
            {
                Size = new Size(300, 300),
                Mode = ResizeMode.Crop
            }));

            using var ms = new MemoryStream();

            await image.SaveAsync(ms, new JpegEncoder
            {
                Quality = 75
            });

            ms.Position = 0;

            await blobClient.UploadAsync(ms, new BlobUploadOptions
            {
                HttpHeaders = new BlobHttpHeaders
                {
                    ContentType = "image/jpeg"
                }
            });

            return blobClient.Uri.ToString();
        }

        public async Task<string> UploadBannerAsync(string userId, IFormFile file)
        {
            var containerClient = _blobServiceClient.GetBlobContainerClient("avatars");

            var blobName = $"banners/{userId}.jpg";
            var blobClient = containerClient.GetBlobClient(blobName);

            using var image = await Image.LoadAsync(file.OpenReadStream());

            image.Mutate(x => x.Resize(new ResizeOptions
            {
                Size = new Size(1200, 400),
                Mode = ResizeMode.Crop
            }));

            using var ms = new MemoryStream();

            await image.SaveAsync(ms, new JpegEncoder { Quality = 80 });

            ms.Position = 0;

            await blobClient.UploadAsync(ms, new BlobUploadOptions
            {
                HttpHeaders = new BlobHttpHeaders { ContentType = "image/jpeg" }
            });

            return blobClient.Uri.ToString();
        }

        public async Task<List<string>> GetDefaultAvatarsAsync()
        {
            try {
                var properties = await _blobServiceClient.GetPropertiesAsync();
                var cors = properties.Value.Cors;
                bool hasCors = false;
                foreach (var rule in cors) {
                    if (rule.AllowedOrigins != null && rule.AllowedOrigins.Contains("*")) hasCors = true;
                }
                if (!hasCors) {
                    cors.Clear();
                    cors.Add(new BlobCorsRule {
                        AllowedMethods = "GET,POST,PUT,OPTIONS,DELETE,HEAD",
                        AllowedOrigins = "*",
                        AllowedHeaders = "*",
                        ExposedHeaders = "*",
                        MaxAgeInSeconds = 3600
                    });
                    await _blobServiceClient.SetPropertiesAsync(properties.Value);
                }
            } catch (Exception ex) { Console.WriteLine("CORS failed: " + ex.Message); }

            var containerClient = _blobServiceClient.GetBlobContainerClient("avatars");
            var urls = new List<string>();

            await foreach (var blobItem in containerClient.GetBlobsAsync(BlobTraits.None, BlobStates.None, "defaults/", CancellationToken.None))
            {
                // Uzun süreli önbelleğe alınmış veya tasarlanmış bir yapıda, sadece resimleri alalım (.jpg, .png vb.)
                if (blobItem.Name.EndsWith(".jpg", StringComparison.OrdinalIgnoreCase) || 
                    blobItem.Name.EndsWith(".jpeg", StringComparison.OrdinalIgnoreCase) || 
                    blobItem.Name.EndsWith(".png", StringComparison.OrdinalIgnoreCase))
                {
                    urls.Add(containerClient.GetBlobClient(blobItem.Name).Uri.ToString());
                }
            }

            return urls;
        }

        public async Task<List<string>> GetBlobsAsync(string containerName, string prefix)
        {
            var containerClient = _blobServiceClient.GetBlobContainerClient(containerName);
            var urls = new List<string>();

            await foreach (var blobItem in containerClient.GetBlobsAsync(BlobTraits.None, BlobStates.None, prefix, CancellationToken.None))
            {
                urls.Add(containerClient.GetBlobClient(blobItem.Name).Uri.ToString());
            }

            return urls;
        }

        public BlobContainerClient GetContainerClient(string containerName)
        {
            return _blobServiceClient.GetBlobContainerClient(containerName);
        }

        public async Task<string> GenerateSasUrlAsync(string containerName, string blobName, TimeSpan duration)
        {
            try
            {
                var containerClient = _blobServiceClient.GetBlobContainerClient(containerName);
                var blobClient = containerClient.GetBlobClient(blobName);

                if (!blobClient.CanGenerateSasUri)
                {
                    Console.WriteLine($"[SAS Error] BlobClient cannot generate SAS URI. Check if connection string has account key.");
                    return null;
                }

                BlobSasBuilder sasBuilder = new BlobSasBuilder()
                {
                    BlobContainerName = containerName,
                    BlobName = blobName,
                    Resource = "b",
                    ExpiresOn = DateTimeOffset.UtcNow.Add(duration)
                };

                sasBuilder.SetPermissions(BlobSasPermissions.Read);

                Uri sasUri = blobClient.GenerateSasUri(sasBuilder);
                return sasUri.ToString();
            }
            catch (Exception ex)
            {
                Console.WriteLine($"[SAS Error] {ex.GetType().Name}: {ex.Message}");
                return null;
            }
        }
    }
    
}