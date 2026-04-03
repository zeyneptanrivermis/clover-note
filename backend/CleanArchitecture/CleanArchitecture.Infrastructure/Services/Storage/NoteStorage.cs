using Microsoft.AspNetCore.Http;
using CleanArchitecture.Core.Interfaces;
using System.Threading.Tasks;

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
    }
}