using System;
using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Profile;
using CleanArchitecture.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace CleanArchitecture.WebApi.Controllers;

[Authorize]
[Route("api/[controller]")]
[ApiController]
public class ProfileController : ControllerBase
{
    private readonly IProfileService _profileService;
    private readonly IUserDataPurgeService _purgeService;

    public ProfileController(
        IProfileService profileService,
        IUserDataPurgeService purgeService)
    {
        _profileService = profileService;
        _purgeService = purgeService;
    }

    [HttpGet]
    public async Task<IActionResult> GetProfile()
    {
        return Ok(await _profileService.GetProfileAsync());
    }

    [HttpGet("{userIdOrUsername}")]
    public async Task<IActionResult> GetProfile(string userIdOrUsername)
    {
        return Ok(await _profileService.GetProfileAsync(userIdOrUsername));
    }

    [HttpPut]
    public async Task<IActionResult> UpdateProfile(UpdateProfileRequest request)
    {
        return Ok(await _profileService.UpdateProfileAsync(request));
    }

    [HttpPost("avatar")]
    public async Task<IActionResult> UploadAvatar(IFormFile file)
    {
        return Ok(await _profileService.UploadAvatarAsync(file));
    }

    [HttpPost("banner")]
    public async Task<IActionResult> UploadBanner(IFormFile file)
    {
        return Ok(await _profileService.UploadBannerAsync(file));
    }

    [HttpPut("interests")]
    public async Task<IActionResult> UpdateInterests(UpdateInterestsRequest request)
    {
        return Ok(await _profileService.UpdateInterestsAsync(request));
    }

    [HttpDelete("delete-user")]
    public async Task<IActionResult> DeleteUser()
    {
        return Ok(await _profileService.DeleteUserAsync());
    }

    [HttpPost("hard-delete-expired")]
    [Authorize(Roles = "SuperAdmin")] // GDPR hard-delete: yalnızca SuperAdmin tetikleyebilir
    public async Task<IActionResult> ProcessScheduledHardDeletes()
    {
        return Ok(await _purgeService.ProcessScheduledHardDeletesAsync());
    }
    
    [HttpGet("interests")]
    public async Task<IActionResult> GetInterests()
    {
        return Ok(await _profileService.GetInterestsAsync());
    }

    [HttpGet("default-avatars")]
    public async Task<IActionResult> GetDefaultAvatars()
    {
        return Ok(await _profileService.GetDefaultAvatarsAsync());
    }

    [HttpPost("set-default-avatar")]
    public async Task<IActionResult> SetDefaultAvatar(SetDefaultAvatarRequest request)
    {
        return Ok(await _profileService.SetDefaultAvatarAsync(request.AvatarUrl));
    }

    [HttpGet("default-banners")]
    public async Task<IActionResult> GetDefaultBanners()
    {
        return Ok(await _profileService.GetDefaultBannersAsync());
    }

    [HttpPost("set-default-banner")]
    public async Task<IActionResult> SetDefaultBanner(SetDefaultBannerRequest request)
    {
        return Ok(await _profileService.SetDefaultBannerAsync(request.BannerUrl));
    }
}
