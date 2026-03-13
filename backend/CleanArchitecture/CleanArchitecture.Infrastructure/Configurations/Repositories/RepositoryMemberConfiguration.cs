using CleanArchitecture.Core.Entities.Repositories;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Repositories;

public class RepositoryMemberConfiguration : IEntityTypeConfiguration<RepositoryMember>
{
    public void Configure(EntityTypeBuilder<RepositoryMember> builder)
    {
        builder.ToTable("RepositoryMembers");

        builder.HasKey(x => new { x.RepositoryId, x.UserId });

        builder
            .HasOne(x => x.Repository)
            .WithMany(x => x.Members)
            .HasForeignKey(x => x.RepositoryId)
            .OnDelete(DeleteBehavior.Cascade);

        builder
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
