using System;
using System.IO;
using System.Threading;
using System.Threading.Tasks;

namespace CleanArchitecture.Core.Interfaces;

public interface IFileStorage
{
    /// <summary>
    /// Uploads a raw file stream to storage.
    /// </summary>
    Task<string> UploadFileAsync(Stream fileStream, string storageKey, string contentType, CancellationToken cancellationToken = default);

    /// <summary>
    /// Validates, resizes, and optimizes an image stream before saving.
    /// </summary>
    Task<string> UploadOptimizedImageAsync(Stream imageStream, string storageKey, int? maxWidth = null, int? maxHeight = null, int quality = 80, CancellationToken cancellationToken = default);

    /// <summary>
    /// Generates a time-limited presigned download/view URL.
    /// </summary>
    Task<string> GeneratePreSignedDownloadUrlAsync(string storageKey, TimeSpan duration);

    /// <summary>
    /// Generates a time-limited presigned upload URL for direct client-to-R2 upload.
    /// </summary>
    Task<string> GeneratePreSignedUploadUrlAsync(string storageKey, string contentType, TimeSpan duration);

    /// <summary>
    /// Deletes a file from storage.
    /// </summary>
    Task<bool> DeleteFileAsync(string storageKey, CancellationToken cancellationToken = default);

    /// <summary>
    /// Checks if a file exists in storage.
    /// </summary>
    Task<bool> FileExistsAsync(string storageKey, CancellationToken cancellationToken = default);

    /// <summary>
    /// Opens a read stream for a stored file.
    /// </summary>
    Task<Stream?> GetFileStreamAsync(string storageKey, CancellationToken cancellationToken = default);
}
