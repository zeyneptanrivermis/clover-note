using CleanArchitecture.Core.Entities.Repositories;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Repositories;

public class RepositoryInvitationConfiguration : IEntityTypeConfiguration<RepositoryInvitation>
{
    public void Configure(EntityTypeBuilder<RepositoryInvitation> builder)
    {
        builder.ToTable("RepositoryInvitations");

        builder
            .HasOne(x => x.Repository)
            .WithMany(x => x.Invitations)
            .HasForeignKey(x => x.RepositoryId)
            .OnDelete(DeleteBehavior.Cascade);

        builder
            .HasOne(x => x.InvitedUser)
            .WithMany()
            .HasForeignKey(x => x.InvitedUserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder
            .HasOne(x => x.Inviter)
            .WithMany()
            .HasForeignKey(x => x.InvitedBy)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
