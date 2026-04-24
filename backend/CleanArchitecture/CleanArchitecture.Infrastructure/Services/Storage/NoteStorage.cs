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
        private readonly IBlobService _blobStorage;

        public NoteStorage(IBlobService blobStorage)
        {
            _blobStorage = blobStorage;
        }

        public async Task<string> UploadNoteAsync(string containerName, IFormFile file, string blobName)
        {
            return await _blobStorage.UploadAsync(containerName, file, blobName);
        }

        public async Task<List<string>> GetNoteFilesAsync(string containerName, string prefix)
        {
            return await _blobStorage.GetBlobsAsync(containerName, prefix);
        }

        public async Task<string> GenerateSasUrlAsync(string containerName, string blobName, System.TimeSpan duration)
        {
            return await _blobStorage.GenerateSasUrlAsync(containerName, blobName, duration);
        }

    }
}