using System;
using System.IO;
using System.Threading.Tasks;
using Azure.Storage.Blobs;
using Azure.Storage.Blobs.Models;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Formats.Jpeg;
using SixLabors.ImageSharp.Processing;

namespace CleanArchitecture.Infrastructure.Services
{
    public class BlobStorageService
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
                    ("avatars", PublicAccessType.Blob),
                    ("notes",   PublicAccessType.None),
                    ("repos",   PublicAccessType.None),
                };

                foreach (var (name, accessType) in containers)
                {
                    await _blobServiceClient
                        .GetBlobContainerClient(name)
                        .CreateIfNotExistsAsync(accessType);
                }
            }
        }

        public async Task<string> UploadAsync(string containerName, IFormFile file)
        {
            var containerClient = _blobServiceClient.GetBlobContainerClient(containerName);

            var blobName = $"{Guid.NewGuid()}{Path.GetExtension(file.FileName)}";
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
        
        internal async Task DeleteAsync(string avatarUrl)
        {
            throw new NotImplementedException();
        }
    }
    
}