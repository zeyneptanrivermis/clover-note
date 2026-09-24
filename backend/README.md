# CloverNote — Backend Mimari, Geliştirici ve Entegrasyon Rehberi

**CloverNote Backend**, üniversite öğrencileri ve akademisyenler için not paylaşımı, topluluk yönetimi, etkileşimli akış, anketler ve gerçek zamanlı iletişimi sağlayan modern bir platformdur. 

Bu belge; backend mimarisini, katmanların dosya yapısını, **Application Katmanı** tasarımını, **Supabase PostgreSQL** migration yönetimini ve geliştirici komutlarını eksiksiz olarak açıklamaktadır.

---

## 📑 İçindekiler
1. [Mimari Genel Bakış (Clean Architecture)](#1-mimari-genel-bakış-clean-architecture)
2. [Detaylı Dosya ve Dizin Yapısı](#2-detaylı-dosya-ve-dizin-yapısı)
3. [Application Katmanı Mimarisi ve Bileşenleri (CleanArchitecture.Application)](#3-application-katmanı-mimarisi-ve-bileşenleri-cleanarchitectureapplication)
4. [Supabase Veritabanı ve Migration Yönetimi](#4-supabase-veritabanı-ve-migration-yönetimi)
5. [Derleme, Test ve Yerel Çalıştırma Komutları](#5-derleme-test-ve-yerel-çalıştırma-komutları)

---

## 1. Mimari Genel Bakış (Clean Architecture)

Proje, bağımlılıkların yalnızca içe doğru aktığı **Clean Architecture (Onion / Hexagonal)** prensiplerine göre yapılandırılmıştır:

```
                      ┌─────────────────────────────────────────┐
                      │        CleanArchitecture.WebApi         │
                      │  (Controllers, Hubs, Middlewares, API)  │
                      └───────────────────┬─────────────────────┘
                                          │
                                          ▼
                      ┌─────────────────────────────────────────┐
                      │       CleanArchitecture.Application     │
                      │  (Entities, DTOs, Interfaces, Enums)    │
                      └───────────────────▲─────────────────────┘
                                          │
                                          │
                      ┌───────────────────┴─────────────────────┐
                      │      CleanArchitecture.Infrastructure   │
                      │ (EF Core, Supabase Npgsql, FCM, Mail)   │
                      └─────────────────────────────────────────┘
```

- **Domain & Application Layer (`CleanArchitecture.Core`):** Harici kütüphanelerden ve veritabanı sürücülerinden tamamen bağımsızdır. Varlıklar (Entities), arayüz sözleşmeleri (Interfaces), veri transfer nesneleri (DTOs) ve domain kuralları bu katmandadır.
- **Infrastructure Layer (`CleanArchitecture.Infrastructure`):** Veritabanı erişimi (EF Core 8 / PostgreSQL), Firebase Admin SDK, MailKit SMTP, Supabase/Local Storage dosya saklama servisleri ve iş mantığı implementasyonlarını barındırır.
- **Presentation / API Layer (`CleanArchitecture.WebApi`):** REST API Controller'ları, SignalR WebSocket Hub'ları, Middleware'ler ve bağımlılık enjeksiyonu başlangıç noktası (`Program.cs`) buradadır.

---

## 2. Detaylı Dosya ve Dizin Yapısı

```
clover-note/backend/
├── CleanArchitecture.sln                                # Visual Studio / Rider / .NET Solution dosyası
├── BACKEND_AUDIT_REPORT.md                              # Kapsamlı güvenlik, performans ve mimari denetim raporu (v2.0)
├── clover-note-firebase-adminsdk-fbsvc-f8d490ca0b.json # Firebase Admin SDK Service Account gizli anahtarı
├── README.md                                            # Bu teknik kılavuz
│
├── CleanArchitecture/
│   ├── CleanArchitecture.Application/                   # 1. CORE / APPLICATION KATMANI
│   │   ├── CleanArchitecture.Core.csproj
│   │   ├── ServiceExtensions.cs                         # FluentValidation DI kayıtları
│   │   ├── Validators/                                  # FluentValidation iş kuralları ve şema doğrulayıcıları
│   │   │   ├── Account/                                 # RegisterRequestValidator, AuthenticationRequestValidator
│   │   │   ├── Notes/                                   # CreateNoteDtoValidator
│   │   │   ├── Posts/                                   # CreatePostDtoValidator
│   │   │   └── Admin/                                   # AdminRequestValidators
│   │   ├── DTOs/                                        # İstek ve yanıt veri transfer nesneleri
│   │   │   ├── Account/                                 # Giriş, kayıt, OTP doğrulama (OtpRequests.cs), şifre sıfırlama DTO'ları
│   │   │   ├── Admin/                                   # Admin paneli kullanıcı yönetimi, istatistik ve rapor DTO'ları
│   │   │   ├── Notes/                                   # Not oluşturma, güncelleme, filtreleme, versiyon DTO'ları
│   │   │   ├── Posts/                                   # Gönderi, anket, yorum DTO'ları
│   │   │   ├── Community/                               # Topluluk, üye, kural, davetiye DTO'ları
│   │   │   ├── Repository/                              # Ders repoları, üyeler ve not ilişkileri
│   │   │   ├── Calendar/                                # Etkinlik ve hatırlatıcı DTO'ları
│   │   │   ├── QA/                                      # Soru, cevap ve oylama DTO'ları
│   │   │   └── Comments/                                # Satır bazlı (Inline) not yorum DTO'ları
│   │   ├── Entities/                                    # PostgreSQL tablolarına karşılık gelen Domain Entity'leri
│   │   │   ├── Auth/                                    # User, RefreshToken, EmailVerificationCode, Follow, UserBlock
│   │   │   ├── Notes/                                   # Note, NoteVersion, NoteTag, NotePermission, NoteView, NoteLike, NoteBookmark
│   │   │   ├── Posts/                                   # Post, Poll, PollOption, PollVote, PostComment, PostLike
│   │   │   ├── Community/                               # Community, CommunityMember, CommunityRule, CommunityJoinRequest, Badge
│   │   │   ├── Repositories/                            # Repository, RepositoryMember, RepositoryInvitation
│   │   │   ├── DirectMessages/                          # Conversation, DirectMessage, MessageRequest
│   │   │   ├── Notifications/                           # Notification, PushToken, UserNotificationSettings
│   │   │   ├── Calendar/                                # CalendarEvent, CalendarReminder
│   │   │   └── Common/                                  # AuditableBaseEntity (Id, Created, CreatedBy, LastModified, DeletedAt)
│   │   ├── Enums/                                       # Enum tanımları (Roles, CommunityMemberRole, PostType, FeedSortBy, PlatformType)
│   │   ├── Interfaces/                                  # Modüler servis ve repository arayüz sözleşmeleri
│   │   │   ├── Profile/                                 # IAccountService, IProfileService, IUserDataPurgeService
│   │   │   ├── Notes/                                   # INoteService, INoteBookmarkService, IInlineCommentService
│   │   │   ├── Posts/                                   # IPostService, IPollService
│   │   │   ├── Community/                               # ICommunityService, ICommunityMemberService
│   │   │   ├── Repository/                              # IRepositoryService, IRepositoryMemberService
│   │   │   ├── Storage/                                 # IBlobService, IFileStorage
│   │   │   ├── Collections/                             # ICollectionService
│   │   │   ├── Calendar/                                # ICalendarService
│   │   │   ├── QA/                                      # IQaService
│   │   │   ├── Activity/                                # IActivityService, IContributionService
│   │   │   ├── Notification/                            # INotificationService, IPushNotificationService, IUserNotificationSettingsService
│   │   │   └── Core/                                    # IUserContext, IEmailService, IDateTimeService
│   │   ├── Exceptions/                                  # AppException, ApiException, NotFoundException, ValidationException, ForbiddenException, ConflictException, BusinessRuleException
│   │   ├── Settings/                                    # Konfigürasyon sınıfları (JWTSettings, MailSettings, FirebaseSettings, SupabaseSettings, StripeSettings)
│   │   └── Wrappers/                                    # Standartlaştırılmış API yanıtları: Response<T>, PagedResponse<T>, ErrorResponse
│   │
│   ├── CleanArchitecture.Infrastructure/                # 2. INFRASTRUCTURE KATMANI
│   │   ├── CleanArchitecture.Infrastructure.csproj
│   │   ├── ServiceRegistration.cs                       # DbContext, Identity, JWT Bearer, Servis bağımlılık enjeksiyonları
│   │   ├── Contexts/
│   │   │   └── ApplicationDbContext.cs                  # EF Core PostgreSQL DbContext (Global soft delete filtreleri, UUID generator)
│   │   ├── Configurations/                              # Fluent API Entity konfigürasyonları (tablo adları, foreign key'ler, indexler)
│   │   ├── Migrations/                                  # EF Core veritabanı migration dosyaları
│   │   ├── Models/                                      # ApplicationUser (ASP.NET Core Identity varlığı)
│   │   └── Services/                                    # İş mantığı servis implementasyonları
│   │       ├── profile/                                 # AccountService, ProfileService, UserDataPurgeService
│   │       ├── Note/                                    # NoteService, InlineCommentService
│   │       ├── Posts/                                   # PostService
│   │       ├── Community/                               # CommunityService, CommunityMemberService
│   │       ├── Repository/                              # RepositoryService
│   │       ├── Calendar/                                # CalendarService
│   │       ├── QA/                                      # QaService
│   │       ├── Storage/                                 # LocalStorageService, FileValidationService
│   │       └── core/                                    # BlobStorageService (Supabase defaults entegreli), UserContext, EmailService
│   │
│   └── CleanArchitecture.WebApi/                        # 3. WEBAPI / SUNUM KATMANI
│       ├── CleanArchitecture.WebApi.csproj
│       ├── Program.cs                                   # Uygulama başlangıcı, middleware hattı, CORS, JWT fail-fast denetimi
│       ├── appsettings.json                             # Üretim ortamı temel yapılandırma dosyası
│       ├── appsettings.Development.json                 # Supabase bağlantı dizesi ve yerel SMTP ayarları
│       ├── Controllers/                                 # 24 REST API Controller'ı
│       │   ├── Profile/AccountController.cs             # Kayıt, Login, OTP Doğrulama, Yeniden Kod Gönder, Kurtarma, RefreshToken
│       │   ├── Notes/NotesController.cs                 # Not CRUD, Paywall erişimi, beğenme, görüntüleme, paylaşım
│       │   ├── Posts/PostsController.cs                 # Gönderi oluşturma, anket oy verme, yorumlar, sabitleme
│       │   ├── Community/CommunityController.cs         # Topluluk CRUD, hikaye, kurallar, arama
│       │   ├── Repository/RepositoryController.cs       # Ders repoları, not atama, üyelik
│       │   └── NotificationController.cs                # Bildirim okuma, cihaz FCM token kaydı (Register/Unregister)
│       ├── Hubs/NotificationHub.cs                      # SignalR WebSocket Hub (kullanıcı bazlı gerçek zamanlı bildirim kanalı)
│       ├── Middlewares/ErrorHandlerMiddleware.cs        # Merkezi hata yakalama ve JSON hata standardı
│       └── Binders/JsonModelBinderProvider.cs           # Çok parçalı (multipart/form-data) JSON model bağlayıcı
│
└── Tests/                                               # 4. TEST KATMANI
    ├── CleanArchitecture.Infrastructure.Tests/          # DbContext ve hesap silme/kurtarma entegrasyon testleri
    └── CleanArchitecture.UnitTests/                     # Feed algoritması, parola ve model birim testleri (19 test)
```

---

## 3. Application Katmanı Mimarisi ve Bileşenleri (CleanArchitecture.Application)

`CleanArchitecture.Application` (veya `CleanArchitecture.Core`), Onion / Clean Architecture mimarisinin merkezinde yer alan çekirdek katmandır. Bu katman harici framework'lerden, veritabanı sağlayıcılarından (EF Core, Npgsql), bulut SDK'larından (AWS, Azure) veya sunum katmanından (ASP.NET Core WebApi) **tamamen bağımsızdır**. Tüm iş kuralları, domain modelleri, servis sözleşmeleri ve veri dönüşüm modelleri burada tanımlanır.

### 3.1 Katmanın Temel Tasarım İlkeleri

1. **Bağımsızlık (Decoupling):** Application katmanı veritabanının PostgreSQL, SQL Server veya InMemory olmasını bilmez; bunu `Interfaces/` altındaki sözleşmelerle soyutlar.
2. **Güvenli Kimlik Yönetimi (`IUserContext`):** HTTP Context'e doğrudan bağımlı olmak yerine, `IUserContext` sözleşmesi üzerinden doğrulanmış kullanıcının kimlik bilgisine (`Guid UserId`) erişir.
3. **Standart Yanıt ve Sayfalama (`Wrappers`):** Tüm uç noktalar istemcilere (Mobil / Web) önceden belirlenmiş standart formatta yanıt döner.
4. **Zengin İstisna Hiyerarşisi (`Exceptions`):** Hatalar string mesajlar yerine güçlü tipli domain istisnaları ile fırlatılır; WebApi katmanındaki merkezi middleware (`ErrorHandlerMiddleware`) tarafından uygun HTTP durum kodlarına dönüştürülür.

---

### 3.2 Dizin Yapısı ve Bileşen Detayları

```
CleanArchitecture.Application/
├── DTOs/                        # Veri Transfer Nesneleri (Data Transfer Objects)
├── Entities/                    # Domain Varlıkları ve Veritabanı Modelleri
├── Enums/                       # Sistem Enum Değerleri
├── Exceptions/                  # Domain ve Uygulama İstisnaları
├── Interfaces/                  # Servis ve Depolama Sözleşmeleri
├── Settings/                    # Güçlü Tipli Konfigürasyon Sınıfları
├── Wrappers/                    # API Yanıt Sarmalayıcıları (Response, PagedResponse)
└── ServiceExtensions.cs         # Katman Bağımlılık Enjeksiyonu Kayıtları
```

---

### 3.3 Domain Varlıkları (Entities)

Tüm domain varlıkları `Entities/Common/AuditableBaseEntity.cs` sınıfından türer:

```csharp
public abstract class AuditableBaseEntity
{
    public virtual Guid Id { get; set; }
    public string CreatedBy { get; set; }
    public DateTime Created { get; set; }
    public string LastModifiedBy { get; set; }
    public DateTime? LastModified { get; set; }
    public DateTime? DeletedAt { get; set; }
}
```

* **Global Soft-Delete Desteği:** `DeletedAt` alanı sayesinde varlıklar veritabanından fiziksel olarak silinmez; `ISoftDeletable` filtresi ile sorgulardan otomatik olarak elenir.
* **UUID (Guid) Standardı:** Tüm varlık kimlikleri (`Id`), dağıtık sistemler ve güvenlik için `Guid` tipindedir.

#### Modüler Entity Grupları:
- **`Auth`:** `User`, `RefreshToken`, `EmailVerificationCode` (6 haneli OTP), `Follow`, `UserBlock`.
- **`Notes`:** `Note`, `NoteVersion`, `NoteTag`, `NotePermission`, `NoteView`, `NoteLike`, `NoteBookmark`, `InlineComment`.
- **`Posts`:** `Post`, `Poll`, `PollOption`, `PollVote`, `PostComment`, `PostLike`.
- **`Community`:** `Community`, `CommunityMember`, `CommunityRule`, `CommunityJoinRequest`, `Badge`.
- **`Repositories`:** `Repository` (ders/arşiv klasörleri), `RepositoryMember`, `RepositoryInvitation`.
- **`Calendar`:** `CalendarEvent`, `CalendarReminder` (kişisel veya topluluk takvim etkinlikleri).
- **`QA`:** `Question`, `Answer`, `QuestionVote`, `AnswerVote` (ders ve not odaklı soru-cevap).
- **`Notifications`:** `Notification`, `PushToken`, `UserNotificationSettings`.
- **`DirectMessages`:** `Conversation`, `DirectMessage`, `MessageRequest`.

---

### 3.4 Servis ve Depolama Sözleşmeleri (Interfaces)

Arayüzler `Interfaces/` altında modüler domain klasörlerine ayrılmıştır. Bu ayrım hem kodun bulunabilirliğini artırır hem de bağımlılık karmaşasını (Interface Bloat) önler:

| Modül / Klasör | Arayüz (Interface) | Sorumluluk Alanı | Dosya Konumu |
| :--- | :--- | :--- | :--- |
| **`Profile/`** | `IAccountService` | Kullanıcı kimlik doğrulama, OTP, şifre sıfırlama ve hesap dondurma/kurtarma. | `CleanArchitecture.Application/Interfaces/Profile/IAccountService.cs` |
| **`Profile/`** | `IProfileService` | Kullanıcı profili görüntüleme, düzenleme ve gizlilik ayarları. | `CleanArchitecture.Application/Interfaces/Profile/IProfileService.cs` |
| **`Notes/`** | `INoteService` | Not yükleme, versiyonlama, arama, yetkilendirme ve paywall erişimi. | `CleanArchitecture.Application/Interfaces/Notes/INoteService.cs` |
| **`Notes/`** | `IInlineCommentService` | PDF/Metin içeriklerinde belirli satır ve ofsetlere satıriçi yorum ekleme. | `CleanArchitecture.Application/Interfaces/Notes/IInlineCommentService.cs` |
| **`Posts/`** | `IPostService` | Akış gönderileri, anket oluşturma/oylama ve yorum akışı. | `CleanArchitecture.Application/Interfaces/Posts/IPostService.cs` |
| **`Community/`** | `ICommunityService` | Topluluk oluşturma, kurallar, üyeler, hikaye ve katılım istekleri. | `CleanArchitecture.Application/Interfaces/Community/ICommunityService.cs` |
| **`Repository/`** | `IRepositoryService` | Ders repoları, not atama, erişim yetkileri ve üye rolleri. | `CleanArchitecture.Application/Interfaces/Repository/IRepositoryService.cs` |
| **`Storage/`** | `IBlobService` | Avatar, afiş ve dosya yüklemeleri; Supabase varsayılan avatarları listeleme. | `CleanArchitecture.Application/Interfaces/Storage/IBlobService.cs` |
| **`Storage/`** | `IFileStorage` | Düşük seviyeli dosya akışları, yerel diskte saklama ve görsel boyut optimizasyonu. | `CleanArchitecture.Application/Interfaces/Storage/IFileStorage.cs` |
| **`Collections/`** | `ICollectionService` | Özel not koleksiyonları (çalışma listeleri) ve not gruplama. | `CleanArchitecture.Application/Interfaces/Collections/ICollectionService.cs` |
| **`Calendar/`** | `ICalendarService` | Sınav, ders ve hatırlatıcı takvim etkinliklerinin yönetimi. | `CleanArchitecture.Application/Interfaces/Calendar/ICalendarService.cs` |
| **`QA/`** | `IQaService` | Soru sorma, yanıtlama, oylama ve kabul edilen yanıt mantığı. | `CleanArchitecture.Application/Interfaces/QA/IQaService.cs` |
| **`Activity/`** | `IActivityService` | Kullanıcı etkileşim ve aktivite akışının takibi. | `CleanArchitecture.Application/Interfaces/Activity/IActivityService.cs` |
| **`Activity/`** | `IContributionService` | GitHub tarzı günlük aktivite kareleri ve streak (çalışma serisi) hesaplama. | `CleanArchitecture.Application/Interfaces/Activity/IContributionService.cs` |
| **`Notification/`** | `IPushNotificationService` | Firebase Admin SDK (FCM) ve Azure Notification Hub ile çoklu cihaz push bildirimleri. | `CleanArchitecture.Application/Interfaces/Notification/IPushNotificationService.cs` |
| **`Notification/`** | `IUserNotificationSettingsService` | Kullanıcı bazlı detaylı bildirim izin ve tercih yönetimi. | `CleanArchitecture.Application/Interfaces/Notification/IUserNotificationSettingsService.cs` |
| **`Core/`** | `IUserContext` | İstekte bulunan kullanıcının kimlik bilgisini (`UserId`) güvenle çözen context servisi. | `CleanArchitecture.Application/Interfaces/Core/IUserContext.cs` |

---

### 3.5 Veri Transfer Nesneleri (DTOs)

İstek (Request) ve Yanıt (Response) modelleri `DTOs/` klasöründe tutulur. Domain modelleri doğrudan istemciye sunulmaz; her işlem için özelleştirilmiş DTO kullanılır:

* **`Account/`:** `AuthenticationRequest`, `RegisterRequest`, `OtpRequests` (`VerifyOtpRequest`, `ResendOtpRequest`, `RestoreAccountRequest`).
* **`Notes/`:** `CreateNoteDto`, `UpdateNoteDto`, `NoteFilterDto`, `NoteVersionDto`, `NoteDetailDto`.
* **`Comments/`:** `CreateInlineCommentDto`, `InlineCommentDto`.
* **`QA/`:** `CreateQuestionDto`, `CreateAnswerDto`, `VoteDto`, `QuestionDetailDto`.
* **`Calendar/`:** `CreateCalendarEventDto`, `CalendarEventDto`, `CreateReminderDto`.
* **`Notification/`:** `UserNotificationSettingsDto`, `UpdateNotificationSettingsRequest`.

---

### 3.6 İstisna (Exception) Hiyerarşisi

Hata durumlarının kontrollü yönetilmesi için Application katmanında özel istisna tipleri tanımlanmıştır:

```
                  ┌──────────────────────┐
                  │      Exception       │
                  └──────────┬───────────┘
                             │
            ┌────────────────┼────────────────────────┬──────────────────────┐
            ▼                ▼                        ▼                      ▼
     ┌─────────────┐  ┌───────────────┐       ┌───────────────┐      ┌────────────────┐
     │AppException │  │NotFoundExcept.│       │ValidationExc. │      │ForbiddenExcept.│
     └──────┬──────┘  └───────────────┘       └───────────────┘      └────────────────┘
            │
            ▼
     ┌─────────────┐  ┌───────────────┐       ┌───────────────┐
     │ApiException │  │ConflictExcept.│       │BusinessRuleExc│
     └─────────────┘  └───────────────┘       └───────────────┘
```

1. **`AppException` (`CleanArchitecture.Application/Exceptions/AppException.cs`):** Domain ve uygulama katmanındaki tüm genel mantık hatalarının temel sınıfıdır.
2. **`ApiException` (`CleanArchitecture.Application/Exceptions/ApiException.cs`):** Geriye dönük uyumluluk amacıyla `AppException`'dan türetilmiştir (`400 Bad Request`).
3. **`NotFoundException` (`CleanArchitecture.Application/Exceptions/NotFoundException.cs`):** Aranan varlık bulunamadığında fırlatılır (`404 Not Found`).
4. **`ValidationException` (`CleanArchitecture.Application/Exceptions/ValidationException.cs`):** Model doğrulama hatalarında fırlatılır ve detaylı hata listesi taşır (`400 Bad Request`).
5. **`ForbiddenException` (`CleanArchitecture.Application/Exceptions/ForbiddenException.cs`):** Yetkisiz erişim ve IDOR ihlallerinde fırlatılır (`403 Forbidden`).
6. **`ConflictException` (`CleanArchitecture.Application/Exceptions/ConflictException.cs`):** Mükerrer kayıt veya durum çakışmalarında fırlatılır (`409 Conflict`).
7. **`BusinessRuleException` (`CleanArchitecture.Application/Exceptions/BusinessRuleException.cs`):** İş kuralı ihlallerinde fırlatılır (`422 Unprocessable Entity`).

Tüm bu istisnalar `CleanArchitecture.WebApi/Middlewares/ErrorHandlerMiddleware.cs` tarafından otomatik olarak yakalanır ve istemciye standart `ErrorResponse` formatında iletilir.

---

### 3.7 API Yanıt Standartları (Wrappers)

Mobil ve Web istemcileriyle kurulan iletişimde tutarlılık sağlamak amacıyla `Wrappers/` sınıfları kullanılır:

#### Standart Yanıt Modeli (`Response<T>`):
```json
{
  "succeeded": true,
  "message": "İşlem başarıyla tamamlandı.",
  "errors": null,
  "data": { ... }
}
```

#### Sayfalanmış Yanıt Modeli (`PagedResponse<T>`):
Geniş veri listelerinde (akış, notlar, bildirimler) kullanılır ve zengin sayfalama metadata'sı sunar:
```json
{
  "succeeded": true,
  "pageNumber": 1,
  "pageSize": 20,
  "totalRecords": 142,
  "totalPages": 8,
  "hasPreviousPage": false,
  "hasNextPage": true,
  "data": [ ... ]
}
```

---

### 3.8 Konfigürasyon Ayarları (Settings)

Uygulamanın dış servis ayarları `Settings/` klasöründe strongly-typed C# sınıfları olarak modellenmiştir:

* **`JWTSettings`:** Token gizli anahtarı, yayıncı (issuer), hedef kitle (audience) ve geçerlilik süreleri.
* **`MailSettings`:** SMTP sunucusu, portu ve kimlik doğrulama ayarları (Gmail App Password).
* **`FirebaseSettings`:** Google Service Account dosya yolu ve proje ID'si.
* **`SupabaseSettings`:** Supabase API URL, anon anahtarı ve depolama kova (bucket) adları.
* **`StripeSettings`:** Ödeme altyapısı gizli ve genel anahtarları.
* **`NotificationHubSettings`:** Azure Notification Hub bağlantı dizgisi.

*(Not: Kullanılmayan Cloudflare R2 konfigürasyonları tamamen kaldırılarak depolama mimarisi sadeleştirilmiştir).*

---

### 3.9 Katman Bağımlılık Enjeksiyonu (`ServiceExtensions.cs`)

`CleanArchitecture.Application` katmanı, kendi içinde barındırdığı FluentValidation kurallarını `ServiceExtensions.cs` ile tek bir çağrıda ASP.NET Core DI konteynerine kaydeder:

```csharp
public static class ServiceExtensions
{
    public static void AddApplicationLayer(this IServiceCollection services)
    {
        services.AddValidatorsFromAssembly(Assembly.GetExecutingAssembly());
    }
}
```

Bu metot WebApi katmanındaki `Program.cs` içerisinden `builder.Services.AddApplicationLayer();` şeklinde çağrılarak katman temiz bir şekilde devreye alınır.

---

## 4. Supabase Veritabanı ve Migration Yönetimi

CloverNote veritabanı altyapısı olarak **Supabase Managed PostgreSQL** kullanmaktadır.

### 4.1 Supabase Tarafında Ne Var?
- **PostgreSQL 15+ Veritabanı:** `postgres` adında varsayılan veritabanı.
- **Bağlantı Havuzlayıcısı (Supavisor Pooler):** 
  - Host: `aws-1-eu-west-1.pooler.supabase.com`
  - Port **5432**: Session Mode (Migration ve DDL işlemleri için zorunlu mod).
  - Port **6543**: Transaction Mode (Yüksek eşzamanlı web trafiği için).
- **Tablolar:**
  - `__EFMigrationsHistory`: Uygulanan tüm migration'ların listesi (toplam 26 migration).
  - `AspNetUsers`, `AspNetRoles`, `AspNetUserClaims` vb. (ASP.NET Core Identity güvenlik şeması).
  - `Users` (Domain kullanıcı profili, `ScheduledHardDeleteAt` alanı).
  - `EmailVerificationCodes` (6 haneli OTP e-posta doğrulama tablosu).
  - `Notes`, `NoteVersions`, `NoteLikes`, `NoteViews`, `NoteBookmarks`, `NotePermissions`.
  - `Posts`, `Polls`, `PollOptions`, `PollVotes`, `PostComments`, `PostCommentLikes`.
  - `Communities`, `CommunityMembers`, `CommunityRules`, `CommunityJoinRequests`.
  - `Repositories`, `RepositoryMembers`, `RepositoryInvitations`.
  - `Notifications`, `PushTokens`.

### 4.2 Bağlantı Yapılandırması (`appsettings.Development.json`)
Bağlantı dizesi `CleanArchitecture.WebApi/appsettings.Development.json` içerisinde tanımlıdır:
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=aws-1-eu-west-1.pooler.supabase.com;Port=5432;Database=postgres;Username=postgres.ibcffepbvdqjllqbtbxd;Password=movfuf-0kaqhe-pYfnig;SSL Mode=Require;Trust Server Certificate=true;"
  }
}
```
> **Önemli Not:** Ana `appsettings.json` dosyasında `DefaultConnection` boş string olarak tutulur (canlıda CI/CD veya environment variable üzerinden ezilmek üzere). Bu nedenle terminalden `dotnet ef` çalıştırırken **mutlaka** `ASPNETCORE_ENVIRONMENT=Development` ortam değişkeni verilmelidir.

---

### 4.3 Supabase Migration Terminal Komutları

Tüm migration komutları projenin `backend/` dizininde çalıştırılmalıdır:

#### 1. Bekleyen Migration'ları Supabase'e Uygulama (Veritabanını Güncelleme):
```bash
ASPNETCORE_ENVIRONMENT=Development dotnet ef database update \
  --project CleanArchitecture/CleanArchitecture.Infrastructure \
  --startup-project CleanArchitecture/CleanArchitecture.WebApi
```

#### 2. Supabase Üzerindeki Güncel Migration Listesini ve Durumunu Görüntüleme:
```bash
ASPNETCORE_ENVIRONMENT=Development dotnet ef migrations list \
  --project CleanArchitecture/CleanArchitecture.Infrastructure \
  --startup-project CleanArchitecture/CleanArchitecture.WebApi
```

#### 3. Yeni Bir Migration Oluşturma:
```bash
ASPNETCORE_ENVIRONMENT=Development dotnet ef migrations add <MigrationAdi> \
  --project CleanArchitecture/CleanArchitecture.Infrastructure \
  --startup-project CleanArchitecture/CleanArchitecture.WebApi
```

#### 4. Model ile Veritabanı Arasında Uygulanmamış Fark Olup Olmadığını Denetleme:
```bash
ASPNETCORE_ENVIRONMENT=Development dotnet ef migrations has-pending-model-changes \
  --project CleanArchitecture/CleanArchitecture.Infrastructure \
  --startup-project CleanArchitecture/CleanArchitecture.WebApi
```

---

## 5. Derleme, Test ve Yerel Çalıştırma Komutları

### Build the Solution:
```bash
dotnet build CleanArchitecture.sln
```

### Testleri Çalıştırma:
```bash
dotnet test CleanArchitecture.sln
```

### API'yi Yerel Olarak Başlatma:
```bash
ASPNETCORE_ENVIRONMENT=Development dotnet run --project CleanArchitecture/CleanArchitecture.WebApi
```

API ayağa kalktığında:
- **Swagger Dokümantasyonu:** `http://localhost:5000/swagger` veya `https://localhost:5001/swagger`
- **Health Check Endpoint:** `http://localhost:5000/health`
- **SignalR Hub:** `http://localhost:5000/hubs/notification`
