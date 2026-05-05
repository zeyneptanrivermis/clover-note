# AcademicNotesPlatform — Web Frontend Görev Listesi (AI Resume Prompt)

## Bağlam

Angular + Tailwind CSS web frontend. Backend ASP.NET Core Clean Architecture.
Web: `/home/fridge/dev/AcademicNotesPlatform/web/`
Backend: `/home/fridge/dev/AcademicNotesPlatform/backend/`

Dark tema: `body.dark-mode` class'ı toggle ediliyor (`ThemeService`). Brand renk: `#22c55e` (green-500).
Twitter "Lights Out" dark palette: base `#000000`, surface `#16181c`, card `#202327`, border `#2f3336`.

## ÖNCELİK SIRASI

---

### 1. DARK TEMA OVERHAUL (KRİTİK)

**Sorun:** `styles.css`'teki global dark mode CSS'i `!important` ile Tailwind class'larını override ediyor ama selektörler çok agresif:
- `body.dark-mode [class*="bg-white"]` → tüm `bg-white` class'larını yakalar, messaging component'ini bozar
- `body.dark-mode [class*="bg-slate-"]` → tüm slate renklerini ezer, opacity modifier'ları (`bg-slate-50/40` gibi) de dahil
- Messaging component kendi CSS dosyasında `msg-*` class'larıyla dark mode yönetiyor ama global `!important` override'ları bunları eziyor

**Çözüm:** `styles.css` dark mode bloğunu yeniden yaz:
- `[class*="bg-white"]` ve `[class*="bg-slate-"]` gibi wildcard selektörleri kaldır
- Sadece explicit utility class'larını hedefle: `.bg-white`, `.bg-slate-50`, `.bg-slate-100` etc.
- `messages` feature'ının kendi CSS'i var (`messages.component.css`) — global dark mode messaging'e müdahale etmemeli. Messaging elemanlarını global dark mode'dan `body.dark-mode app-messages *` pattern'iyle muaf tut ya da messaging'e özgü override'ları sil.
- Dark tema renkleri zaten doğru (Twitter Lights Out): `--bg-dark-base: #000000`, `--bg-dark-surface: #16181c`, `--bg-dark-card: #202327`, `--border-dark: #2f3336`

---

### 2. COMMUNITY ABOUT/RULES BÖLÜMÜ (YÜKSEK)

**Backend:** `GET /api/community/{id}/rules` → `CommunityRuleDto[]` döner (`{ id, ruleName, ruleDescription, displayOrder }`)
**Backend:** `PUT /api/community/{id}/rules` → admin güncelleyebilir, max 5 kural, `UpdateCommunityRulesDto { rules: UpdateCommunityRuleRequest[] }`

**Mevcut durum:** Web'de hiç implement edilmemiş.

**Yapılacak:**
1. `community.service.ts`'e `getRules(id: string)` ve `updateRules(id: string, dto)` ekle
2. `community-detail.component.ts`'e rules yükleme + state ekle
3. `community-detail.component.html`'e community başlığının altına About section ekle:
   - Sol taraf: community description, banner, member count, creation date
   - Sağ sidebar veya alt bölüm: **Rules** — numaralı kart listesi (1. ruleName / ruleDescription)
   - Admin ise "Edit Rules" butonu → modal ile 1-5 kural düzenleme formu

---

### 3. POST DETAIL SAYFASI (YÜKSEK)

**Backend:** `GET /api/posts/{id}` → `PostDto` döner
**Service:** `post.service.ts`'te `getById(id: string): Observable<PostDto>` var
**Mevcut durum:** Route yok, component yok

**Yapılacak:**
1. `web/src/app/features/feed/post-detail/` klasörü oluştur
   - `post-detail.component.ts` — `ActivatedRoute`'dan `:id` al, `postService.getById()` çek
   - `post-detail.component.html` — büyük post görünümü, tam yorum listesi, poll oy verme
   - `post-detail.component.css`
2. `feed.module.ts`'e ekle ve route: `{ path: 'post/:id', component: PostDetailComponent }`
3. `app-routing.module.ts`'e gerek yok (feed module altında lazy loaded)
4. Feed ve profile'daki post kartlarına click handler: `router.navigate(['/feed/post', post.id])`
5. Post detail sayfasında:
   - Tam post içeriği (title, content, poll varsa interaktif)
   - Yazar profili linki
   - Tam yorum listesi (hepsi, paginated değil)
   - Yorum yazma alanı
   - Like butonu

---

### 4. PROFİL POSTS → AYRI SAYFA (ORTA)

**Mevcut durum:** Profile'da Posts tabında tüm postlar inline gösteriliyor, performans ve UX sorunu.

**Yapılacak:**
1. Profile posts tab'ında sadece **ilk 5 postu** göster
2. Altına "View all X posts →" linki ekle → `/profile/:userId/posts`
3. Yeni route + component: `web/src/app/features/profile/user-posts/`
   - `user-posts.component.ts` — userId'yi route'dan al, `postService.getUserPosts(userId)` çek
   - Sonsuz scroll veya pagination
4. `profile.module.ts` ve routing güncellemesi

