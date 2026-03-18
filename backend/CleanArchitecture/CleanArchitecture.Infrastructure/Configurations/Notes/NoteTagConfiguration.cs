using CleanArchitecture.Core.Entities.Notes;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Notes;

public class NoteTagConfiguration : IEntityTypeConfiguration<NoteTag>
{
    public void Configure(EntityTypeBuilder<NoteTag> builder)
    {
        builder.ToTable("NoteTags");

        builder.HasKey(x => new { x.NoteId, x.TagId });

        builder
            .HasOne(x => x.Note)
            .WithMany(x => x.Tags)
            .HasForeignKey(x => x.NoteId);

        builder
            .HasOne(x => x.Tag)
            .WithMany(x => x.NoteTags)
            .HasForeignKey(x => x.TagId);
    }
}
