using System;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using Moq;
using Xunit;

namespace CleanArchitecture.Infrastructure.Tests
{
    public class DbContextTests
    {
        private readonly Mock<IDateTimeService> _dateTimeService;
        private readonly Mock<IAuthenticatedUserService> _authenticatedUserService;

        public DbContextTests()
        {
            _dateTimeService = new Mock<IDateTimeService>();
            _dateTimeService.Setup(d => d.NowUtc).Returns(DateTime.UtcNow);
            _authenticatedUserService = new Mock<IAuthenticatedUserService>();
            _authenticatedUserService.Setup(u => u.UserId).Returns("test-user-id");
        }

        private ApplicationDbContext CreateContext()
        {
            var options = new DbContextOptionsBuilder<ApplicationDbContext>()
                .UseInMemoryDatabase(Guid.NewGuid().ToString())
                .Options;

            return new ApplicationDbContext(options, _dateTimeService.Object, _authenticatedUserService.Object);
        }

        [Fact]
        public async Task SaveChangesAsync_AutomaticallySetsAuditFields()
        {
            using var context = CreateContext();

            var note = new Note
            {
                Title = "Physics Mechanics",
                Description = "Newton laws notes",
                FileType = "pdf",
                FileUrl = "https://example.com/test.pdf"
            };

            context.Notes.Add(note);
            await context.SaveChangesAsync();

            Assert.Equal("test-user-id", note.CreatedBy);
            Assert.True(note.Created > DateTime.MinValue);
        }

        [Fact]
        public async Task SoftDelete_QueryFilter_HidesDeletedRecords()
        {
            using var context = CreateContext();

            var note = new Note
            {
                Title = "Active Note",
                Description = "Visible note",
                FileType = "pdf",
                FileUrl = "https://example.com/test1.pdf",
                DeletedAt = null
            };

            var deletedNote = new Note
            {
                Title = "Deleted Note",
                Description = "Should be hidden",
                FileType = "pdf",
                FileUrl = "https://example.com/test2.pdf",
                DeletedAt = DateTime.UtcNow
            };

            context.Notes.AddRange(note, deletedNote);
            await context.SaveChangesAsync();

            var visibleNotes = await context.Notes.ToListAsync();

            Assert.Single(visibleNotes);
            Assert.Equal("Active Note", visibleNotes.First().Title);
        }
    }
}