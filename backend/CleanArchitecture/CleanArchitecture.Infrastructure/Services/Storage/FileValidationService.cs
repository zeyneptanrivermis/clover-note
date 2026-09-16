using System;
using System.IO;
using System.Linq;
using Microsoft.AspNetCore.Http;
using CleanArchitecture.Core.Exceptions;

namespace CleanArchitecture.Infrastructure.Services.Storage;

public static class FileValidationService
{
    private const long MaxDocumentSize = 50 * 1024 * 1024; // 50 MB
    private const long MaxImageSize = 10 * 1024 * 1024;     // 10 MB

    private static readonly string[] AllowedDocumentExtensions = [".pdf", ".docx", ".zip", ".png", ".jpg", ".jpeg", ".webp"];
    private static readonly string[] AllowedImageExtensions = [".jpg", ".jpeg", ".png", ".webp"];

    public static void ValidateDocument(IFormFile? file)
    {
        if (file == null || file.Length == 0)
            throw new ApiException("No file provided.");

        if (file.Length > MaxDocumentSize)
            throw new ApiException($"File size exceeds maximum allowed limit of {MaxDocumentSize / (1024 * 1024)} MB.");

        var ext = Path.GetExtension(file.FileName)?.ToLowerInvariant();
        if (string.IsNullOrEmpty(ext) || !AllowedDocumentExtensions.Contains(ext))
            throw new ApiException($"File type '{ext}' is not permitted. Allowed: {string.Join(", ", AllowedDocumentExtensions)}");
    }

    public static void ValidateImage(IFormFile? file)
    {
        if (file == null || file.Length == 0)
            throw new ApiException("No image file provided.");

        if (file.Length > MaxImageSize)
            throw new ApiException($"Image size exceeds maximum allowed limit of {MaxImageSize / (1024 * 1024)} MB.");

        var ext = Path.GetExtension(file.FileName)?.ToLowerInvariant();
        if (string.IsNullOrEmpty(ext) || !AllowedImageExtensions.Contains(ext))
            throw new ApiException($"Image format '{ext}' is not permitted. Allowed: {string.Join(", ", AllowedImageExtensions)}");
    }

    public static string SanitizeFileName(string fileName)
    {
        var cleanName = Path.GetFileName(fileName);
        foreach (char c in Path.GetInvalidFileNameChars())
        {
            cleanName = cleanName.Replace(c, '_');
        }
        return cleanName;
    }
}
