using CleanArchitecture.Core.Entities.Communities;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Communities;

public class CommunityInvitationConfiguration : IEntityTypeConfiguration<CommunityInvitation>
{
    public void Configure(EntityTypeBuilder<CommunityInvitation> builder)
    {
        builder.ToTable("CommunityInvitations");

        builder
            .HasOne<Community>()
            .WithMany()
            .HasForeignKey(x => x.CommunityId);
    }
}
