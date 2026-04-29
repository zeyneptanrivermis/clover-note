using System.Threading.Tasks;
using CleanArchitecture.Core.DTOs.Feed;
using CleanArchitecture.Core.Wrappers;

namespace CleanArchitecture.Core.Interfaces.Feed;

public interface IFeedService
{
    /// <summary>
    /// Takip edilen kullanıcıların notlarını en yeniden eskiye, batch'ler halinde döner.
    /// </summary>
    /// <param name="cursor">
    /// Önceki yanıttan gelen opaque cursor değeri.
    /// İlk istek için null bırakılır.
    /// </param>
    /// <param name="pageSize">Bir batch'te kaç not döneceği (varsayılan: 15, maks: 50).</param>
    Task<Response<FeedResponseDto>> GetFollowingFeedAsync(string? cursor, int pageSize = 15);
}
