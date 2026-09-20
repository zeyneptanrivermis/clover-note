#nullable enable
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Social;
using CleanArchitecture.Core.Entities.Social;
using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;

namespace CleanArchitecture.Infrastructure.Services;

public class FollowService : IFollowService
{
    private readonly ApplicationDbContext _dbContext;
    private readonly IAuthenticatedUserService _authenticatedUser;
    private readonly INotificationService _notificationService;
    private readonly IRealTimeNotifier _realTimeNotifier;
    private readonly IPushNotificationService _pushNotificationService;

    public FollowService(
        ApplicationDbContext dbContext,
        IAuthenticatedUserService authenticatedUser,
        INotificationService notificationService,
        IRealTimeNotifier realTimeNotifier,
        IPushNotificationService pushNotificationService)
    {
        _dbContext = dbContext;
        _authenticatedUser = authenticatedUser;
        _notificationService = notificationService;
        _realTimeNotifier = realTimeNotifier;
        _pushNotificationService = pushNotificationService;
    }

    private async Task<Core.Entities.Auth.User?> GetCurrentUserAsync()
    {
        return await _dbContext.AppUsers
            .Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.IdentityId == _authenticatedUser.UserId);
    }

    public async Task<Response<object>> FollowAsync(Guid targetUserId)
    {
        var currentUser = await GetCurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        if (currentUser.Id == targetUserId)
            return new Response<object>("You cannot follow yourself.");

        // Hedef kullanıcı var mı kontrol et
        var targetUser = await _dbContext.AppUsers
            .Include(u => u.Profile)
            .FirstOrDefaultAsync(u => u.Id == targetUserId);

        if (targetUser == null)
            return new Response<object>("Target user not found.");

        // Zaten takip ediyor mu?
        var existingFollow = await _dbContext.Follows
            .FirstOrDefaultAsync(f => f.FollowerId == currentUser.Id && f.FollowingId == targetUserId);

        if (existingFollow != null)
            return new Response<object>("Already following this user.");

        // Hedef kullanıcının profilini kontrol et (Gizli ise Pending, değilse Following)
        var isPending = targetUser.Profile?.IsPrivate ?? false;
        var status = isPending ? CleanArchitecture.Core.Enums.FollowStatus.Pending : CleanArchitecture.Core.Enums.FollowStatus.Following;

        // Follow oluştur
        var follow = new Follow
        {
            FollowerId = currentUser.Id,
            FollowingId = targetUserId,
            Status = status,
            CreatedAt = DateTime.UtcNow
        };

        _dbContext.Follows.Add(follow);
        await _dbContext.SaveChangesAsync();

        // Bildirim oluştur (Sadece takip ediliyorsa veya istek atıldıysa)
        await _notificationService.CreateNotificationAsync(
            userId: targetUserId,
            actorId: currentUser.Id,
            type: status == CleanArchitecture.Core.Enums.FollowStatus.Pending ? "follow_request" : "follow",
            title: status == CleanArchitecture.Core.Enums.FollowStatus.Pending 
                ? $"{currentUser.Name} sana takip isteği gönderdi" 
                : $"{currentUser.Name} {currentUser.Surname} seni takip etmeye başladı",
            message: null,
            referenceType: "User",
            referenceId: currentUser.Id
        );

        // Azure Push Notification gönder
        await _pushNotificationService.SendPushNotificationAsync(
            userId: targetUserId.ToString(),
            title: status == CleanArchitecture.Core.Enums.FollowStatus.Pending ? "Yeni Takip İsteği" : "Yeni Takipçi",
            message: status == CleanArchitecture.Core.Enums.FollowStatus.Pending 
                ? $"{currentUser.Name} sana bir takip isteği gönderdi." 
                : $"{currentUser.Name} {currentUser.Surname} seni takip etmeye başladı."
        );

        // Follow durumunu hesapla
        var followerCount = await _dbContext.Follows.CountAsync(f => f.FollowingId == targetUserId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);
        var followingCount = await _dbContext.Follows.CountAsync(f => f.FollowerId == targetUserId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);

        var statusDto = new FollowStatusDto
        {
            UserId = targetUserId,
            IsFollowing = status == CleanArchitecture.Core.Enums.FollowStatus.Following,
            Status = status,
            FollowerCount = followerCount,
            FollowingCount = followingCount
        };

        // Hedef kullanıcıya SignalR ile follow durumu değişikliğini bildir
        await _realTimeNotifier.SendToUserAsync(targetUser.IdentityId, "FollowStatusChanged", statusDto);

        return new Response<object>(statusDto, status == CleanArchitecture.Core.Enums.FollowStatus.Pending ? "Follow request sent." : "Successfully followed.");
    }

    public async Task<Response<object>> UnfollowAsync(Guid targetUserId)
    {
        var currentUser = await GetCurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var follow = await _dbContext.Follows
            .AsTracking()
            .FirstOrDefaultAsync(f => f.FollowerId == currentUser.Id && f.FollowingId == targetUserId);

        if (follow == null)
            return new Response<object>("You are not following this user.");

        _dbContext.Follows.Remove(follow);
        await _dbContext.SaveChangesAsync();

        var followerCount = await _dbContext.Follows.CountAsync(f => f.FollowingId == targetUserId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);
        var followingCount = await _dbContext.Follows.CountAsync(f => f.FollowerId == targetUserId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);

        var statusDto = new FollowStatusDto
        {
            UserId = targetUserId,
            IsFollowing = false,
            FollowerCount = followerCount,
            FollowingCount = followingCount
        };

        // Hedef kullanıcıya SignalR ile follow durumu değişikliğini bildir
        var targetUser = await _dbContext.AppUsers
            .FirstOrDefaultAsync(u => u.Id == targetUserId);
        if (targetUser != null)
        {
            await _realTimeNotifier.SendToUserAsync(targetUser.IdentityId, "FollowStatusChanged", statusDto);
        }

        return new Response<object>(statusDto, "Successfully unfollowed.");
    }

    public async Task<Response<List<object>>> GetFollowersAsync(Guid userId)
    {
        var currentUser = await GetCurrentUserAsync();

        var followers = await (from f in _dbContext.Follows
                              join identity in _dbContext.Users on f.Follower.IdentityId equals identity.Id
                              where f.FollowingId == userId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following
                              select new FollowUserDto
                              {
                                  UserId = f.FollowerId,
                                  FullName = f.Follower.Name + " " + f.Follower.Surname,
                                  UserName = identity.UserName,
                                  AvatarUrl = f.Follower.Profile != null ? f.Follower.Profile.AvatarUrl : null,
                                  IsFollowing = currentUser != null && _dbContext.Follows.Any(
                                      ff => ff.FollowerId == currentUser.Id && ff.FollowingId == f.FollowerId && ff.Status == CleanArchitecture.Core.Enums.FollowStatus.Following),
                                  IsPending = currentUser != null && _dbContext.Follows.Any(
                                      ff => ff.FollowerId == currentUser.Id && ff.FollowingId == f.FollowerId && ff.Status == CleanArchitecture.Core.Enums.FollowStatus.Pending)
                              }).ToListAsync();

        return new Response<List<object>>(followers.Cast<object>().ToList());
    }

    public async Task<Response<List<object>>> GetFollowingAsync(Guid userId)
    {
        var currentUser = await GetCurrentUserAsync();

        var following = await (from f in _dbContext.Follows
                              join identity in _dbContext.Users on f.Following.IdentityId equals identity.Id
                              where f.FollowerId == userId && (f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following || (currentUser != null && currentUser.Id == userId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Pending))
                              select new FollowUserDto
                              {
                                  UserId = f.FollowingId,
                                  FullName = f.Following.Name + " " + f.Following.Surname,
                                  UserName = identity.UserName,
                                  AvatarUrl = f.Following.Profile != null ? f.Following.Profile.AvatarUrl : null,
                                  IsFollowing = currentUser != null && _dbContext.Follows.Any(
                                      ff => ff.FollowerId == currentUser.Id && ff.FollowingId == f.FollowingId && ff.Status == CleanArchitecture.Core.Enums.FollowStatus.Following),
                                  IsPending = currentUser != null && _dbContext.Follows.Any(
                                      ff => ff.FollowerId == currentUser.Id && ff.FollowingId == f.FollowingId && ff.Status == CleanArchitecture.Core.Enums.FollowStatus.Pending)
                              }).ToListAsync();

        return new Response<List<object>>(following.Cast<object>().ToList());
    }

    public async Task<Response<object>> RemoveFollowerAsync(Guid followerId)
    {
        var currentUser = await GetCurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var follow = await _dbContext.Follows
            .AsTracking()
            .FirstOrDefaultAsync(f => f.FollowerId == followerId && f.FollowingId == currentUser.Id);

        if (follow == null)
            return new Response<object>("Follower relationship not found.");

        _dbContext.Follows.Remove(follow);
        await _dbContext.SaveChangesAsync();

        var followerCount = await _dbContext.Follows.CountAsync(f => f.FollowingId == currentUser.Id && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);
        var followingCount = await _dbContext.Follows.CountAsync(f => f.FollowerId == currentUser.Id && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);

        var statusDto = new FollowStatusDto
        {
            UserId = currentUser.Id,
            IsFollowing = false,
            Status = CleanArchitecture.Core.Enums.FollowStatus.None,
            FollowerCount = followerCount,
            FollowingCount = followingCount
        };

        return new Response<object>(statusDto, "Follower removed successfully.");
    }

    public async Task<Response<List<object>>> GetPendingRequestsAsync()
    {
        var currentUser = await GetCurrentUserAsync();
        if (currentUser == null)
            return new Response<List<object>>("User not found.");

        var pending = await (from f in _dbContext.Follows
                             join identity in _dbContext.Users on f.Follower.IdentityId equals identity.Id
                             where f.FollowingId == currentUser.Id && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Pending
                             select new FollowUserDto
                             {
                                 UserId = f.FollowerId,
                                 FullName = f.Follower.Name + " " + f.Follower.Surname,
                                 UserName = identity.UserName,
                                 AvatarUrl = f.Follower.Profile != null ? f.Follower.Profile.AvatarUrl : null
                             }).ToListAsync();

        return new Response<List<object>>(pending.Cast<object>().ToList());
    }

    public async Task<Response<object>> AcceptFollowRequestAsync(Guid requesterId)
    {
        var currentUser = await GetCurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var follow = await _dbContext.Follows
            .AsTracking()
            .FirstOrDefaultAsync(f => f.FollowerId == requesterId && f.FollowingId == currentUser.Id && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Pending);

        if (follow == null)
            return new Response<object>("Follow request not found.");

        follow.Status = CleanArchitecture.Core.Enums.FollowStatus.Following;
        await _dbContext.SaveChangesAsync();

        // Kabul edildiğine dair bildirim gönder
        var requester = await _dbContext.AppUsers.Include(u => u.Profile).FirstOrDefaultAsync(u => u.Id == requesterId);
        if (requester != null)
        {
            await _notificationService.CreateNotificationAsync(
                userId: requesterId,
                actorId: currentUser.Id,
                type: "follow_accepted",
                title: $"{currentUser.Name} {currentUser.Surname} takip isteğini kabul etti",
                message: null,
                referenceType: "User",
                referenceId: currentUser.Id
            );
        }

        return new Response<object>(true, "Follow request accepted.");
    }

    public async Task<Response<object>> RejectFollowRequestAsync(Guid requesterId)
    {
        var currentUser = await GetCurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var follow = await _dbContext.Follows
            .AsTracking()
            .FirstOrDefaultAsync(f => f.FollowerId == requesterId && f.FollowingId == currentUser.Id && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Pending);

        if (follow == null)
            return new Response<object>("Follow request not found.");

        _dbContext.Follows.Remove(follow);
        await _dbContext.SaveChangesAsync();

        return new Response<object>(true, "Follow request rejected.");
    }

    public async Task<Response<object>> GetFollowStatusAsync(Guid targetUserId)
    {
        var currentUser = await GetCurrentUserAsync();
        if (currentUser == null)
            return new Response<object>("User not found.");

        var follow = await _dbContext.Follows
            .FirstOrDefaultAsync(f => f.FollowerId == currentUser.Id && f.FollowingId == targetUserId);

        var isFollowing = follow?.Status == CleanArchitecture.Core.Enums.FollowStatus.Following;
        var currentStatus = follow?.Status ?? CleanArchitecture.Core.Enums.FollowStatus.None;

        var followerCount = await _dbContext.Follows.CountAsync(f => f.FollowingId == targetUserId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);
        var followingCount = await _dbContext.Follows.CountAsync(f => f.FollowerId == targetUserId && f.Status == CleanArchitecture.Core.Enums.FollowStatus.Following);

        var statusDto = new FollowStatusDto
        {
            UserId = targetUserId,
            IsFollowing = isFollowing,
            Status = currentStatus,
            FollowerCount = followerCount,
            FollowingCount = followingCount
        };

        return new Response<object>(statusDto);
    }
}
