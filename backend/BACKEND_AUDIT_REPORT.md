# CloverNote Backend — Kapsamlı Güvenlik, Mimari ve Kod İnceleme Raporu (v2.0)

**Tarih:** 22 Eylül 2026  
**Denetçi:** Baş Yazılım Mimarı / Kıdemli Güvenlik Mühendisi (Antigravity)  
**Hedef Depo:** `clover-note/backend` (`CleanArchitecture.sln`)  
**Teknoloji Yığını:** .NET 8 · ASP.NET Core · EF Core 8 (Npgsql / PostgreSQL) · Firebase Admin SDK · SignalR · Cloudflare R2 / AWS S3  
**Derleme Durumu:** ✅ 0 Hata, 6 Paket Uyarısı  
**Test Durumu:** ✅ 19/19 Test Başarılı (%100 Geçti)

---

## 1. Yönetici Özeti (Executive Summary)

Bu rapor, CloverNote backend sisteminin kapsamlı kod, mimari, veri bütünlüğü ve güvenlik denetiminin ikinci versiyonudur (v2.0). 

İlk denetimde tespit edilen **10 adet P0 (Kritik / Blocker) güvenlik ve veri bütünlüğü açığının tamamı kapatılmıştır**. Ayrıca sisteme kritik öneme sahip yeni servisler (OTP tabanlı e-posta doğrulama, 15 günlük GDPR hesap dondurma ve kurtarma yaşam döngüsü, Firebase Cloud Messaging - FCM push bildirim altyapısı) entegre edilmiştir.

### 1.1 Modül Tamamlanma Oranları

