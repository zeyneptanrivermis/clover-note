using System;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Hosting;
using Microsoft.Extensions.Logging;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Formats.Jpeg;
using SixLabors.ImageSharp.Processing;

namespace CleanArchitecture.Infrastructure.Services.Storage;

public class LocalStorageService : IFileStorage
{
    private readonly string _uploadBasePath;
    private readonly ILogger<LocalStorageService> _logger;

    public LocalStorageService(IWebHostEnvironment? env, ILogger<LocalStorageService> logger)
    {
        _logger = logger;
        var contentRoot = env?.ContentRootPath ?? Directory.GetCurrentDirectory();
        _uploadBasePath = Path.Combine(contentRoot, "uploads");

        if (!Directory.Exists(_uploadBasePath))
        {
            Directory.CreateDirectory(_uploadBasePath);
        }
    }

    private string GetPhysicalPath(string storageKey)
    {
        var sanitized = storageKey.TrimStart('/').Replace('\\', '/');
        var fullPath = Path.GetFullPath(Path.Combine(_uploadBasePath, sanitized));

        // Path traversal prevention check
        if (!fullPath.StartsWith(_uploadBasePath, StringComparison.OrdinalIgnoreCase))
        {
            throw new UnauthorizedAccessException("Access outside upload directory is forbidden.");
        }

        return fullPath;
    }

    public async Task<string> UploadFileAsync(Stream fileStream, string storageKey, string contentType, CancellationToken cancellationToken = default)
    {
        var physicalPath = GetPhysicalPath(storageKey);
        var dir = Path.GetDirectoryName(physicalPath);
        if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
        {
            Directory.CreateDirectory(dir);
        }

        await using var output = File.Create(physicalPath);
        await fileStream.CopyToAsync(output, cancellationToken);

        _logger.LogInformation("Saved local file: {StorageKey}", storageKey);
        return $"/uploads/{storageKey.TrimStart('/')}";
    }

    public async Task<string> UploadOptimizedImageAsync(Stream imageStream, string storageKey, int? maxWidth = null, int? maxHeight = null, int quality = 80, CancellationToken cancellationToken = default)
    {
        var physicalPath = GetPhysicalPath(storageKey);
        var dir = Path.GetDirectoryName(physicalPath);
        if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
        {
            Directory.CreateDirectory(dir);
        }

        using var image = await Image.LoadAsync(imageStream, cancellationToken);

        if (maxWidth.HasValue || maxHeight.HasValue)
        {
            image.Mutate(x => x.Resize(new ResizeOptions
            {
                Size = new Size(maxWidth ?? image.Width, maxHeight ?? image.Height),
                Mode = ResizeMode.Max
            }));
        }

        await using var output = File.Create(physicalPath);
        await image.SaveAsync(output, new JpegEncoder { Quality = quality }, cancellationToken);

        _logger.LogInformation("Optimized and saved local image: {StorageKey}", storageKey);
        return $"/uploads/{storageKey.TrimStart('/')}";
    }

    public Task<string> GeneratePreSignedDownloadUrlAsync(string storageKey, TimeSpan duration)
    {
        return Task.FromResult($"/uploads/{storageKey.TrimStart('/')}");
    }

    public Task<string> GeneratePreSignedUploadUrlAsync(string storageKey, string contentType, TimeSpan duration)
    {
        return Task.FromResult($"/api/v1/storage/upload?key={Uri.EscapeDataString(storageKey)}");
    }

    public Task<bool> DeleteFileAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        try
        {
            var physicalPath = GetPhysicalPath(storageKey);
            if (File.Exists(physicalPath))
            {
                File.Delete(physicalPath);
                return Task.FromResult(true);
            }
            return Task.FromResult(false);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting local file {StorageKey}", storageKey);
            return Task.FromResult(false);
        }
    }

    public Task<bool> FileExistsAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        var physicalPath = GetPhysicalPath(storageKey);
        return Task.FromResult(File.Exists(physicalPath));
    }

    public Task<Stream?> GetFileStreamAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        var physicalPath = GetPhysicalPath(storageKey);
        if (File.Exists(physicalPath))
        {
            Stream stream = File.OpenRead(physicalPath);
            return Task.FromResult<Stream?>(stream);
        }
        return Task.FromResult<Stream?>(null);
    }
}
