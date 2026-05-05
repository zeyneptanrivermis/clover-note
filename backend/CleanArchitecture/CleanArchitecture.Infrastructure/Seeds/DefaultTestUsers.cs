using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Profiles;
using CleanArchitecture.Core.Entities;
using CleanArchitecture.Core.Enums;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Infrastructure.Models;
using Microsoft.AspNetCore.Identity;
using System;
using System.Threading.Tasks;
using UserEntity = CleanArchitecture.Core.Entities.Auth.User;

namespace CleanArchitecture.Infrastructure.Seeds;

public static class DefaultTestUsers
{
    private const string Password = "Zeynep12?";

    private record TestUserData(
        string FirstName,
        string LastName,
        string Email,
        string UserName,
        Universite University,
        Departman Department,
        string Bio,
        bool IsPrivate,
        Interests[] Interests
    );

    private static readonly TestUserData[] Users =
    [
        new("Ahmet", "Çelik", "ahmetcelik@example.com", "ahmetcelik",
            Universite.OrtadoguTeknikUniversitesi, Departman.BilgisayarMuhendisligi,
            "ODTÜ Bilgisayar Mühendisliği öğrencisi. Yazılım geliştirme ve robotik alanlarında çalışıyorum.",
            false, [Interests.Yazilim, Interests.Robotik, Interests.Oyun]),

        new("Zeynep", "Kaya", "zeynepkaya@example.com", "zeynepkaya",
            Universite.BogaziciUniversitesi, Departman.Matematik,
            "Boğaziçi Matematik bölümü öğrencisi. Sayısal analiz ve satranç tutkunu.",
            false, [Interests.Matematik, Interests.Satranc, Interests.Bulmaca]),

        new("Mehmet", "Yıldız", "mehmetyildiz@example.com", "mehmetyildiz",
            Universite.IstanbulTeknikUniversitesi, Departman.Fizik,
            "İTÜ Fizik bölümü. Astronomi ve kuantum mekaniği üzerine araştırmalar yapıyorum.",
            false, [Interests.Fizik, Interests.Astronomi, Interests.Kamp]),

        new("Ayşe", "Demir", "aysedemir@example.com", "aysedemir",
            Universite.HacettepeUniversitesi, Departman.Psikoloji,
            "Hacettepe Psikoloji öğrencisi. Mindfulness ve bilişsel psikoloji ile ilgileniyorum.",
            false, [Interests.Meditasyon, Interests.Yoga, Interests.Kitap]),

        new("Mustafa", "Arslan", "mustafaarslan@example.com", "mustafaarslan",
            Universite.BilkentUniversitesi, Departman.ElektrikElektronikMuhendisligi,
            "Bilkent EEE öğrencisi. Gömülü sistemler ve FPGA programlama üzerinde çalışıyorum.",
            false, [Interests.Muhendislik, Interests.Yazilim, Interests.Satranc]),

        new("Fatma", "Şahin", "fatmasahin@example.com", "fatmasahin",
            Universite.AnkaraUniversitesi, Departman.Tip,
            "Ankara Üniversitesi Tıp Fakültesi. Klinik araştırmalar ve spor hekimliği alanında gelişiyorum.",
            true, [Interests.Tip, Interests.Kosu, Interests.Yuzme]),

        new("İbrahim", "Aydın", "ibrahimaydin@example.com", "ibrahimaydin",
            Universite.MarmaraUniversitesi, Departman.EndustriMuhendisligi,
            "Marmara Endüstri Mühendisliği öğrencisi. Yatırım, lojistik ve masa oyunları ilgi alanlarım.",
            false, [Interests.Yatirim, Interests.Spor, Interests.MasaOyunlari]),

        new("Elif", "Yılmaz", "elifyilmaz@example.com", "elifyilmaz",
            Universite.IstanbulUniversitesi, Departman.Isletme,
            "İstanbul Üniversitesi İşletme. Girişimcilik, moda ve içerik üretimi ile uğraşıyorum.",
            false, [Interests.Moda, Interests.Blog, Interests.Podcast]),

        new("Ömer", "Doğan", "omerdogan@example.com", "omerdogan",
            Universite.SabanciUniversitesi, Departman.YazilimMuhendisligi,
            "Sabancı Yazılım Mühendisliği öğrencisi. Oyun geliştirme ve animasyon alanında projeler üretiyorum.",
            false, [Interests.Yazilim, Interests.Oyun, Interests.Animasyon]),

        new("Selin", "Çetin", "selincetin@example.com", "selincetin",
            Universite.KocUniversitesi, Departman.VeriBilimi,
            "Koç Üniversitesi Veri Bilimi öğrencisi. Makine öğrenmesi ve istatistiksel modelleme ile ilgileniyorum.",
            false, [Interests.Matematik, Interests.Blog, Interests.Podcast]),

        new("Hasan", "Polat", "hasanpolat@example.com", "hasanpolat",
            Universite.YildizTeknikUniversitesi, Departman.MakineMuhendisligi,
            "Yıldız Teknik Makine Mühendisliği. Termodinamik, bisiklet ve outdoor aktiviteler benim için vazgeçilmez.",
            false, [Interests.Muhendislik, Interests.Bisiklet, Interests.Kamp]),

        new("Neslihan", "Güneş", "neslihangunesh@example.com", "neslihangunesh",
            Universite.EgeUniversitesi, Departman.Kimya,
            "Ege Üniversitesi Kimya bölümü. Organik kimya araştırmaları yapıyorum, fotoğrafçılık tutkum var.",
            true, [Interests.Fizik, Interests.Fotograf, Interests.Pastaci]),

        new("Tarık", "Başaran", "tarikbasaran@example.com", "tarikbasaran",
            Universite.IstanbulUniversitesi, Departman.Hukuk,
            "İstanbul Hukuk Fakültesi öğrencisi. Uluslararası hukuk ve tarih alanlarında derinleşiyorum.",
            false, [Interests.Hukuk, Interests.Tarih, Interests.Kitap]),

        new("Gizem", "Koç", "gizemkoc@example.com", "gizemkoc",
            Universite.OrtadoguTeknikUniversitesi, Departman.Istatistik,
            "ODTÜ İstatistik bölümünde yüksek lisans öğrencisi. Biyoistatistik ve satranç ilgi alanlarım.",
            false, [Interests.Matematik, Interests.Satranc, Interests.Bulmaca]),

        new("Serkan", "Demirci", "serkandemirci@example.com", "serkandemirci",
            Universite.IstanbulTeknikUniversitesi, Departman.HavacilikVeUzayMuhendisligi,
            "İTÜ Havacılık ve Uzay Mühendisliği. Uzay araştırmaları, astronomi ve doğa yürüyüşleri tutkum.",
            false, [Interests.Astronomi, Interests.Fizik, Interests.Kamp]),

        new("Büşra", "Yurt", "busrayurt@example.com", "busrayurt",
            Universite.HacettepeUniversitesi, Departman.BiyomedikalMuhendisligi,
            "Hacettepe Biyomedikal Mühendisliği. Tıbbi cihaz tasarımı ve yoga ile zihin-beden dengesini önemsiyorum.",
            true, [Interests.Tip, Interests.Yoga, Interests.Fotograf]),

        new("Emre", "Kılıç", "emrekilic@example.com", "emrekilic",
            Universite.SabanciUniversitesi, Departman.YapayZekaMuhendisligi,
            "Sabancı Yapay Zeka Mühendisliği. Derin öğrenme, robotik ve animasyon projelerim var.",
            false, [Interests.Yazilim, Interests.Robotik, Interests.Animasyon]),

        new("Dilan", "Acar", "dilanacar@example.com", "dilanacar",
            Universite.AnkaraUniversitesi, Departman.UluslararasiIliskiler,
            "Ankara Uluslararası İlişkiler bölümü. Dil öğrenmeyi ve farklı kültürleri keşfetmeyi seviyorum.",
            false, [Interests.Seyahat, Interests.YabanciDil, Interests.Blog]),

        new("Kadir", "Özdemir", "kadirozdemir@example.com", "kadirozdemir",
            Universite.KocaeliUniversitesi, Departman.MekatronikMuhendisligi,
            "Kocaeli Mekatronik Mühendisliği. El işleri, robotik ve ahşap işleri projeler üretiyorum.",
            false, [Interests.Robotik, Interests.KendinYap, Interests.Marangozluk]),

        new("Merve", "Aktaş", "merveaktas@example.com", "merveaktas",
            Universite.MarmaraUniversitesi, Departman.Iktisat,
            "Marmara İktisat bölümü. Finans piyasaları, yatırım stratejileri ve podcast içerikleri ilgimi çekiyor.",
            false, [Interests.Yatirim, Interests.Kitap, Interests.Podcast]),
    ];

