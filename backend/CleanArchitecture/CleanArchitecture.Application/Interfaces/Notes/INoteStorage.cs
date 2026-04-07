
using System.Collections.Generic;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;

namespace CleanArchitecture.Core.Interfaces
{
    public interface INoteStorage
    {
        Task<string> UploadNoteAsync(string containerName, IFormFile file, string blobName);
        Task<List<string>> GetNoteFilesAsync(string containerName, string prefix);
        Task<string> GenerateSasUrlAsync(string containerName, string blobName, System.TimeSpan duration);
        Task<(System.IO.Stream Stream, string ContentType)> DownloadAsync(string containerName, string blobName);
    }
}