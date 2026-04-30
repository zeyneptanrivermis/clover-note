using CleanArchitecture.Core.Entities.Interactions;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Interactions;

public class NoteBookmarkConfiguration : IEntityTypeConfiguration<NoteBookmark>
{
    public void Configure(EntityTypeBuilder<NoteBookmark> builder)
    {
        builder.ToTable("NoteBookmarks");

        builder.HasKey(x => new { x.UserId, x.NoteId });

        builder.Property(x => x.SavedAt)
            .HasDefaultValueSql("NOW()");

        builder
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder
            .HasOne(x => x.Note)
            .WithMany(n => n.Bookmarks)
            .HasForeignKey(x => x.NoteId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
