using CleanArchitecture.Core.Entities.Repositories;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Repositories;

public class RepositoryConfiguration : IEntityTypeConfiguration<Repository>
{
    public void Configure(EntityTypeBuilder<Repository> builder)
    {
        builder.ToTable("Repositories");

        builder.Property(x => x.Name)
            .IsRequired()
            .HasMaxLength(200);

        builder.Property(x => x.Color)
            .HasMaxLength(7);

        builder
            .HasOne(x => x.Owner)
            .WithMany()
            .HasForeignKey(x => x.OwnerId)
            .OnDelete(DeleteBehavior.Restrict);
    
        builder
            .HasMany(x => x.Notes)
            .WithOne(n => n.Repository)
            .HasForeignKey(n => n.RepositoryId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
