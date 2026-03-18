using CleanArchitecture.Core.Entities.Posts;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Posts;

public class PostReportConfiguration : IEntityTypeConfiguration<PostReport>
{
    public void Configure(EntityTypeBuilder<PostReport> builder)
    {
        builder.ToTable("PostReports");

        builder.Property(x => x.Reason)
            .IsRequired()
            .HasMaxLength(500);

        builder
            .HasOne<Post>()
            .WithMany()
            .HasForeignKey(x => x.PostId);
    }
}
