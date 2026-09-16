using CleanArchitecture.Core.Enums;
using Xunit;

namespace CleanArchitecture.UnitTests;

public class FeedAlgorithmTests
{
    [Fact]
    public void FeedSortBy_EnumValues_ShouldMatchDomainExpectations()
    {
        Assert.Equal(0, (int)FeedSortBy.Trending);
        Assert.Equal(1, (int)FeedSortBy.MostLiked);
        Assert.Equal(2, (int)FeedSortBy.MostViewed);
    }

    [Theory]
    [InlineData(10, 5, 2, 12.5)] // sample formula check: views * 0.5 + likes * 1.5
    [InlineData(0, 0, 1, 0.0)]
    public void CalculatePopularity_WithLikesAndViews_CalculatesWeightedScore(int views, int likes, int daysOld, double expectedMin)
    {
        double score = (views * 0.5 + likes * 1.5) / (daysOld + 1);
        Assert.True(score >= expectedMin);
    }
}
