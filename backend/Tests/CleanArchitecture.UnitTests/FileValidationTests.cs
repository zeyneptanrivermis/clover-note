using System.IO;
using System.Text;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Infrastructure.Services.Storage;
using Microsoft.AspNetCore.Http;
using Moq;
using Xunit;

namespace CleanArchitecture.UnitTests;

public class FileValidationTests
{
    private static IFormFile CreateMockFormFile(string fileName, string contentType, byte[] content)
    {
        var fileMock = new Mock<IFormFile>();
        var ms = new MemoryStream(content);
        fileMock.Setup(f => f.FileName).Returns(fileName);
        fileMock.Setup(f => f.Length).Returns(content.Length);
        fileMock.Setup(f => f.ContentType).Returns(contentType);
        fileMock.Setup(f => f.OpenReadStream()).Returns(ms);
        return fileMock.Object;
    }

    [Fact]
    public void ValidateDocument_WithValidPdf_ShouldNotThrow()
    {
        var file = CreateMockFormFile("notes.pdf", "application/pdf", Encoding.UTF8.GetBytes("sample pdf content"));
        
        var exception = Record.Exception(() => FileValidationService.ValidateDocument(file));
        
        Assert.Null(exception);
    }

    [Fact]
    public void ValidateDocument_WithNullOrEmptyFile_ShouldThrowApiException()
    {
        Assert.Throws<ApiException>(() => FileValidationService.ValidateDocument(null));

        var emptyFile = CreateMockFormFile("empty.pdf", "application/pdf", []);
        Assert.Throws<ApiException>(() => FileValidationService.ValidateDocument(emptyFile));
    }

    [Fact]
    public void ValidateDocument_WithDisallowedExtension_ShouldThrowApiException()
    {
        var exeFile = CreateMockFormFile("virus.exe", "application/x-msdownload", Encoding.UTF8.GetBytes("malicious content"));
        
        Assert.Throws<ApiException>(() => FileValidationService.ValidateDocument(exeFile));
    }

    [Fact]
    public void ValidateImage_WithValidJpg_ShouldNotThrow()
    {
        var file = CreateMockFormFile("avatar.jpg", "image/jpeg", Encoding.UTF8.GetBytes("fake-image-bytes"));
        
        var exception = Record.Exception(() => FileValidationService.ValidateImage(file));
        
        Assert.Null(exception);
    }

    [Fact]
    public void SanitizeFileName_ShouldStripPathTraversal()
    {
        var dangerousName = "../../etc/passwd.pdf";
        
        var cleanName = FileValidationService.SanitizeFileName(dangerousName);
        
        Assert.DoesNotContain("..", cleanName);
        Assert.DoesNotContain("/", cleanName);
        Assert.DoesNotContain("\\", cleanName);
    }
}
