using CleanArchitecture.Core.Entities.Profiles;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Profiles;

public class UserInterestConfiguration : IEntityTypeConfiguration<UserInterest>
{
    public void Configure(EntityTypeBuilder<UserInterest> builder)
    {
        builder.ToTable("UserInterests");

        builder.HasKey(x => new { x.UserId, x.InterestId });

        builder
            .HasOne(x => x.User)
            .WithMany(x => x.UserInterests)
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder
            .HasOne(x => x.Interest)
            .WithMany(x => x.UserInterests)
            .HasForeignKey(x => x.InterestId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
