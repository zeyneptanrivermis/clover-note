using CleanArchitecture.Core.Entities.QA;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace CleanArchitecture.Infrastructure.Configurations.QA;

public class QaAnswerVoteConfiguration : IEntityTypeConfiguration<QaAnswerVote>
{
    public void Configure(EntityTypeBuilder<QaAnswerVote> builder)
    {
        builder.ToTable("QaAnswerVotes");

        builder.HasKey(x => new { x.UserId, x.AnswerId });
    }
}
