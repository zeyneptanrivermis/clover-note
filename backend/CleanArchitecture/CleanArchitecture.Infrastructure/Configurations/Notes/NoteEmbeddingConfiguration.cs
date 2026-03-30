using CleanArchitecture.Core.Entities.Notes;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Notes;

public class NoteEmbeddingConfiguration : IEntityTypeConfiguration<NoteEmbedding>
{
    public void Configure(EntityTypeBuilder<NoteEmbedding> builder)
    {
        builder.ToTable("NoteEmbeddings");

        builder.HasKey(x => x.NoteVersionId);

        builder.Property(x => x.Embedding)
            .IsRequired()
            .HasMaxLength(4000);
    }
}
