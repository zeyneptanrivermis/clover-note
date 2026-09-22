# 🍀 CloverNote — Akademik Not Paylaşımı ve Topluluk Platformu

**CloverNote**, üniversite öğrencileri, akademisyenler ve araştırmacılar için tasarlanmış yeni nesil bir akademik iş birliği, not paylaşımı ve sosyal öğrenme ekosistemidir. 

Öğrencilerin ders notlarını güvenle saklamalarını, üniversite veya bölüm topluluklarında organize olmalarını, derslere özel soru-cevap tartışmaları yürütmelerini ve sınav takvimlerini senkronize yönetmelerini sağlar.

---

## 🏗️ Proje Mimarisi ve Ekosistem

CloverNote monorepo yapısında üç ana platformdan oluşmaktadır:

* **📱 Mobil Uygulama (`/mobile`):** Flutter ile geliştirilen, hem iOS hem de Android cihazlarda yüksek performanslı, akıcı ve bildirim odaklı çalışan mobil deneyim.
* **🌐 Web Uygulaması (`/web`):** Angular ve Tailwind CSS ile geliştirilen, geniş ekranlarda not okuma, ders repoları yönetimi ve masaüstü kullanımına optimize edilmiş web platformu.
* **⚙️ Backend API (`/backend`):** .NET 8 (Clean Architecture) ve Supabase Managed PostgreSQL altyapısıyla geliştirilen, güvenli, ölçeklenebilir REST API ve SignalR gerçek zamanlı iletişim motoru.

---

## ✨ Temel Özellikler

* **Ders Repoları ve Not Yönetimi:** Üniversite, fakülte ve ders bazında not arşivleme, PDF önizleme, versiyon geçmişi ve favorilere/koleksiyonlara ekleme.
* **Satıriçi (Inline) Yorumlar:** Not sayfalarında veya satırlarında belirli noktalara soru ve açıklama bırakabilme.
* **Akademik Topluluklar:** Üniversite kulüpleri veya ders çalışma grupları için duyuru, üyelik rolleri ve moderasyon araçları.
* **Soru-Cevap (Q&A):** Anlaşılmayan konular için soru açma, yanıtlama, oylama ve kabul edilen cevabı öne çıkarma.
* **Akademik Takvim ve Hatırlatıcılar:** Vize, final, ödev teslim tarihleri ve grup çalışma etkinliklerinin takvimi.
* **Güvenlik ve Doğrulama:** 6 haneli OTP e-posta doğrulama, JWT kimlik yönetimi ve 15 günlük GDPR hesap dondurma/kurtarma mekanizması.
* **Anlık Bildirimler:** Firebase Cloud Messaging (FCM) ile mobil push ve SignalR ile uygulama içi canlı bildirimler.

---

## 🚀 Projede Eksik Olanlar ve Gelecek Yol Haritası (Roadmap)

CloverNote'un mevcut temel altyapısı tamamlanmış olup, platformu daha da güçlendirecek planlanan geliştirmeler aşağıdadır:

### 1. 🤖 Yapay Zeka Destekli Not Asistanı (AI Study Companion)
* Yüklenen PDF ve ders notlarından otomatik özet çıkarma.
* Not içeriklerine dayalı olarak sınav öncesi pratik testleri ve bilgi kartları (flashcards) üreten RAG/LLM entegrasyonu.

### 2. 📝 Eşzamanlı Birlikte Not Alma (Real-Time Collaborative Editing)
* Birden fazla öğrencinin aynı not üzerinde eşzamanlı çalışabilmesi (Notion / Google Docs tarzı blok tabanlı editör).
* Tablet kullanıcıları için el yazısı, stylus kalem ve canvas çizim desteği.

### 3. 🔍 Semantik ve Vektörel Arama (Semantic Search)
* Yalnızca başlık veya etiket değil; el yazısı tanıma (OCR) ve döküman içi anlamsal vektör araması ile tam aradığınız formülü veya konuyu bulma.

### 4. 💳 Not Üreticisi Teşvikleri ve Mikro Ödemeler (Monetization)
* Kapsamlı ve kaliteli not hazırlayan öğrencilere diğer kullanıcılar tarafından bahşiş (tipping) gönderilmesi.
* Üniversite çapında popüler notlar için opsiyonel premium üyelik ve bağış modelleri.

### 5. 📴 Tam Çevrimdışı Mod (Offline-First Sync)
* Kütüphane ve amfilerde internet kesildiğinde notların yerel veritabanında saklanması ve bağlantı geldiğinde otomatik eşitlenmesi.

### 6. 📊 Öğrenci Akademik Analitiği ve Gamification
* Günlük/haftalık çalışma serileri (streaks), rozetler ve topluluk katkı puanları.
* Sınav dönemlerinde çalışma süresi takibi ve kişiselleştirilmiş ders analitiği.

---

## 💻 Hızlı Başlangıç

* **Backend Dokümantasyonu ve Kurulum:** Detaylı mimari, Supabase migration adımları ve testler için [`backend/README.md`](backend/README.md) dosyasını inceleyin.
* **Mobil Uygulama:** Detaylar için [`mobile/README.md`](mobile/README.md) dosyasını inceleyin.
* **Web Uygulaması:** Detaylar için [`web/README.md`](web/README.md) dosyasını inceleyin.
