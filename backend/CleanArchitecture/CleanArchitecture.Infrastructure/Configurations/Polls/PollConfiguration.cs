using CleanArchitecture.Core.Entities.Polls;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Polls;

public class PollConfiguration : IEntityTypeConfiguration<Poll>
{
    public void Configure(EntityTypeBuilder<Poll> builder)
    {
        builder.ToTable("Polls");

        builder.Property(x => x.Question)
            .IsRequired()
            .HasMaxLength(500);

        builder
            .HasOne(x => x.Post)
            .WithOne(x => x.Poll)
            .HasForeignKey<Poll>(x => x.PostId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
