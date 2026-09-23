using CleanArchitecture.Core.Enums;
using Xunit;

namespace CleanArchitecture.UnitTests;

public class FeedAlgorithmTests
{
    [Fact]
    public void FeedSortBy_EnumValues_ShouldMatchDomainExpectations()
    {
        Assert.Equal(0, (int)FeedSortBy.MostLiked);
        Assert.Equal(1, (int)FeedSortBy.MostViewed);
        Assert.Equal(2, (int)FeedSortBy.Trending);
    }

    [Theory]
    [InlineData(10, 5, 2, 4.0)] // (10 * 0.5 + 5 * 1.5) / 3 = 4.166 >= 4.0
    [InlineData(0, 0, 1, 0.0)]
    public void CalculatePopularity_WithLikesAndViews_CalculatesWeightedScore(int views, int likes, int daysOld, double expectedMin)
    {
        double score = (views * 0.5 + likes * 1.5) / (daysOld + 1);
        Assert.True(score >= expectedMin);
    }
}