---

### 5. CANLI LIKE/COMMENT GERİBİLDİRİMİ (ORTA)

**Mevcut durum:**
- Like toggle optimistic çalışıyor (`post.isLikedByMe` ve `post.likeCount` anında değişiyor) ✓
- Ama yorum sayısı (`post.commentCount`) yeni yorum eklenince güncellenmiyoryor — backend'e istek sonrası yeniden fetch gerekiyor
- Like animasyonu yok (kalp küçük scale ile animate etmeli)

**Yapılacak:**
1. Yorum başarıyla eklendikten sonra `post.commentCount++` optimistic update
2. Like butonuna `scale` animasyonu ekle: kalp ikonuna `.animate-ping` veya keyframe scale efekti
3. Like/unlike sonrası hata durumunda rollback (şu an yok)

---

### 6. POLL OY VERİMİ (ORTA)

**Mevcut durum:** Post kartlarında poll sonuçları statik gösteriliyor. `postService.vote()` var ama UI'ya bağlanmamış.

**Yapılacak:**
1. Post kartlarında poll option'larına tıklanınca `postService.vote(postId, { optionIds: [optId] })` çağrısı
2. Oy sonrası poll bar'larında yüzde gösterimi (progress bar)
3. Kullanıcı kendi oyunu görmeli (`myVotedOptionIds` property)
4. Post detail sayfasında da aynı mantık

---

### 7. ANİMASYONLAR (DÜŞÜK)

**Sorunlar:**
- `animate-fade + stagger-N` class'ları her liste render'ında tekrar oynanıyor (tab değişince stagger her seferinde sıfırlanıyor)
- Messaging animasyonu iyi (fadeInSlide 0.18s) ✓
- Post kartlarındaki hover efektleri iyi ✓

**Yapılacak:**
1. `@keyframes fadeIn` için `animation-fill-mode: both` ekle
2. List item'larına `animation-play-state: paused` başlangıçta, `IntersectionObserver` ile tetikleme (ya da en basiti: ilk render'da çalıştır, sonrakilerde çalıştırma)
3. Like efekti için `@keyframes heartPop { 0%,100%{transform:scale(1)} 50%{transform:scale(1.3)} }` 

---

## WEB'DE EKSİK OLAN DİĞER ÖZELLİKLER

Bunlar şu an için planlanmamış ama backend'de endpoint'leri var:

| Özellik | Backend Endpoint | Durum |
|---------|-----------------|-------|
| Notu bookmark'lama (web) | `POST /api/notebookmark/toggle/{noteId}` | Kısmen var (saved page) ama note-detail'da buton yok |
| Poll oy verme (web) | `POST /api/polls/{id}/vote` | Service var, UI yok |
| Community rules edit (admin) | `PUT /api/community/{id}/rules` | Hiç implement edilmemiş |
| Post detail sayfası | `GET /api/posts/{id}` | Hiç implement edilmemiş |
| User posts sayfası | `GET /api/posts/user/{userId}` | Profile'da inline, ayrı sayfa yok |
| Contribution grafik detay | `GET /api/contribution/...` | Profilde var ama web implementasyonu eksik olabilir |
| Note access management | Var | Implement edilmiş (son commit) |
| DM'den profil açma | Var | Conversation header'da link yok |
| Notification'ları tümünü oku | `POST /api/notification/mark-all-read` | UI'da tek tek işaretleme var, toplu yok |

---

## TEKNİK NOTLAR

- **Angular module yapısı**: Feature-based lazy loading. Her feature'ın kendi module'ü var.
- **Dark mode**: `body.dark-mode` class toggle. `ThemeService.toggleTheme()`. `styles.css` global override'lar. Messaging kendi `messages.component.css`'inde yönetiyor.
- **API base URL pattern**: Her servis kendi `baseUrl` getter'ında `window.location.protocol` ile port belirliyor (http→5000, https→9001)
- **API response wrapping**: Bazı endpoint'ler `ApiResponse<T> { succeeded, data, errors }` döner, bazıları direkt veri döner (SearchController, CollectionsController gibi). Her endpoint'i kontrol et.
- **Auth**: JWT Bearer token, `AuthService.getToken()` ile alınır, her istekte `Authorization: Bearer ${token}` header'ı eklenir.
- **Dark mode conflict**: `messages.component.css`'teki `msg-*` class'ları `body.dark-mode` selector'larıyla çalışıyor. Global `styles.css`'in messaging component'ini ezmemesi için global dark mode CSS'te `body.dark-mode` altındaki `[class*="bg-white"]` ve `[class*="bg-slate-"]` wildcard selektörlerini kaldır, sadece explicit class'ları hedefle.

---

## NASIL DEVAM EDİLİR

Bu dosyayı AI'a okut: "Bu dosyayı oku ve içindeki görevleri önem sırasına göre yap" veya belirli bir görev için "Bu dosyayı oku, 3. maddeyi yap (Post Detail Sayfası)" gibi.

Branch: `main` (ya da feature branch aç)
Build kontrol: `cd /home/fridge/dev/AcademicNotesPlatform/web && npm run build`
