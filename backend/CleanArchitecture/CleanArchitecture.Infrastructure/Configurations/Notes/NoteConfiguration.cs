using CleanArchitecture.Core.Entities.Notes;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Notes;

public class NoteConfiguration : IEntityTypeConfiguration<Note>
{
    public void Configure(EntityTypeBuilder<Note> builder)
    {
        builder.ToTable("Notes");

        builder.Property(x => x.Title)
            .IsRequired()
            .HasMaxLength(200);

        builder.HasIndex(x => x.CreatorId);
        builder.HasIndex(x => x.RepositoryId);
        builder.HasIndex(x => x.Visibility);

        builder
            .HasOne(x => x.Creator)
            .WithMany()
            .HasForeignKey(x => x.CreatorId)
            .OnDelete(DeleteBehavior.Restrict);

        builder
            .HasOne(x => x.Repository)
            .WithMany()
            .HasForeignKey(x => x.RepositoryId)
            .IsRequired(false)
            .OnDelete(DeleteBehavior.SetNull); 
    }
}
