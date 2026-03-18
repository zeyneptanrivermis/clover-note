using CleanArchitecture.Core.Entities.Collections;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Collections;

public class CollectionNoteConfiguration : IEntityTypeConfiguration<CollectionNote>
{
    public void Configure(EntityTypeBuilder<CollectionNote> builder)
    {
        builder.ToTable("CollectionNotes");

        builder.HasKey(x => new { x.CollectionId, x.NoteId });

        builder
            .HasOne(x => x.Collection)
            .WithMany(x => x.Notes)
            .HasForeignKey(x => x.CollectionId);

        builder
            .HasOne(x => x.Note)
            .WithMany()
            .HasForeignKey(x => x.NoteId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
