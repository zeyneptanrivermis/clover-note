using CleanArchitecture.Core.Entities.Collections;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Collections;

public class UserPinnedNoteConfiguration : IEntityTypeConfiguration<UserPinnedNote>
{
    public void Configure(EntityTypeBuilder<UserPinnedNote> builder)
    {
        builder.ToTable("UserPinnedNotes");

        builder.HasKey(x => new { x.UserId, x.NoteId });

        builder
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId);

        builder
            .HasOne(x => x.Note)
            .WithMany()
            .HasForeignKey(x => x.NoteId);
    }
}
