using CleanArchitecture.Core.Entities.QA;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.QA;

public class QaAnswerConfiguration : IEntityTypeConfiguration<QaAnswer>
{
    public void Configure(EntityTypeBuilder<QaAnswer> builder)
    {
        builder.ToTable("QaAnswers");

        builder.Property(x => x.Content)
            .IsRequired()
            .HasMaxLength(5000);

        builder
            .HasOne(x => x.Post)
            .WithMany()
            .HasForeignKey(x => x.PostId)
            .OnDelete(DeleteBehavior.Cascade);

        builder
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