    public static async Task SeedAsync(
        UserManager<ApplicationUser> userManager,
        ApplicationDbContext dbContext)
    {
        foreach (var data in Users)
        {
            var existing = await userManager.FindByEmailAsync(data.Email);
            if (existing != null)
                continue;

            var appUser = new ApplicationUser
            {
                UserName = data.UserName,
                Email = data.Email,
                EmailConfirmed = true,
                PhoneNumberConfirmed = true
            };

            var result = await userManager.CreateAsync(appUser, Password);
            if (!result.Succeeded)
                continue;

            await userManager.AddToRoleAsync(appUser, Roles.Basic.ToString());

            var domainUser = new UserEntity
            {
                Name = data.FirstName,
                Surname = data.LastName,
                IdentityId = appUser.Id,
                IsActive = true
            };
            dbContext.AppUsers.Add(domainUser);
            await dbContext.SaveChangesAsync();

            dbContext.Profiles.Add(new UserProfile
            {
                UserId = domainUser.Id,
                Bio = data.Bio,
                University = data.University,
                Department = data.Department,
                IsPrivate = data.IsPrivate
            });

            dbContext.UserNotificationSettings.Add(new UserNotificationSettings
            {
                UserId = domainUser.Id,
                EmailNotifications = true,
                PushNotifications = true,
                FollowNotifications = true,
                CommentNotifications = true,
                CommunityNotifications = true,
                CalendarNotifications = true,
                BadgeNotifications = true
            });

            foreach (var interest in data.Interests)
            {
                dbContext.UserInterests.Add(new UserInterest
                {
                    UserId = domainUser.Id,
                    Interest = interest
                });
            }

            await dbContext.SaveChangesAsync();
        }
    }
}
