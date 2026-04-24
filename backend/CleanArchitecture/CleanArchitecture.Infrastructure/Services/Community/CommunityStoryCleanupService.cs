using System;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace CleanArchitecture.Infrastructure.Services.Community;

public class CommunityStoryCleanupService : BackgroundService
{
    private readonly IServiceProvider _serviceProvider;
    private readonly ILogger<CommunityStoryCleanupService> _logger;

    public CommunityStoryCleanupService(IServiceProvider serviceProvider, ILogger<CommunityStoryCleanupService> logger)
    {
        _serviceProvider = serviceProvider;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation("Community Story Cleanup Service is starting.");

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                using (var scope = _serviceProvider.CreateScope())
                {
                    var dbContext = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
                    
                    var cutoffDate = DateTime.UtcNow.AddHours(-24);
                    
                    // Find communities where StoryUrl is set and it's older than 24 hours
                    // We assume StoryUrl was set at CreatedDate if we don't have a specific StorySetDate
                    // For better precision, we might need a StoryCreatedAt field, but let's use LastModified or CreatedDate for now.
                    var expiredStories = await dbContext.Communities
                        .Where(c => !string.IsNullOrEmpty(c.StoryUrl) && c.LastModified < cutoffDate)
                        .ToListAsync(stoppingToken);

                    if (expiredStories.Any())
                    {
                        foreach (var community in expiredStories)
                        {
                            community.StoryUrl = null;
                        }

                        await dbContext.SaveChangesAsync(stoppingToken);
                        _logger.LogInformation($"Cleaned up {expiredStories.Count} expired community stories.");
                    }
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error occurred while cleaning up community stories.");
            }

            // Wait for 1 hour before next run
            await Task.Delay(TimeSpan.FromHours(1), stoppingToken);
        }

        _logger.LogInformation("Community Story Cleanup Service is stopping.");
    }
}
