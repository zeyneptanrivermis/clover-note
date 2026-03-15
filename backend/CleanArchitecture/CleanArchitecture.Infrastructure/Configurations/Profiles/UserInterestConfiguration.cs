using CleanArchitecture.Core.Entities.Profiles;
using CleanArchitecture.Core.Enums;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Profiles;

public class UserInterestConfiguration : IEntityTypeConfiguration<UserInterest>
{
    public void Configure(EntityTypeBuilder<UserInterest> builder)
    {
        builder.ToTable("UserInterests");

        builder.HasKey(x => new { x.UserId, x.Interest });

        builder.Property(x => x.Interest)
            .HasConversion<int>()
            .IsRequired();

        builder.HasOne(x => x.User)
            .WithMany(x => x.UserInterests)
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}