using System;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Settings;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Infrastructure.Services;
using CleanArchitecture.Infrastructure.Services.profile;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;
using Moq;
using Xunit;

namespace CleanArchitecture.Infrastructure.Tests;

public class UserAccountAndPushTokenTests
{
    private readonly Mock<IDateTimeService> _dateTimeService;
    private readonly Mock<IAuthenticatedUserService> _authenticatedUserService;

    public UserAccountAndPushTokenTests()
    {
        _dateTimeService = new Mock<IDateTimeService>();
        _dateTimeService.Setup(x => x.NowUtc).Returns(DateTime.UtcNow);

        _authenticatedUserService = new Mock<IAuthenticatedUserService>();
        _authenticatedUserService.Setup(x => x.UserId).Returns("test-identity-id");
    }

    private ApplicationDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
            .Options;

        return new ApplicationDbContext(options, _dateTimeService.Object, _authenticatedUserService.Object);
    }

    [Fact]
    public async Task PushNotificationService_RegisterDevice_PersistsToPushTokensTable()
    {
        using var context = CreateContext();

        var user = new User
        {
            Id = Guid.NewGuid(),
            Name = "John",
            Surname = "Doe",
            IdentityId = "test-identity-id",
            IsActive = true
        };
        context.AppUsers.Add(user);
        await context.SaveChangesAsync();

        var configMock = new Mock<IConfiguration>();
        var hubOptions = Options.Create(new NotificationHubSettings());
        var fbOptions = Options.Create(new FirebaseSettings());

        var pushService = new PushNotificationService(
            context,
            NullLogger<PushNotificationService>.Instance,
            configMock.Object,
            hubOptions,
            fbOptions);

        var tokenStr = "sample-fcm-device-token-123";
        var response = await pushService.RegisterDeviceAsync(user.IdentityId, tokenStr, PlatformType.Android);

        Assert.True(response.Succeeded);
        var storedToken = await context.PushTokens.FirstOrDefaultAsync(pt => pt.Token == tokenStr);
        Assert.NotNull(storedToken);
        Assert.Equal(user.Id, storedToken.UserId);
        Assert.Equal(PlatformType.Android, storedToken.Platform);
    }

    [Fact]
    public async Task PushNotificationService_UnregisterDevice_RemovesFromPushTokensTable()
    {
        using var context = CreateContext();

        var user = new User
        {
            Id = Guid.NewGuid(),
            Name = "Jane",
            Surname = "Doe",
            IdentityId = "test-identity-2",
            IsActive = true
        };
        context.AppUsers.Add(user);

        var tokenStr = "sample-token-to-remove";
        context.PushTokens.Add(new PushToken
        {
            UserId = user.Id,
            Token = tokenStr,
            Platform = PlatformType.iOS
        });
        await context.SaveChangesAsync();

        var configMock = new Mock<IConfiguration>();
        var hubOptions = Options.Create(new NotificationHubSettings());
        var fbOptions = Options.Create(new FirebaseSettings());

        var pushService = new PushNotificationService(
            context,
            NullLogger<PushNotificationService>.Instance,
            configMock.Object,
            hubOptions,
            fbOptions);

        var unregisterResponse = await pushService.UnregisterDeviceAsync(user.IdentityId, tokenStr);

        Assert.True(unregisterResponse.Succeeded);
        var remainingToken = await context.PushTokens.FirstOrDefaultAsync(pt => pt.Token == tokenStr);
        Assert.Null(remainingToken);
    }

    [Fact]
    public async Task ProfileService_DeleteUser_Sets15DayGracePeriodAndRevokesTokens()
    {
        using var context = CreateContext();

        var user = new User
        {
            Id = Guid.NewGuid(),
            Name = "Alex",
            Surname = "Smith",
            IdentityId = "test-identity-id",
            IsActive = true,
            Profile = new CleanArchitecture.Core.Entities.UserProfile
            {
                Bio = "Student",
                AvatarUrl = "https://example.com/avatar.png"
            }
        };
        context.AppUsers.Add(user);

        // Add refresh token and push token
        var refreshToken = new RefreshToken
        {
            UserId = user.Id,
            Token = "active-refresh-token",
            ExpiresAt = DateTime.UtcNow.AddDays(7),
            IsRevoked = false
        };
        context.RefreshTokens.Add(refreshToken);

        var pushToken = new PushToken
        {
            UserId = user.Id,
            Token = "active-push-token",
            Platform = PlatformType.Android
        };
        context.PushTokens.Add(pushToken);

        await context.SaveChangesAsync();

        var blobMock = new Mock<IBlobService>();
        var profileService = new ProfileService(context, _authenticatedUserService.Object, blobMock.Object);

        var response = await profileService.DeleteUserAsync();

        Assert.True(response.Succeeded);
        
        // Fetch user ignoring query filters
        var deactivatedUser = await context.AppUsers.IgnoreQueryFilters().FirstOrDefaultAsync(u => u.Id == user.Id);
        Assert.NotNull(deactivatedUser);
        Assert.False(deactivatedUser.IsActive);
        Assert.NotNull(deactivatedUser.DeletedAt);
        Assert.NotNull(deactivatedUser.ScheduledHardDeleteAt);
        Assert.True(deactivatedUser.ScheduledHardDeleteAt > DateTime.UtcNow.AddDays(14));

        // Verify refresh token revoked
        var storedRefreshToken = await context.RefreshTokens.FirstOrDefaultAsync(rt => rt.UserId == user.Id);
        Assert.NotNull(storedRefreshToken);
        Assert.True(storedRefreshToken.IsRevoked);

        // Verify push tokens deleted
        var remainingPushTokens = await context.PushTokens.Where(pt => pt.UserId == user.Id).ToListAsync();
        Assert.Empty(remainingPushTokens);
    }
}
