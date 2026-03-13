using CleanArchitecture.Core.Entities.Comments;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Comments;

public class InlineCommentConfiguration : IEntityTypeConfiguration<InlineComment>
{
    public void Configure(EntityTypeBuilder<InlineComment> builder)
    {
        builder.ToTable("InlineComments");

        builder.Property(x => x.Content)
            .IsRequired()
            .HasMaxLength(1000);

        builder
            .HasOne(x => x.Note)
            .WithMany()
            .HasForeignKey(x => x.NoteId)
            .OnDelete(DeleteBehavior.Restrict);

        builder
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
