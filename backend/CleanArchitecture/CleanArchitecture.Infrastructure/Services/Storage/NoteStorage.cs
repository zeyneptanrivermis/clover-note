using Microsoft.AspNetCore.Http;
using CleanArchitecture.Core.Interfaces;
using System.Threading.Tasks;
using System.Collections.Generic;
using Azure.Storage.Blobs.Models;
using System.Threading;

namespace CleanArchitecture.Infrastructure.Services
{
    public class NoteStorage : INoteStorage
    {
        private readonly BlobStorageService _blobStorage;

        public NoteStorage(BlobStorageService blobStorage)
        {
            _blobStorage = blobStorage;
        }

        public async Task<string> UploadNoteAsync(string containerName, IFormFile file, string blobName)
        {
            return await _blobStorage.UploadAsync(containerName, file, blobName);
        }

        public async Task<List<string>> GetNoteFilesAsync(string containerName, string prefix)
        {
            var containerClient = _blobStorage.GetContainerClient(containerName);

            var result = new List<string>();

            await foreach (BlobItem blob in containerClient.GetBlobsAsync(
                BlobTraits.None,
                BlobStates.None,
                prefix,
                CancellationToken.None))
            {
                var blobClient = containerClient.GetBlobClient(blob.Name);
                result.Add(blobClient.Uri.ToString());
            }

            return result;
        }

        public async Task<string> GenerateSasUrlAsync(string containerName, string blobName, System.TimeSpan duration)
        {
            return await _blobStorage.GenerateSasUrlAsync(containerName, blobName, duration);
        }

        public async Task<(System.IO.Stream Stream, string ContentType)> DownloadAsync(string containerName, string blobName)
        {
            return await _blobStorage.DownloadAsync(containerName, blobName);
        }
    }
}