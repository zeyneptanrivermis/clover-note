using System;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using CleanArchitecture.Infrastructure.Services.Storage;
using Microsoft.Extensions.Logging;
using Moq;
using Xunit;

namespace CleanArchitecture.Infrastructure.Tests
{
    public class LocalStorageServiceTests
    {
        private readonly LocalStorageService _storageService;

        public LocalStorageServiceTests()
        {
            var loggerMock = new Mock<ILogger<LocalStorageService>>();
            _storageService = new LocalStorageService(null, loggerMock.Object);
        }

        [Fact]
        public async Task UploadFileAsync_SavesFileAndReturnsPath()
        {
            var content = Encoding.UTF8.GetBytes("Test file contents");
            using var stream = new MemoryStream(content);
            var key = $"test/{Guid.NewGuid()}.txt";

            var resultUrl = await _storageService.UploadFileAsync(stream, key, "text/plain");

            Assert.NotNull(resultUrl);
            Assert.Contains("/uploads/", resultUrl);

            var exists = await _storageService.FileExistsAsync(key);
            Assert.True(exists);

            var deleted = await _storageService.DeleteFileAsync(key);
            Assert.True(deleted);
        }

        [Fact]
        public async Task UploadFileAsync_WithRelativePathTraversal_ThrowsUnauthorizedAccessException()
        {
            var content = Encoding.UTF8.GetBytes("Hacker payload");
            using var stream = new MemoryStream(content);
            var maliciousKey = "../../secret.txt";

            await Assert.ThrowsAsync<UnauthorizedAccessException>(async () =>
            {
                await _storageService.UploadFileAsync(stream, maliciousKey, "text/plain");
            });
        }
    }
}
