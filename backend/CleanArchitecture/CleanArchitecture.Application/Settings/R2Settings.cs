namespace CleanArchitecture.Core.Settings;

public class R2Settings
{
    public string AccountId { get; set; } = string.Empty;
    public string AccessKeyId { get; set; } = string.Empty;
    public string SecretAccessKey { get; set; } = string.Empty;
    public string BucketName { get; set; } = "academic-notes";
    public string PublicDomain { get; set; } = string.Empty;
    public string ServiceUrl => !string.IsNullOrWhiteSpace(AccountId)
        ? $"https://{AccountId}.r2.cloudflarestorage.com"
        : string.Empty;
    public bool UseLocalStorageFallback => string.IsNullOrWhiteSpace(AccountId) || string.IsNullOrWhiteSpace(AccessKeyId);
}
