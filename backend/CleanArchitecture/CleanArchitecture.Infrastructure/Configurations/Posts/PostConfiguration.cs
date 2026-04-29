using CleanArchitecture.Core.Entities.Posts;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Posts;

public class PostConfiguration : IEntityTypeConfiguration<Post>
{
    public void Configure(EntityTypeBuilder<Post> builder)
    {
        builder.ToTable("Posts");

        builder.Property(x => x.Title)
            .IsRequired()
            .HasMaxLength(300);

        builder.Property(x => x.Content)
            .HasMaxLength(5000);

        builder.Property(x => x.PostType)
            .IsRequired()
            .HasMaxLength(50);

        builder
            .HasOne(x => x.Community)
            .WithMany()
            .HasForeignKey(x => x.CommunityId)
            .IsRequired(false)
            .OnDelete(DeleteBehavior.SetNull);

        builder
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder
            .HasOne(x => x.LinkedNote)
            .WithMany()
            .HasForeignKey(x => x.LinkedNoteId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
