using CleanArchitecture.Core.Entities.Comments;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Comments;

public class CommentReportConfiguration : IEntityTypeConfiguration<CommentReport>
{
    public void Configure(EntityTypeBuilder<CommentReport> builder)
    {
        builder.ToTable("CommentReports");

        builder.Property(x => x.Reason)
            .IsRequired()
            .HasMaxLength(500);

        builder
            .HasOne<Comment>()
            .WithMany()
            .HasForeignKey(x => x.CommentId);
    }
}
