namespace CleanArchitecture.Core.Settings;

public class SupabaseSettings
{
    public string Url { get; set; } = string.Empty;
    public string AnonKey { get; set; } = string.Empty;
    public string AvatarsBucket { get; set; } = "default-avatars";
    public string BannersBucket { get; set; } = "default-banners";
}
