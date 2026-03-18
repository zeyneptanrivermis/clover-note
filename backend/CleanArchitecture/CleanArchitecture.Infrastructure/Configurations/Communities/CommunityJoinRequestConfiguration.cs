using CleanArchitecture.Core.Entities.Communities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Communities;

public class CommunityJoinRequestConfiguration : IEntityTypeConfiguration<CommunityJoinRequest>
{
    public void Configure(EntityTypeBuilder<CommunityJoinRequest> builder)
    {
        builder.ToTable("CommunityJoinRequests");

        builder
            .HasOne<Community>()
            .WithMany()
            .HasForeignKey(x => x.CommunityId);
    }
}