| Modül | Durum | Tamamlanma | Özet Notlar |
|---|---|:---:|---|
| **Kimlik Doğrulama & Yetkilendirme** | ✅ Güçlendirildi | **%90** | JWT + Refresh Token, OTP E-posta Onay Zorunluluğu, Dev Key Guard, Generic 401 |
| **Kullanıcı Profili & GDPR** | ✅ Güçlendirildi | **%85** | 15 günlük dondurma (`ScheduledHardDeleteAt`), otomatik temizlik servisi, hesap kurtarma (`/restore`) |
| **Repository Yönetimi** | ✅ Sağlam | **%90** | RBAC, IDOR not taşıma koruması, Private Community filtresi |
| **Not Yönetimi & Sürümleme** | ⚠️ Kısmi | **%75** | Tip ve boyut validasyonu, repo ön kontrolü, versiyon kaydı var (versiyon listeleme/geri alma API eksik) |
| **Not Paylaşımı & İzinler** | ✅ Çalışıyor | **%75** | `NotePermission` modeli, link ve davet bazlı paylaşım |
| **Topluluklar (Community)** | ⚠️ Kısmi | **%80** | Rol hiyerarşisi, kurallar, hikaye temizliği (Admin -> Owner ve Banned üye gönderi açıkları P1'de) |
| **Akış (Feed - Following/Trending/ForYou)** | ✅ Tam | **%90** | Cursor pagination, ağırlıklı puanlama, çok sinyalli For-You |
| **Gönderiler (Posts - Note/News/Poll)** | ✅ Güçlendirildi | **%80** | Atomik oy/beğeni güncellemesi (`ExecuteUpdateAsync`), Post+Poll transaction bütünlüğü |
| **Yorumlar (Comments)** | ⚠️ İyileştirme Gerek | **%55** | Post yorumları çalışıyor; N+1 sorgu problemi ve `NoteCommentController` katman ihlali mevcut |
| **Bildirimler (In-App & Push)** | ✅ FCM Eklendi | **%80** | Firebase Admin SDK + Platform (iOS/Android/Web) token yönetimi + SignalR Real-Time |
| **Ödeme (Stripe / Paywall)** | ⚠️ Kısmi Entegre | **%60** | `IPaidAccessService`, Webhook kontrolleri |
| **Takvim & Hatırlatıcılar** | ❌ Eksik | **%5** | Entity ve EF konfigürasyonları var; Controller ve Service katmanı henüz yazılmadı |
| **Önbellek (Cache)** | ⚠️ Eksik | **%10** | Redis / IMemoryCache entegrasyonu yok |
| **Birim & Entegrasyon Testleri** | ⚠️ Geliştirilmeli | **%25** | 19 birim/entegrasyon testi aktif ve geçiyor; servis katmanı test kapsamı genişletilmeli |

**Genel SRS Tamamlanma Oranı:** **~76–78%** *(İlk denetimdeki %58-62 seviyesinden yükseldi)*

---

## 2. P0 Blocker Durum Raporu: Kapatılan Kritik Açıklar (10/10 Tamamlandı)

Aşağıdaki tabloda ilk raporda "Deploy Öncesi Blocker" olarak işaretlenen 10 kritik açığın çözüm durumu özetlenmiştir:

| Kod | Güvenlik / Bütünlük Riski | İlgili Dosya | Çözüm Özeti | Durum |
|---|---|---|---|:---:|
| **P0-1** | Production'da kaynak koddaki default JWT Key ile başlama riski | [`Program.cs`](CleanArchitecture/CleanArchitecture.WebApi/Program.cs) | Fail-fast kontrolü eklendi; prod ortamında key tanımsız veya development anahtarı ise uygulama `InvalidOperationException` ile başlamaz. | ✅ **ÇÖZÜLDÜ** |
| **P0-2** | JWT doğrulama hatasında tam stack trace sızıntısı (Bilgi ifşası) | [`ServiceRegistration.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/ServiceRegistration.cs) | `OnAuthenticationFailed` içindeki `c.Exception.ToString()` kaldırıldı, generic JSON `{"error": "Authentication failed"}` döndürüldü. | ✅ **ÇÖZÜLDÜ** |
| **P0-3** | IDOR: Bir repo yetkilisinin başkasına ait herhangi bir notu kendi reposuna taşıyabilmesi | [`RepositoryService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Repository/RepositoryService.cs) | `AddNoteToRepositoryAsync` içine `note.CreatorId != userId` kontrolü konuldu; sadece not sahibi notunu taşıyabilir. | ✅ **ÇÖZÜLDÜ** |
| **P0-4** | Private toplulukların repo ve postlarının üye olmayanlara ifşa olması | [`RepositoryService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Repository/RepositoryService.cs), [`PostService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Posts/PostService.cs) | `GetCommunityRepositoriesAsync` ve `GetCommunityPostsAsync` metodlarına `Visibility == Private` durumunda aktif üyelik doğrulama kapısı eklendi. | ✅ **ÇÖZÜLDÜ** |
| **P0-5** | Yetki kontrolü yapılmadan dosyanın R2/S3'e yüklenmesi (Orphan blob) | [`NoteService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Note/NoteService.cs) | Repository üyelik ve yetki kontrolleri `UploadNoteAsync` çağrısından önceye alındı. Yetkisiz isteklerde diske/buluta dosya yazılmaz. | ✅ **ÇÖZÜLDÜ** |
| **P0-6** | Dosya tipi (MIME) ve dosya boyutu kontrolü olmaması | [`NoteService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Note/NoteService.cs) | 50 MB sınır kontrolü ve MIME whitelist (`application/pdf`, `image/jpeg`, `image/png`, `image/webp`) zorunlu kılındı. | ✅ **ÇÖZÜLDÜ** |
| **P0-7** | Canlı ortamda localhost ve emulator IP'lerine açık CORS politikası | [`Program.cs`](CleanArchitecture/CleanArchitecture.WebApi/Program.cs) | Ortam kontrolü (`builder.Environment.IsDevelopment()`) eklendi. Production'da yalnızca `AllowedOrigins` konfigürasyonundaki domainlere izin verilir. | ✅ **ÇÖZÜLDÜ** |
| **P0-8** | Görüntülenme tekilleştirmesinin (deduplication) test bayrağı ile kapalı olması | [`NoteService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Note/NoteService.cs), [`PostService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Posts/PostService.cs) | `alreadyViewedToday = false` test flag'i kaldırıldı; günde 1 kez kullanıcı bazlı DB kontrolü aktif hale getirildi. | ✅ **ÇÖZÜLDÜ** |
| **P0-9** | Beğeni ve anket oylarında yarış durumu (Race condition) veri kaybı | [`PostService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Posts/PostService.cs) | Bellek içi `LikeCount++` ve `VoteCount++` yerine EF Core 8 `ExecuteUpdateAsync` ile doğrudan atomik SQL artırımı uygulandı. | ✅ **ÇÖZÜLDÜ** |
| **P0-10** | Post + Poll + PollOptions kaydının transaction olmaksızın bölünmesi | [`PostService.cs`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Posts/PostService.cs) | `CreatePostAsync` akışı `BeginTransactionAsync()` ve `tx.RollbackAsync()` blokları ile sarılarak atomik hale getirildi. | ✅ **ÇÖZÜLDÜ** |

---

## 3. Yeni Eklenen Üretim Düzeyi Yetenekler (Bu Süreçte Tamamlananlar)

### 3.1 6 Haneli OTP E-Posta Doğrulama Sistemi
- **Gereksinim:** Kullanıcılar e-postalarını onaylamadan sisteme giriş yapamamalıdır.
- **Uygulama:**
  - `EmailVerificationCode` entity'si, indexli konfigürasyonu ve veritabanı migration'ı (`AddEmailVerificationCodes`) eklendi.
  - Kayıt esnasında güvenli rastgele sayı üreteci (`RandomNumberGenerator`) ile 15 dakika geçerli 6 haneli OTP kodu üretilip e-posta ile gönderilmektedir.
  - `AccountService.AuthenticateAsync` metodunda `user.EmailConfirmed` zorunlu kılındı.
  - `/api/account/verify-otp` ve `/api/account/resend-verification` endpoint'leri WebApi'ye eklendi.

### 3.2 GDPR Uyumlu 15 Günlük Hesap Dondurma ve Kurtarma Döngüsü
- **Gereksinim:** Kullanıcı hesabını sildiğinde anında kalıcı olarak silinmemeli, 15 gün içinde vazgeçerse kurtarabilmeli, süre dolunca arka plan servisi verileri tamamen temizlemelidir.
- **Uygulama:**
  - `User.ScheduledHardDeleteAt` alanı ve migration'ı eklendi.
  - Kullanıcı hesabı silindiğinde `IsActive = false`, `DeletedAt = UtcNow`, `ScheduledHardDeleteAt = UtcNow.AddDays(15)` olarak işaretlenir.
  - Giriş yapılmaya çalışıldığında kullanıcıya hesabının silinme sürecinde olduğu ve kaç gün kaldığı bildirilir.
  - `/api/account/restore` endpoint'i ile 15 gün dolmadan şifresiyle hesabını tekrar aktif edebilmesi sağlandı.
  - Arka planda çalışacak `UserDataPurgeService` (`IUserDataPurgeService`) arayüzü ve servisi hazırlandı.

### 3.3 Firebase Cloud Messaging (FCM) Çoklu Cihaz Push Bildirim Altyapısı
- **Gereksinim:** Mobil (iOS/Android) ve Web push bildirimleri için doğrudan Firebase Admin SDK entegrasyonu.
- **Uygulama:**
  - Azure Notification Hub kütüphanesine ek olarak resmi `FirebaseAdmin` SDK'sı entegre edildi.
  - `PushNotificationService` içine Firebase service account JSON dosyasını otomatik arama, yükleme ve `FirebaseMessaging.DefaultInstance.SendMulticastAsync` ile cihaz token'larına push gönderme yeteneği kazandırıldı.
  - `NotificationController` üzerinden cihaz platformu (`iOS`, `Android`, `Web`) ve tag bazlı kayıt (`register`) ve kayıttan çıkarma (`unregister`) API'leri sağlandı.

---

## 4. Kalan P1 — Yüksek Öncelikli Mimari & Performans İyileştirmeleri

P0 açıklarının tamamı kapanmış olup, canlıya çıkış öncesinde veya ilk stabilizasyon sprintinde ele alınması gereken yüksek öncelikli (P1) maddeler aşağıdadır:

### ⚠️ P1-1: Post Yorumlarında Ciddi N+1 Sorgu Problemi
- **Dosya:** [`PostService.cs:349-364`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Posts/PostService.cs#L349)
- **Sorun:** `GetCommentsAsync` metodu, her bir üst düzey yorum için döngüde `BuildCommentDtoAsync` çağırmakta; o metod da kendi içinde yazar bilgisi, beğeni durumu ve alt yorumlar (replies) için **özyinelemeli (recursive)** olarak veritabanına sorgu atmaktadır. 50 yorumlu bir gönderide tek bir istek **200-300 ayrı SQL sorgusuna** neden olabilir.
- **Öneri:** Yorumları ve yanıtları tek bir `PostId` filtresiyle topluca çekip bellekte hiyerarşik ağaca dönüştüren tek bir LINQ projeksiyonuna geçilmelidir.

### ⚠️ P1-2: Gönderi Listelemede N+1 Sorgu Döngüsü
- **Dosya:** [`PostService.cs:184-196`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Posts/PostService.cs#L184)
- **Sorun:** `GetCommunityPostsAsync` ve `GetUserPostsAsync` metodlarında önce `postIds` çekilmekte, ardından `foreach (var id in postIds) dtos.Add(await BuildPostDtoAsync(id, userId))` çalıştırılmaktadır. 20 postluk bir sayfada 40+ DB turu atılmaktadır.
- **Öneri:** Tek bir `Include` + `Select` projeksiyon sorgusu ile gönderiler, yazarları, anket seçenekleri ve beğeni durumları tek bir SQL ile çekilmelidir.

### ⚠️ P1-3: `UserContext.UserId` İstek Başına Tekrarlayan Senkron Veritabanı Sorgusu
- **Dosya:** [`UserContext.cs:22-38`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/core/UserContext.cs#L22)
- **Sorun:** `UserId` property'si her çağrıldığında `_dbContext.AppUsers.FirstOrDefault(...)` senkron metodunu çalıştırmaktadır. Bir HTTP isteği süresince `_userContext.UserId` 5-10 kez çağrıldığında gereksiz yere veritabanına aynı sorgu atılmakta ve thread-pool bloklanabilmektedir.
- **Öneri:** `UserContext` Scoped bir servis olduğundan, ilk çağrıda sorgulanan `Guid` değeri bir `private Guid? _cachedUserId` değişkeninde saklanmalı (memoization) ve `AsNoTracking()` kullanılmalıdır.

### ⚠️ P1-4: R2 Presigned URL Üretiminin Topluluk Listelemesinde Sıralı HTTP Çağrısına Dönüşmesi
- **Dosya:** [`CommunityService.cs:141-148`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Community/CommunityService.cs#L141)
- **Sorun:** `GetAllCommunitiesAsync` içinde 50 topluluk listelenirken, her biri için sıralı olarak `AvatarUrl`, `BannerUrl` ve `StoryUrl` için `SignUrl` çağrılmaktadır. Bu durum liste sorgusu sonrasında **150 adet ardışık HTTP çağrısı** anlamına gelir.
- **Öneri:** Presigned URL'ler bellek içi cache (`IMemoryCache`) ile TTL süresi kadar saklanmalı veya public CDN / Cloudflare domaini üzerinden doğrudan CDN linki üretilmelidir.

### ⚠️ P1-5: Yasaklı (Banned) Topluluk Üyelerinin Gönderi Paylaşabilmesi
- **Dosya:** [`PostService.cs:48-52`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Posts/PostService.cs#L48)
- **Sorun:** `CreatePostAsync` içinde topluluk üyelik kontrolü:
  ```csharp
  var isMember = await _db.CommunityMembers
      .AnyAsync(m => m.CommunityId == dto.CommunityId.Value && m.UserId == userId);
  ```
  şeklindedir. Üyenin `IsBanned` olup olmadığı kontrol edilmemektedir! Yasaklanmış bir kullanıcı gönderi paylaşmaya devam edebilir.
- **Öneri:** Kontrol `m.UserId == userId && !m.IsBanned` olarak güncellenmelidir.

### ⚠️ P1-6: Topluluk Yöneticisinin (Admin) Başka Birini "Owner" Yapabilmesi
- **Dosya:** [`CommunityMemberService.cs:90-96`](CleanArchitecture/CleanArchitecture.Infrastructure/Services/Community/CommunityMemberService.cs#L90)
- **Sorun:** `ChangeMemberRoleAsync` metodunda hedef üyenin rolü `newRole` yapılıyor. `newRole == CommunityMemberRole.Owner` verilmesini engelleyen bir kontrol bulunmamaktadır. Bu durum toplulukta çifte "Owner" oluşmasına ve sahiplik krizine yol açabilir.
- **Öneri:** `if (newRole == CommunityMemberRole.Owner) return new Response<bool>("Sahip rolü devredilemez, TransferOwnership endpoint'ini kullanın.");` kontrolü eklenmelidir.

### ⚠️ P1-7: `NoteCommentController` Katman İhlali ve Not Erişim / Paywall Kontrolsüzlüğü
- **Dosya:** [`NoteCommentController.cs:21-49`](CleanArchitecture/CleanArchitecture.WebApi/Controllers/Notes/NoteCommentController.cs#L21)
- **Sorun:** Controller doğrudan `ApplicationDbContext`'e erişerek yorum listelemekte ve eklemektedir. Notun gizli olup olmadığı, kullanıcının bu nota erişim izni bulunup bulunmadığı ve ücretli notlarda satın alma kontrolü (`IPaidAccessService`) tamamen bypass edilmektedir.
- **Öneri:** Yorum işlemleri `INoteCommentService` / `NoteService` katmanına taşınmalı ve notun okuma yetkisi doğrulanmalıdır.

### ⚠️ P1-8: Not Sürüm Listeleme ve Geri Yükleme API'lerinin Eksikliği
- **Dosya:** [`NotesController.cs`](CleanArchitecture/CleanArchitecture.WebApi/Controllers/Notes/NoteController.cs)
- **Sorun:** Her not güncellemesinde `NoteVersion` kaydı başarıyla oluşturulmaktadır; ancak istemcinin (mobil/web) eski versiyonları listelemesi (`GET /api/notes/{id}/versions`) veya eski bir versiyona geri dönmesi (`POST /api/notes/{id}/versions/{versionId}/restore`) için endpoint bulunmamaktadır.

### ⚠️ P1-9: Takvim & Hatırlatıcı (Calendar) Modülü
- **Sorun:** `CalendarEvent` ve `CalendarReminder` modelleri EF Core şemasında ve migration'larda yer almasına rağmen, hiçbir Business Service ve WebApi Controller'ı bulunmamaktadır. SRS gereksinimi olan etkinlik yönetimi henüz aktifleştirilmemiştir.

---

## 5. P2 — Orta Öncelik, Güvenlik Sıkılaştırma & Canlıya Hazırlık

| Konu | Mevcut Durum | Canlıya Çıkış Tavsiyesi |
|---|---|---|
| **IP Spoofing (`X-Forwarded-For`)** | `AccountController.GenerateIPAddress()` gelen header'ı filtresiz okuyor | Nginx/Cloudflare arkasında çalışırken `ForwardedHeadersOptions` ile trusted proxy IP'leri tanımlanmalıdır. |
| **Rate Limiting (Kaba Kuvvet Koruması)** | Auth ve OTP endpoint'lerinde rate limiting yok | .NET 8 built-in `AddRateLimiter` ile `/api/account/authenticate` ve `/verify-otp` için IP/User bazlı sınır koyulmalıdır (örn: dakikada 5 istek). |
| **HTTPS Yönlendirmesi** | `Program.cs` 98. satırda `app.UseHttpsRedirection()` pasife alınmış | Production ortamında TLS termination backend'de veya reverse proxy seviyesinde zorunlu tutulmalıdır. |
| **Nuget Güvenlik Uyarıları** | `AutoMapper 14.0.0` (High), `MailKit 2.8.0` (Medium), `MimeKit 2.9.1` (Medium) | Paketler güncel güvenli sürümlerine (`dotnet add package ...`) yükseltilmelidir. |
| **FluentValidation Entegrasyonu** | DI'da `AddValidatorsFromAssembly` var ancak yazılmış hiçbir validator sınıfı yok | Kritik DTO'lar (`RegisterRequest`, `CreateNoteDto`, `CreatePostDto`) için `AbstractValidator<T>` sınıfları yazılmalıdır. |
| **Redis / Bellek İçi Önbellekleme** | Trending feed ve for-you algoritmalarında önbellek yok | Yoğun okunan veriler için `IMemoryCache` veya dağıtık `IDistributedCache` (Redis) devreye alınmalıdır. |

---

## 6. Mimari Sağlamlık ve Tebrik Edilen Alanlar

İlk denetimde olduğu gibi, projenin mimari temelinde çok başarılı olan noktalar korunmuş ve geliştirilmiştir:

1. **Temiz Cursor Pagination:** `FeedService` içerisindeki cursor bazlı akış pagination'ı `pageSize + 1` tekniği ile kusursuz çalışmaktadır.
2. **Birleşik Yanıt Standardı:** `Response<T>` ve `PagedResponse<T>` sınıfları ile hem mobil hem web istemcilerine deterministik bir API sözleşmesi sunulmaktadır.
3. **Karmaşık Görünürlük Matrisi:** `GetUserNotesAsync` sorgusundaki Public × Private × FollowerOnly × Paywall matrisinin tek SQL sorgusunda birleştirilmesi takdire şayandır.
4. **Kullanıcı Bazlı SignalR Grupları:** `NotificationHub` kullanıcı kimliği bazlı gruplama yaparak çoklu cihaz bildirim senkronizasyonunu başarıyla sağlamaktadır.
5. **Veri Bütünlüğü Odaklı Transaction Kullanımı:** P0-10 kapsamında Post ve Poll kayıtlarının transaction içine alınması, sisteme operasyonel dayanıklılık kazandırmıştır.

---

## 7. Önerilen Yol Haritası (Adım Adım Eylem Planı)

```mermaid
flowchart TD
    subgraph Adim1 ["Aşama 1: P1 Mantıksal Güvenlik Açıklarının Kapatılması"]
        A1["P1-5: Banned üye gönderi kontrolü"]
        A2["P1-6: Admin -> Owner rol atama engeli"]
        A3["P1-7: NoteCommentController servis katmanına taşıma & yetki kontrolü"]
    end

    subgraph Adim2 ["Aşama 2: Performans ve N+1 İyileştirmeleri"]
        B1["P1-3: UserContext.UserId Scoped Cache (Tekil DB sorgusu)"]
        B2["P1-1: Post yorumları tek LINQ projeksiyonu"]
        B3["P1-2: Gönderi listelerinde N+1 döngüsünü kaldırma"]
        B4["P1-4: Presigned URL'ler için bellek içi cache"]
    end

    subgraph Adim3 ["Aşama 3: Canlıya Çıkış (Deploy) Güvenlik Sıkılaştırması"]
        C1["Rate Limiter (Auth & OTP endpoint'leri)"]
        C2["Forwarded Headers & Reverse Proxy güvenliği"]
        C3["Nuget paketlerinin güvenlik yamaları (AutoMapper/MailKit)"]
    end

    Adim1 --> Adim2 --> Adim3
```

---

*Bu rapor, `clover-note` backend projesinin mevcut kaynak kodları, 27 veritabanı migration'ı, controller ve servis katmanları satır satır analiz edilerek oluşturulmuştur.*
