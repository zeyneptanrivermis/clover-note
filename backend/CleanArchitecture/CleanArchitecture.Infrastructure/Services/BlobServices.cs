using System;
using System.IO;
using System.Threading.Tasks;
using Azure.Storage.Blobs;
using Azure.Storage.Blobs.Models;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;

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
    }
    
}