using CleanArchitecture.Core.Entities.Communities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Communities;

public class CommunityTagConfiguration : IEntityTypeConfiguration<CommunityTag>
{
    public void Configure(EntityTypeBuilder<CommunityTag> builder)
    {
        builder.ToTable("CommunityTags");

        builder.HasKey(x => new { x.CommunityId, x.TagId });

        builder.HasOne(x => x.Community)
            .WithMany()
            .HasForeignKey(x => x.CommunityId);

        builder.HasOne(x => x.Tag)
            .WithMany()
            .HasForeignKey(x => x.TagId);
    }
}
