using System;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Amazon.S3;
using Amazon.S3.Model;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Settings;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.Formats.Jpeg;
using SixLabors.ImageSharp.Processing;

namespace CleanArchitecture.Infrastructure.Services.Storage;

public class CloudflareR2StorageService : IFileStorage
{
    private readonly IAmazonS3 _s3Client;
    private readonly R2Settings _settings;
    private readonly ILogger<CloudflareR2StorageService> _logger;

    public CloudflareR2StorageService(IOptions<R2Settings> settings, ILogger<CloudflareR2StorageService> logger)
    {
        _settings = settings.Value;
        _logger = logger;

        var config = new AmazonS3Config
        {
            ServiceURL = _settings.ServiceUrl,
            ForcePathStyle = true,
            SignatureVersion = "4"
        };

        _s3Client = new AmazonS3Client(_settings.AccessKeyId, _settings.SecretAccessKey, config);
    }

    private string NormalizeKey(string storageKey) => storageKey.TrimStart('/');

    public async Task<string> UploadFileAsync(Stream fileStream, string storageKey, string contentType, CancellationToken cancellationToken = default)
    {
        var key = NormalizeKey(storageKey);
        var putRequest = new PutObjectRequest
        {
            BucketName = _settings.BucketName,
            Key = key,
            InputStream = fileStream,
            ContentType = string.IsNullOrWhiteSpace(contentType) ? "application/octet-stream" : contentType,
            DisablePayloadSigning = true
        };

        await _s3Client.PutObjectAsync(putRequest, cancellationToken);
        _logger.LogInformation("Uploaded file to Cloudflare R2: {Key}", key);

        if (!string.IsNullOrWhiteSpace(_settings.PublicDomain))
        {
            return $"{_settings.PublicDomain.TrimEnd('/')}/{key}";
        }

        return $"{_settings.ServiceUrl.TrimEnd('/')}/{_settings.BucketName}/{key}";
    }

    public async Task<string> UploadOptimizedImageAsync(Stream imageStream, string storageKey, int? maxWidth = null, int? maxHeight = null, int quality = 80, CancellationToken cancellationToken = default)
    {
        var key = NormalizeKey(storageKey);

        using var image = await Image.LoadAsync(imageStream, cancellationToken);

        if (maxWidth.HasValue || maxHeight.HasValue)
        {
            image.Mutate(x => x.Resize(new ResizeOptions
            {
                Size = new Size(maxWidth ?? image.Width, maxHeight ?? image.Height),
                Mode = ResizeMode.Max
            }));
        }

        using var ms = new MemoryStream();
        await image.SaveAsync(ms, new JpegEncoder { Quality = quality }, cancellationToken);
        ms.Position = 0;

        return await UploadFileAsync(ms, key, "image/jpeg", cancellationToken);
    }

    public Task<string> GeneratePreSignedDownloadUrlAsync(string storageKey, TimeSpan duration)
    {
        var key = NormalizeKey(storageKey);

        var request = new GetPreSignedUrlRequest
        {
            BucketName = _settings.BucketName,
            Key = key,
            Expires = DateTime.UtcNow.Add(duration),
            Verb = HttpVerb.GET
        };

        var url = _s3Client.GetPreSignedURL(request);
        return Task.FromResult(url);
    }

    public Task<string> GeneratePreSignedUploadUrlAsync(string storageKey, string contentType, TimeSpan duration)
    {
        var key = NormalizeKey(storageKey);

        var request = new GetPreSignedUrlRequest
        {
            BucketName = _settings.BucketName,
            Key = key,
            Expires = DateTime.UtcNow.Add(duration),
            Verb = HttpVerb.PUT,
            ContentType = contentType
        };

        var url = _s3Client.GetPreSignedURL(request);
        return Task.FromResult(url);
    }

    public async Task<bool> DeleteFileAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        try
        {
            var key = NormalizeKey(storageKey);
            var deleteRequest = new DeleteObjectRequest
            {
                BucketName = _settings.BucketName,
                Key = key
            };

            await _s3Client.DeleteObjectAsync(deleteRequest, cancellationToken);
            _logger.LogInformation("Deleted file from Cloudflare R2: {Key}", key);
            return true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting file from Cloudflare R2: {StorageKey}", storageKey);
            return false;
        }
    }

    public async Task<bool> FileExistsAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        try
        {
            var key = NormalizeKey(storageKey);
            var request = new GetObjectMetadataRequest
            {
                BucketName = _settings.BucketName,
                Key = key
            };

            await _s3Client.GetObjectMetadataAsync(request, cancellationToken);
            return true;
        }
        catch (AmazonS3Exception ex) when (ex.StatusCode == System.Net.HttpStatusCode.NotFound)
        {
            return false;
        }
    }

    public async Task<Stream?> GetFileStreamAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        try
        {
            var key = NormalizeKey(storageKey);
            var request = new GetObjectRequest
            {
                BucketName = _settings.BucketName,
                Key = key
            };

            var response = await _s3Client.GetObjectAsync(request, cancellationToken);
            return response.ResponseStream;
        }
        catch (AmazonS3Exception ex) when (ex.StatusCode == System.Net.HttpStatusCode.NotFound)
        {
            return null;
        }
    }
}
