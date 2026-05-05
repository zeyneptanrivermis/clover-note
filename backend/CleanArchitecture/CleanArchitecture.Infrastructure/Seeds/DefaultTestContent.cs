using CleanArchitecture.Core.Entities.Communities;
using CleanArchitecture.Core.Entities.Interactions;
using CleanArchitecture.Core.Entities.Notes;
using CleanArchitecture.Core.Entities.Posts;
using CleanArchitecture.Core.Entities.QA;
using CleanArchitecture.Core.Entities.Repositories;
using CleanArchitecture.Core.Entities.Social;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Infrastructure.Contexts;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using UserEntity = CleanArchitecture.Core.Entities.Auth.User;

namespace CleanArchitecture.Infrastructure.Seeds;

public static class DefaultTestContent
{
    public static async Task SeedAsync(ApplicationDbContext db)
    {
        // Idempotency guard
        if (await db.Communities.IgnoreQueryFilters().AnyAsync(c => c.Name == "Yazılım Geliştirici Topluluğu"))
            return;

        // ── Load test users ──────────────────────────────────────────────────
        var emails = new[]
        {
            "ahmetcelik@example.com",   // 0  Ahmet
            "zeynepkaya@example.com",   // 1  Zeynep
            "mehmetyildiz@example.com", // 2  Mehmet
            "aysedemir@example.com",    // 3  Ayşe
            "mustafaarslan@example.com",// 4  Mustafa
            "fatmasahin@example.com",   // 5  Fatma
            "ibrahimaydin@example.com", // 6  İbrahim
            "elifyilmaz@example.com",   // 7  Elif
            "omerdogan@example.com",    // 8  Ömer
            "selincetin@example.com",   // 9  Selin
            "hasanpolat@example.com",   // 10 Hasan
            "neslihangunesh@example.com",// 11 Neslihan
            "tarikbasaran@example.com", // 12 Tarık
            "gizemkoc@example.com",     // 13 Gizem
            "serkandemirci@example.com",// 14 Serkan
            "busrayurt@example.com",    // 15 Büşra
            "emrekilic@example.com",    // 16 Emre
            "dilanacar@example.com",    // 17 Dilan
            "kadirozdemir@example.com", // 18 Kadir
            "merveaktas@example.com",   // 19 Merve
        };

        // Users are linked via IdentityId → ApplicationUser.Email
        var identityUsers = await db.Users
            .Where(u => emails.Contains(u.Email))
            .ToListAsync();

        var identityMap = identityUsers.ToDictionary(u => u.Email!, u => u.Id);

        var appUsers = await db.AppUsers
            .IgnoreQueryFilters()
            .Where(u => u.IsActive && u.DeletedAt == null)
            .ToListAsync();

        // Build lookup by index matching the emails array
        UserEntity? FindUser(string email)
        {
            if (!identityMap.TryGetValue(email, out var identityId)) return null;
            return appUsers.FirstOrDefault(u => u.IdentityId == identityId);
        }

        var users = emails.Select(FindUser).ToArray();

        // If users haven't been seeded yet, abort
        if (users.Any(u => u is null)) return;

        // Convenience aliases
        var ahmet    = users[0]!;
        var zeynep   = users[1]!;
        var mehmet   = users[2]!;
        var ayse     = users[3]!;
        var mustafa  = users[4]!;
        var fatma    = users[5]!;
        var ibrahim  = users[6]!;
        var elif     = users[7]!;
        var omer     = users[8]!;
        var selin    = users[9]!;
        var hasan    = users[10]!;
        var neslihan = users[11]!;
        var tarik    = users[12]!;
        var gizem    = users[13]!;
        var serkan   = users[14]!;
        var busra    = users[15]!;
        var emre     = users[16]!;
        var dilan    = users[17]!;
        var kadir    = users[18]!;
        var merve    = users[19]!;

        // ── Tags ─────────────────────────────────────────────────────────────
        var tagNames = new[] { "Algoritma", "Veri Yapısı", "Fizik", "Kuantum", "Hukuk", "Python", "MachineLearning", "İstatistik" };
        var tags = new Dictionary<string, Tag>();
        foreach (var name in tagNames)
        {
            var tag = new Tag { Name = name };
            db.Tags.Add(tag);
            tags[name] = tag;
        }
        await db.SaveChangesAsync();

        // ── Follows ──────────────────────────────────────────────────────────
        var follows = new (UserEntity from, UserEntity to)[]
        {
            (ahmet,   omer),   (ahmet,   emre),  (ahmet,   mustafa), (ahmet,   selin),
            (zeynep,  gizem),  (zeynep,  selin), (zeynep,  ayse),    (zeynep,  mehmet),
            (mehmet,  serkan), (mehmet,  hasan), (mehmet,  zeynep),
            (omer,    ahmet),  (omer,    emre),
            (emre,    ahmet),  (emre,    omer),  (emre,    selin),
            (selin,   zeynep), (selin,   emre),
            (tarik,   gizem),
            (elif,    merve),  (elif,    dilan),  (elif,    ibrahim),
            (fatma,   busra),  (fatma,   ayse),
            (gizem,   zeynep), (gizem,   tarik),
            (serkan,  mehmet), (serkan,  hasan),
            (kadir,   emre),   (kadir,   ahmet),
            (ibrahim, elif),   (ibrahim, merve),
            (merve,   ibrahim),(merve,   dilan),
            (hasan,   kadir),  (hasan,   serkan),
            (neslihan,fatma),  (neslihan,busra),
            (busra,   fatma),  (busra,   neslihan),
            (mustafa, ahmet),  (mustafa, emre),
            (ayse,    fatma),  (ayse,    zeynep),
            (dilan,   elif),   (dilan,   merve),
        };
        foreach (var (from, to) in follows)
        {
            db.Follows.Add(new Follow
            {
                FollowerId  = from.Id,
                FollowingId = to.Id,
                Status      = FollowStatus.Following,
                CreatedAt   = DateTime.UtcNow
            });
        }
        await db.SaveChangesAsync();

        // ── Communities ──────────────────────────────────────────────────────

        // 1. Yazılım Geliştirici Topluluğu
        var comYazilim = new Community
        {
            OwnerId     = ahmet.Id,
            Name        = "Yazılım Geliştirici Topluluğu",
            Description = "Algoritma, yazılım mimarisi ve proje geliştirme üzerine tartışmalar. Her seviyeden geliştirici bekliyoruz.",
            Visibility  = VisibilityType.Public,
            Category    = CommunityCategory.Teknoloji,
            MemberCount = 5,
            IsActive    = true
        };
        db.Communities.Add(comYazilim);
        await db.SaveChangesAsync();

        db.CommunityRules.AddRange(
            new CommunityRule { CommunityId = comYazilim.Id, DisplayOrder = 1, RuleName = "Saygılı Ol", RuleDescription = "Diğer üyelere saygılı ve yapıcı bir şekilde geri bildirim ver." },
            new CommunityRule { CommunityId = comYazilim.Id, DisplayOrder = 2, RuleName = "Konuya Odaklan", RuleDescription = "Paylaşımların yazılım, algoritma veya teknoloji ile ilgili olmalıdır." }
        );
        db.CommunityMembers.AddRange(
            new CommunityMember { CommunityId = comYazilim.Id, UserId = ahmet.Id,   Role = CommunityMemberRole.Owner,  JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comYazilim.Id, UserId = mustafa.Id, Role = CommunityMemberRole.Moderator, JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comYazilim.Id, UserId = omer.Id,    Role = CommunityMemberRole.Member, JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comYazilim.Id, UserId = emre.Id,    Role = CommunityMemberRole.Member, JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comYazilim.Id, UserId = selin.Id,   Role = CommunityMemberRole.Member, JoinedAt = DateTime.UtcNow }
        );
        await db.SaveChangesAsync();

        // 2. Bilim ve Araştırma Kulübü
        var comBilim = new Community
        {
            OwnerId     = zeynep.Id,
            Name        = "Bilim ve Araştırma Kulübü",
            Description = "Fizik, matematik, kimya ve doğa bilimlerine dair araştırmalar ve akademik tartışmalar için bir araya geliyoruz.",
            Visibility  = VisibilityType.Public,
            Category    = CommunityCategory.Bilim,
            MemberCount = 6,
            IsActive    = true
        };
        db.Communities.Add(comBilim);
        await db.SaveChangesAsync();

        db.CommunityRules.AddRange(
            new CommunityRule { CommunityId = comBilim.Id, DisplayOrder = 1, RuleName = "Kaynak Belirt", RuleDescription = "Bilimsel iddialar için kaynak ve referans paylaşmak zorunludur." },
            new CommunityRule { CommunityId = comBilim.Id, DisplayOrder = 2, RuleName = "Akademik Dil", RuleDescription = "Tartışmalar akademik ve nesnel bir dilde yürütülmelidir." }
        );
        db.CommunityMembers.AddRange(
            new CommunityMember { CommunityId = comBilim.Id, UserId = zeynep.Id,   Role = CommunityMemberRole.Owner,    JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comBilim.Id, UserId = mehmet.Id,   Role = CommunityMemberRole.Moderator,JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comBilim.Id, UserId = gizem.Id,    Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comBilim.Id, UserId = neslihan.Id, Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comBilim.Id, UserId = serkan.Id,   Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comBilim.Id, UserId = fatma.Id,    Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow }
        );
        await db.SaveChangesAsync();

        // 3. Kariyer & Kişisel Gelişim
        var comKariyer = new Community
        {
            OwnerId     = elif.Id,
            Name        = "Kariyer & Kişisel Gelişim",
            Description = "Staj, iş başvuruları, mülakat teknikleri ve kişisel gelişim üzerine deneyim paylaşımları.",
            Visibility  = VisibilityType.Public,
            Category    = CommunityCategory.Egitim,
            MemberCount = 6,
            IsActive    = true
        };
        db.Communities.Add(comKariyer);
        await db.SaveChangesAsync();

        db.CommunityRules.AddRange(
            new CommunityRule { CommunityId = comKariyer.Id, DisplayOrder = 1, RuleName = "Deneyim Paylaş", RuleDescription = "Sadece kendi deneyimlerinizi paylaşın, başkasının adına konuşmayın." },
            new CommunityRule { CommunityId = comKariyer.Id, DisplayOrder = 2, RuleName = "Reklam Yasak", RuleDescription = "Ticari amaçlı paylaşımlar ve reklam içerikleri yasaktır." }
        );
        db.CommunityMembers.AddRange(
            new CommunityMember { CommunityId = comKariyer.Id, UserId = elif.Id,    Role = CommunityMemberRole.Owner,    JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comKariyer.Id, UserId = ibrahim.Id, Role = CommunityMemberRole.Moderator,JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comKariyer.Id, UserId = dilan.Id,   Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comKariyer.Id, UserId = merve.Id,   Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comKariyer.Id, UserId = ayse.Id,    Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow },
            new CommunityMember { CommunityId = comKariyer.Id, UserId = tarik.Id,   Role = CommunityMemberRole.Member,   JoinedAt = DateTime.UtcNow }
        );
        await db.SaveChangesAsync();

        // ── Repositories ─────────────────────────────────────────────────────

        // Repo 1
        var repoAlgo = new Core.Entities.Repositories.Repository
        {
            OwnerId     = ahmet.Id,
            Name        = "Algoritmalar ve Veri Yapıları",
            Description = "Temel algoritma dersleri, karmaşıklık analizleri ve örnek implementasyonlar.",
            Visibility  = VisibilityType.Public,
            Color       = "#4A90E2"
        };
        db.Repositories.Add(repoAlgo);
        await db.SaveChangesAsync();

        db.RepositoryMembers.AddRange(
            new RepositoryMember { RepositoryId = repoAlgo.Id, UserId = ahmet.Id,   Role = RepositoryMemberRole.Owner,  JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoAlgo.Id, UserId = omer.Id,    Role = RepositoryMemberRole.Contributor, JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoAlgo.Id, UserId = emre.Id,    Role = RepositoryMemberRole.Contributor, JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoAlgo.Id, UserId = mustafa.Id, Role = RepositoryMemberRole.Member, JoinedAt = DateTime.UtcNow }
        );
        await db.SaveChangesAsync();

        // Repo 2
        var repoFizik = new Core.Entities.Repositories.Repository
        {
            OwnerId     = mehmet.Id,
            Name        = "Fizik Notları 2024-2025",
            Description = "Klasik mekanik, termodinamik ve kuantum fiziği ders notları.",
            Visibility  = VisibilityType.Public,
            Color       = "#E24A4A"
        };
        db.Repositories.Add(repoFizik);
        await db.SaveChangesAsync();

        db.RepositoryMembers.AddRange(
            new RepositoryMember { RepositoryId = repoFizik.Id, UserId = mehmet.Id, Role = RepositoryMemberRole.Owner,  JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoFizik.Id, UserId = serkan.Id, Role = RepositoryMemberRole.Contributor, JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoFizik.Id, UserId = gizem.Id,  Role = RepositoryMemberRole.Member, JoinedAt = DateTime.UtcNow }
        );
        await db.SaveChangesAsync();

        // Repo 3
        var repoHukuk = new Core.Entities.Repositories.Repository
        {
            OwnerId     = tarik.Id,
            Name        = "Hukuk Ders Materyalleri",
            Description = "Medeni hukuk, ceza hukuku ve uluslararası hukuk ders notları. Kısıtlı erişim.",
            Visibility  = VisibilityType.Private,
            Color       = "#2ECC71"
        };
        db.Repositories.Add(repoHukuk);
        await db.SaveChangesAsync();

        db.RepositoryMembers.AddRange(
            new RepositoryMember { RepositoryId = repoHukuk.Id, UserId = tarik.Id, Role = RepositoryMemberRole.Owner,  JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoHukuk.Id, UserId = gizem.Id, Role = RepositoryMemberRole.Member, JoinedAt = DateTime.UtcNow }
        );
        await db.SaveChangesAsync();

        // Repo 4
        var repoVeri = new Core.Entities.Repositories.Repository
        {
            OwnerId     = selin.Id,
            Name        = "Veri Bilimi Projeleri",
            Description = "Makine öğrenmesi projeleri, veri analizi notebook'ları ve model deneyleri.",
            Visibility  = VisibilityType.Public,
            Color       = "#9B59B6"
        };
        db.Repositories.Add(repoVeri);
        await db.SaveChangesAsync();

        db.RepositoryMembers.AddRange(
            new RepositoryMember { RepositoryId = repoVeri.Id, UserId = selin.Id,  Role = RepositoryMemberRole.Owner,  JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoVeri.Id, UserId = emre.Id,   Role = RepositoryMemberRole.Contributor, JoinedAt = DateTime.UtcNow },
            new RepositoryMember { RepositoryId = repoVeri.Id, UserId = zeynep.Id, Role = RepositoryMemberRole.Member, JoinedAt = DateTime.UtcNow }
        );
        await db.SaveChangesAsync();

        // ── Notes ────────────────────────────────────────────────────────────
        const string PdfUrl  = "https://example.com/placeholder.pdf";
        const string PdfType = "application/pdf";

        Note AddNote(Guid creatorId, Guid? repoId, string title, string desc, VisibilityType vis = VisibilityType.Public)
        {
            var note = new Note
            {
                CreatorId    = creatorId,
                RepositoryId = repoId,
                Title        = title,
                Description  = desc,
                FileUrl      = PdfUrl,
                FileType     = PdfType,
                Visibility   = vis,
                ShareCount   = 0
            };
            db.Notes.Add(note);
            return note;
        }

        // Repo 1 – Algoritma notları
        var noteAgac   = AddNote(ahmet.Id,  repoAlgo.Id,  "Ağaç Veri Yapıları",      "Binary tree, BST, AVL, Red-Black tree yapılarının karşılaştırmalı analizi.");
        var noteGraf   = AddNote(omer.Id,   repoAlgo.Id,  "Graf Algoritmaları",       "BFS, DFS, Dijkstra ve Floyd-Warshall algoritmalarının implementasyonları.");
        var noteDp     = AddNote(emre.Id,   repoAlgo.Id,  "Dinamik Programlama",      "Memoization, tabulation yöntemleri ve klasik DP problemleri (Knapsack, LCS).");

        // Repo 2 – Fizik notları
        var noteKuant  = AddNote(mehmet.Id, repoFizik.Id, "Kuantum Mekaniği Giriş",   "Dalga-parçacık ikiliği, Schrödinger denklemi ve belirsizlik ilkesi.");
        var noteTermo  = AddNote(serkan.Id, repoFizik.Id, "Termodinamik Yasaları",    "Termodinamiğin dört yasası, entropi kavramı ve Carnot döngüsü.");

        // Repo 3 – Hukuk notları
        var noteMedeni = AddNote(tarik.Id,  repoHukuk.Id, "Medeni Hukuk Özeti",       "Kişiler hukuku, aile hukuku ve miras hukukuna giriş.", VisibilityType.Shared);
        var noteCeza   = AddNote(tarik.Id,  repoHukuk.Id, "Ceza Hukuku Notları",      "Suç teorisi, ceza sorumluluğu ve TCK temel maddeleri.", VisibilityType.Shared);

        // Repo 4 – Veri bilimi
        var noteML     = AddNote(selin.Id,  repoVeri.Id,  "Makine Öğrenmesi Temelleri","Supervised/unsupervised öğrenme, bias-variance tradeoff ve model seçimi.");
        var notePython = AddNote(emre.Id,   repoVeri.Id,  "Python ile Veri Analizi",  "Pandas, NumPy ve Matplotlib kullanarak veri temizleme ve görselleştirme.");

        // Repo bağımsız public not
        var noteOzel   = AddNote(gizem.Id,  null,         "İstatistik Özet Rehberi",  "Hipotez testleri, güven aralıkları ve regresyon analizi özet notları.");

        await db.SaveChangesAsync();

        // Note Tags
        void Tag(Note note, params string[] tagNames2)
        {
            foreach (var t in tagNames2)
                if (tags.TryGetValue(t, out var tag))
                    db.NoteTags.Add(new NoteTag { NoteId = note.Id, TagId = tag.Id });
        }

        Tag(noteAgac,   "Algoritma", "Veri Yapısı");
        Tag(noteGraf,   "Algoritma");
        Tag(noteDp,     "Algoritma");
        Tag(noteKuant,  "Fizik", "Kuantum");
        Tag(noteTermo,  "Fizik");
        Tag(noteMedeni, "Hukuk");
        Tag(noteCeza,   "Hukuk");
        Tag(noteML,     "MachineLearning", "Python");
        Tag(notePython, "Python");
        Tag(noteOzel,   "İstatistik");
        await db.SaveChangesAsync();

        // Note Likes
        var noteLikes = new (UserEntity user, Note note)[]
        {
            (omer, noteAgac), (emre, noteAgac), (mustafa, noteAgac), (selin, noteAgac),
            (ahmet, noteGraf), (emre, noteGraf),
            (ahmet, noteDp), (mustafa, noteDp),
            (serkan, noteKuant), (gizem, noteKuant), (zeynep, noteKuant),
            (mehmet, noteTermo), (serkan, noteTermo),
            (selin, noteML), (emre, noteML), (zeynep, noteML), (gizem, noteML),
            (selin, notePython), (emre, notePython),
            (zeynep, noteOzel), (mehmet, noteOzel), (fatma, noteOzel),
        };
        foreach (var (u, n) in noteLikes)
            db.NoteLikes.Add(new NoteLike { UserId = u.Id, NoteId = n.Id });
        await db.SaveChangesAsync();

        // Note Views
        var noteViewPairs = new (UserEntity user, Note note)[]
        {
            (omer, noteAgac), (emre, noteAgac), (mustafa, noteAgac), (selin, noteAgac), (zeynep, noteAgac),
            (ahmet, noteGraf), (emre, noteGraf), (mustafa, noteGraf),
            (ahmet, noteDp),
            (serkan, noteKuant), (gizem, noteKuant), (zeynep, noteKuant), (fatma, noteKuant),
            (mehmet, noteTermo), (serkan, noteTermo), (hasan, noteTermo),
            (selin, noteML), (emre, noteML), (zeynep, noteML), (gizem, noteML), (ahmet, noteML),
            (selin, notePython), (emre, notePython), (ahmet, notePython),
            (zeynep, noteOzel), (mehmet, noteOzel), (fatma, noteOzel), (gizem, noteOzel),
        };
        foreach (var (u, n) in noteViewPairs)
            db.NoteViews.Add(new NoteView { UserId = u.Id, NoteId = n.Id, ViewedAt = DateTime.UtcNow });
        await db.SaveChangesAsync();

        // Note Bookmarks
        var bookmarks = new (UserEntity user, Note note)[]
        {
            (emre, noteAgac), (mustafa, noteAgac),
            (ahmet, noteGraf),
            (gizem, noteKuant), (zeynep, noteKuant),
            (selin, noteML), (zeynep, noteML),
            (emre, notePython),
            (zeynep, noteOzel), (selin, noteOzel),
        };
        foreach (var (u, n) in bookmarks)
            db.NoteBookmarks.Add(new NoteBookmark { UserId = u.Id, NoteId = n.Id, SavedAt = DateTime.UtcNow });
        await db.SaveChangesAsync();

        // ── Posts ────────────────────────────────────────────────────────────

        // Community 1 posts
        var postAlgorithm = new Post
        {
            CommunityId = comYazilim.Id,
            UserId      = ahmet.Id,
            PostType    = PostType.Standard,
            Title       = "Yeni Proje: Açık Kaynak Algoritma Kütüphanesi",
            Content     = "Topluluğumuz için C# ile yazılmış, kapsamlı ve iyi dokümante edilmiş bir algoritma kütüphanesi oluşturuyorum. Katkıda bulunmak isteyen var mı? GitHub linkini paylaşacağım.",
            LikeCount   = 0,
            CommentCount= 0,
            ViewCount   = 0
        };
        db.Posts.Add(postAlgorithm);
        await db.SaveChangesAsync();

        var postQuestion1 = new Post
        {
            CommunityId = comYazilim.Id,
            UserId      = omer.Id,
            PostType    = PostType.Standard,
            Title       = "REST API tasarımında versiyonlama stratejisi nasıl seçilmeli?",
            Content     = "URL versiyonlama (v1/v2) mı yoksa header tabanlı versiyonlama mı daha iyi? Büyük ölçekli bir projem için hangisini tercih edersiniz?",
            LikeCount   = 0,
            CommentCount= 0,
            ViewCount   = 0
        };
        db.Posts.Add(postQuestion1);
        await db.SaveChangesAsync();

        // Community 2 posts
        var postFizik = new Post
        {
            CommunityId = comBilim.Id,
            UserId      = mehmet.Id,
            PostType    = PostType.Standard,
            Title       = "Kuantum Bilgisayarlar ve Kriptografi: Geleceğe Bakış",
            Content     = "Kuantum hesaplama, mevcut şifreleme yöntemlerini tehdit edebilir. Post-kuantum kriptografi standartlarına NIST'in son kararları hakkında ne düşünüyorsunuz?",
            LikeCount   = 0,
            CommentCount= 0,
            ViewCount   = 0
        };
        db.Posts.Add(postFizik);
        await db.SaveChangesAsync();

        var postSoru2 = new Post
        {
            CommunityId = comBilim.Id,
            UserId      = gizem.Id,
            PostType    = PostType.Standard,
            Title       = "Bayes istatistiği mi, frekansçı yaklaşım mı?",
            Content     = "Doktora araştırmamda hangi istatistiksel yaklaşımı kullanmalıyım? Bayesci yaklaşımın avantajları neler?",
            LikeCount   = 0,
            CommentCount= 0,
            ViewCount   = 0
        };
        db.Posts.Add(postSoru2);
        await db.SaveChangesAsync();

        // Community 3 posts
        var postStaj = new Post
        {
            CommunityId = comKariyer.Id,
            UserId      = elif.Id,
            PostType    = PostType.Standard,
            Title       = "2025 Yaz Stajı Başvuru Takvimi",
            Content     = "Büyük teknoloji şirketlerinin staj başvuruları Ekim'de açılıyor. Google, Microsoft, Meta için erken başvuru yapmak isteyenlere detayları paylaşıyorum.",
            LikeCount   = 0,
            CommentCount= 0,
            ViewCount   = 0
        };
        db.Posts.Add(postStaj);
        await db.SaveChangesAsync();

        var postSoru3 = new Post
        {
            CommunityId = comKariyer.Id,
            UserId      = ibrahim.Id,
            PostType    = PostType.Standard,
            Title       = "CV için en etkili proje deneyimi nasıl sunulmalı?",
            Content     = "Akademik projeler mi yoksa kişisel projeler mi işvereni daha çok etkiliyor? Deneyimlerinizi paylaşır mısınız?",
            LikeCount   = 0,
            CommentCount= 0,
            ViewCount   = 0
        };
        db.Posts.Add(postSoru3);
        await db.SaveChangesAsync();

        // Personal feed posts (no community)
        var postPersonal1 = new Post
        {
            CommunityId  = null,
            UserId       = selin.Id,
            PostType     = PostType.Standard,
            Title        = "Veri Bilimi Not Serim Tamamlandı",
            Content      = "Makine öğrenmesi ve Python veri analizi notlarımı depoma ekledim. Herkese açık, faydalanmak isteyenler göz atabilir!",
            LinkedNoteId = noteML.Id,
            LikeCount    = 0,
            CommentCount = 0,
            ViewCount    = 0
        };
        db.Posts.Add(postPersonal1);
        await db.SaveChangesAsync();

        var postPersonal2 = new Post
        {
            CommunityId  = null,
            UserId       = zeynep.Id,
            PostType     = PostType.Standard,
            Title        = "İstatistik Özet Rehberi - Takipçilerimle Paylaşıyorum",
            Content      = "Sınav döneminde hazırladığım istatistik özet notlarını herkesin erişimine açtım. Umarım faydalı olur.",
            LinkedNoteId = noteOzel.Id,
            LikeCount    = 0,
            CommentCount = 0,
            ViewCount    = 0
        };
        db.Posts.Add(postPersonal2);
        await db.SaveChangesAsync();

        // Post Likes
        var postLikes = new (UserEntity user, Post post)[]
        {
            (omer, postAlgorithm), (emre, postAlgorithm), (mustafa, postAlgorithm), (selin, postAlgorithm),
            (ahmet, postQuestion1), (emre, postQuestion1), (mustafa, postQuestion1),
            (serkan, postFizik), (gizem, postFizik), (zeynep, postFizik), (fatma, postFizik),
            (zeynep, postSoru2), (mehmet, postSoru2), (fatma, postSoru2),
            (dilan, postStaj), (merve, postStaj), (ayse, postStaj), (tarik, postStaj), (ibrahim, postStaj),
            (elif, postSoru3), (merve, postSoru3), (ayse, postSoru3),
            (emre, postPersonal1), (zeynep, postPersonal1), (gizem, postPersonal1), (ahmet, postPersonal1),
            (selin, postPersonal2), (mehmet, postPersonal2), (gizem, postPersonal2),
        };
        foreach (var (u, p) in postLikes)
            db.PostLikes.Add(new PostLike { UserId = u.Id, PostId = p.Id });
        await db.SaveChangesAsync();

        // Post Comments
        var postComments = new (Guid postId, Guid userId, string content, Guid? parentId)[]
        {
            (postAlgorithm.Id, omer.Id,    "Harika fikir! Ben de katkıda bulunmak isterim, özellikle graph algoritmaları bölümüne.", null),
            (postAlgorithm.Id, emre.Id,    "Sorting ve searching algoritmalarına da yer verilirse mükemmel olur.", null),
            (postAlgorithm.Id, mustafa.Id, "Benchmarking için test suite de eklenir mi?", null),

            (postQuestion1.Id, ahmet.Id,   "URL versiyonlama daha görünür ve RESTful standartlarına daha uygun, büyük projelerde tercih edilir.", null),
            (postQuestion1.Id, emre.Id,    "Header tabanlı versiyonlama API'yi daha temiz tutar ama debug etmesi zor olabiliyor.", null),

            (postFizik.Id, serkan.Id,  "NIST'in CRYSTALS-Kyber seçimi gerçekten önemli bir adım. Lattice tabanlı şifreleme umut verici.", null),
            (postFizik.Id, gizem.Id,   "Shor algoritması RSA'yı kırabiliyor ama quantum bilgisayarlar henüz yeterli qubit sayısına ulaşamadı.", null),

            (postSoru2.Id, zeynep.Id, "Bayesci yaklaşım, prior bilgisi olan durumlarda çok güçlü. Küçük örneklem büyüklüklerinde özellikle avantajlı.", null),
            (postSoru2.Id, mehmet.Id, "Araştırma alanına göre değişir; eğer yorumlanabilirlik önemliyse frekansçı yaklaşım daha kolay kabul görür.", null),

            (postStaj.Id, dilan.Id,   "Google'ın son başvuru tarihi ne zaman? Geçen sene çok erken kapandı.", null),
            (postStaj.Id, merve.Id,   "Finans sektörü için de benzer bir rehber hazırlanabilir mi?", null),
            (postStaj.Id, elif.Id,    "Finans stajları için JPMorgan, Goldman Sachs Ocak'ta açılıyor, takipte kalın!", null),

            (postSoru3.Id, elif.Id,   "Kişisel projeler daha çok ilgi çekiyor, özellikle somut sonuçları olanlar. Rakamlarla ifade etmeye çalışın.", null),
            (postSoru3.Id, ayse.Id,   "İki satır teknik açıklama yeterli, asıl önemli olan projenin etkisi ve ne öğrendiğiniz.", null),
        };
        foreach (var (postId, userId, content, parentId) in postComments)
        {
            db.PostComments.Add(new PostComment
            {
                PostId          = postId,
                UserId          = userId,
                Content         = content,
                ParentCommentId = parentId,
                IsAnswer        = false,
                IsAccepted      = false
            });
        }
        await db.SaveChangesAsync();

        // QA Answers for Question posts
        db.QaAnswers.AddRange(
            new QaAnswer { PostId = postQuestion1.Id, UserId = ahmet.Id, Content = "URL versiyonlama (/api/v1/users) büyük ekiplerle çalışırken daha kolay anlaşılır ve swagger dokümantasyonuyla da daha iyi entegre olur. Benim tercihim bu yönde.", VoteCount = 3, IsAccepted = true },
            new QaAnswer { PostId = postQuestion1.Id, UserId = emre.Id,  Content = "Header versiyonlama (Accept: application/vnd.api.v2+json) URI'yi temiz tutar. Netflix ve GitHub bu yaklaşımı kullanıyor.", VoteCount = 1, IsAccepted = false },
            new QaAnswer { PostId = postSoru2.Id, UserId = zeynep.Id, Content = "Doktora araştırmalarında Bayesci yaklaşım özellikle az veriyle çalışılırken ve prior bilgisi entegre edilmek istendiğinde çok güçlüdür. Stan veya PyMC3 ile başlamanızı öneririm.", VoteCount = 5, IsAccepted = true },
            new QaAnswer { PostId = postSoru3.Id, UserId = elif.Id, Content = "CV'de projeyi şöyle sunun: 'Problem → Çözüm → Ölçülebilir sonuç'. Örnek: %30 performans artışı sağladım gibi somut rakamlar verilmesi çok daha etkili.", VoteCount = 7, IsAccepted = true }
        );
        await db.SaveChangesAsync();
    }
}
