using CleanArchitecture.Core.Entities.Posts;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.Posts;

public class PostLikeConfiguration : IEntityTypeConfiguration<PostLike>
{
    public void Configure(EntityTypeBuilder<PostLike> builder)
    {
        builder.ToTable("PostLikes");

        builder.HasKey(x => new { x.UserId, x.PostId });

        builder
            .HasOne(x => x.Post)
            .WithMany()
            .HasForeignKey(x => x.PostId);
    }
}
