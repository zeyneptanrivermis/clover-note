
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;

namespace CleanArchitecture.Core.Interfaces
{
    public interface INoteStorage
    {
        Task<string> UploadNoteAsync(string containerName, IFormFile file, string blobName);
    } 
}