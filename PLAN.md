# Geliştirme Planı — Adım Adım

Kural: "**N. adımı yap**" denince Claude **yalnızca o adımı** yapar, bitirince durur ve rapor verir.
Her adım [CLAUDE.md](CLAUDE.md)'deki kurallara uyar. Her adım sonunda:
1. `dotnet build` hatasız olmalı.
2. Ekip "Kontrol" maddelerini tarayıcıda dener.
3. Claude bu dosyada adımın durumunu `✅` yapar; CLAUDE.md'yi gerekiyorsa günceller.
4. (Git varsa) adım tek commit olarak kaydedilir → sorun olursa geri dönülebilir.

> **Veritabanı kuralı:** Claude veritabanına **hiçbir şey yazmaz**: tablo, trigger, procedure, function, view, index oluşturmaz/değiştirmez (DB'ye sadece okuma amaçlı bakar).
> 1–13. adımlar yalnızca **backend + frontend**'dir ve trigger/SP olmadan çalışır.
> Trigger/SP'leri ekip sonradan ekler; kod **14. adımda** onlara göre güncellenir.

Durum işaretleri: ⬜ yapılmadı · 🔄 devam ediyor · ✅ bitti

---

## Faz A — Altyapı

### ✅ 1. Proje iskeleti
- `git init`, `.gitignore` (bin/obj, `appsettings.Development.json`).
- `src/BarinakApp` ASP.NET Core MVC (.NET 9) projesi + solution dosyası.
- NuGet: `Npgsql.EntityFrameworkCore.PostgreSQL`, `Microsoft.EntityFrameworkCore.Design`, `BCrypt.Net-Next`; `dotnet-ef` aracı.
- `appsettings.Development.json` içine BarinakDB bağlantı cümlesi.
- **Kontrol:** `dotnet run` → varsayılan sayfa açılıyor.

### ⬜ 2. EF Core scaffold + bağlantı testi
- `dotnet ef dbcontext scaffold` → `Models/` entity'ler, `Data/AppDbContext.cs`.
- `Program.cs`'e DbContext kaydı.
- Ana sayfada geçici özet: barınak / hayvan / başvuru sayıları (DB'den).
- **Kontrol:** Ana sayfada gerçek sayılar görünüyor (3 barınak, 15 hayvan...).

### ⬜ 3. Ortak arayüz (layout)
- Bootstrap 5 ile `_Layout`: üst menü, rol'e göre değişen linkler (şimdilik hepsi görünür), alt bilgi.
- Türkçe metinler, ortak hata/başarı mesajı alanı (TempData), hata sayfası.
- **Kontrol:** Tüm sayfalar aynı menü/tasarımla açılıyor.

## Faz B — Giriş ve yetki

### ⬜ 4. Giriş / Çıkış (login paneli)
- `AccountController`: Login, Logout, AccessDenied.
- Email (küçük harfe çevrilir) + `BCrypt.Verify` ile `sifre_hash` kontrolü.
- Cookie authentication; claim'ler: kullanici_id, ad soyad, rol (`admin`/`personel`/`sahiplenici`).
- Menü rol'e göre şekillenir.
- **Kontrol:** DB'deki admin, personel ve sahiplenici kullanıcılarıyla giriş yapılabiliyor; yanlış şifre hata veriyor.

### ⬜ 5. Kayıt ol (sahiplenici)
- Register formu → yeni `kullanici` (rol_id = sahiplenici), şifre BCrypt ile hash.
- Email benzersizlik / format hatası anlaşılır mesajla gösterilir.
- **Kontrol:** Yeni kullanıcı kayıt olup giriş yapabiliyor.

## Faz C — CRUD ekranları

### ⬜ 6. Barınak CRUD (admin)
- Listele, ekle, düzenle, sil, detay (barınaktaki hayvan sayısı / kapasite).
- Silmede RESTRICT hatası → "Bu barınakta hayvan/personel var" mesajı.
- **Kontrol:** 4 işlem de çalışıyor; personel/sahiplenici bu sayfaya giremiyor.

### ⬜ 7. Tür ve Cins CRUD (admin)
- Tür listele/ekle/düzenle/sil; Cins (tür seçimli) listele/ekle/düzenle/sil.
- **Kontrol:** Yeni tür/cins eklenip hayvan formundaki listelerde kullanılabiliyor (8. adımda).

### ⬜ 8. Hayvan CRUD (personel + admin)
- Listele (barınak/tür/durum filtresi), ekle, düzenle, sil, detay.
- Barınak, tür → cins dropdown'ları; cinsiyet `E`/`D`; durum CHECK değerleri.
- Fotoğraf URL'leri ekle/sil (`hayvan_foto`).
- **Kontrol:** Hayvan eklenip düzenlenip silinebiliyor; fotoğraf görünüyor.

### ⬜ 9. Sağlık kaydı CRUD (personel + admin)
- Hayvan detay sayfasından sağlık kayıtları: listele, ekle, düzenle, sil (tip: Aşı/Muayene/Tedavi/Ameliyat).
- **Kontrol:** Kayıtlar hayvan detayında tarih sırasıyla görünüyor.

### ⬜ 10. Hayvan vitrini (herkes / sahiplenici)
- Kart görünümlü sahiplendirilebilir hayvan listesi, filtre (tür, cins, barınak, cinsiyet), detay sayfası (foto, yaş, sağlık özeti).
- **Kontrol:** Giriş yapmadan da hayvanlar görülebiliyor; "Başvur" butonu girişe yönlendiriyor.

## Faz D — Sahiplendirme süreci

### ⬜ 11. Başvuru (sahiplenici tarafı)
- Hayvan detayından başvuru oluştur; "Başvurularım" sayfası (durum takibi), beklemedeki başvuruyu iptal/sil.
- Aynı hayvana ikinci bekleyen başvuru engellenir (unique index hatası → mesaj).
- **Kontrol:** Başvuru oluşuyor, listede "Beklemede" görünüyor.

### ⬜ 12. Başvuru değerlendirme (personel + admin)
- Bekleyen başvurular listesi; Onayla / Reddet (`degerlendiren_id` = giriş yapan personel).
- İşlemden sonra hayvan durumu yeniden okunur (trigger eklenince etkisi ekranda görünsün diye).
- Hayvan durumunu (örn. "Sahiplendirildi") otomatik değiştirme mantığı **C# koduna yazılmaz**; bu iş ekibin trigger/SP'sine bırakılır (14. adım).
- **Kontrol:** Başvuru onaylanıp reddedilebiliyor; durum ve değerlendiren personel doğru kaydediliyor.

### ⬜ 13. Kullanıcı / Personel yönetimi (admin)
- Kullanıcı listele, ekle (rol seçimli), düzenle, sil; rol personel ise barınak + görev (`personel` tablosu).
- Şifre sıfırlama (yeni hash).
- **Kontrol:** Admin yeni personel ekleyebiliyor, o personel giriş yapıp başvuru değerlendirebiliyor.

## Faz E — Veritabanı entegrasyonu ve bitiş

### ⬜ 14. Trigger / SP entegrasyonu
- **Ön koşul:** Ekip trigger, procedure ve function'ları BarinakDB'ye eklemiş olmalı.
- Claude şemayı yeniden okur → `database/schema.sql` ve CLAUDE.md "Ekibin trigger/SP listesi" güncellenir.
- İlgili ekranlar SP çağıracak şekilde bağlanır (örn. başvuru onayı SP ile), scaffold gerekirse yenilenir.
- **Kontrol:** Her SP/trigger'ın etkisi en az bir ekranda görülebiliyor.

### ⬜ 15. Raporlar / sorgular sayfası
- Hayvan durum geçmişi (`hayvan_durum_log`), barınak doluluk oranları, başvuru istatistikleri, ekibin rapor function'ları.
- **Kontrol:** Tüm rapor sorgularına menüden ulaşılabiliyor (hocanın 8. şartı).

### ⬜ 16. Son kontrol ve teslim hazırlığı
- Tüm sayfalarda validasyon ve hata mesajları; yetkisiz erişim testi.
- CLAUDE.md "zorunlu istekler" listesi madde madde doğrulanır.
- `README.md`: kurulum, çalıştırma, test kullanıcıları; sunum için demo senaryosu.
- **Kontrol:** Temiz bir makinede README adımlarıyla proje çalışıyor.

---

## Tahmini süre (Opus 5.5, medium effort)

| Faz | Adımlar | Claude çalışma süresi | Sizin test/kontrol süreniz |
|---|---|---|---|
| A — Altyapı | 1–3 | ~20–30 dk | ~15 dk |
| B — Giriş/yetki | 4–5 | ~20–30 dk | ~15 dk |
| C — CRUD | 6–10 | ~60–90 dk | ~45 dk |
| D — Süreç | 11–13 | ~45–60 dk | ~30 dk |
| E — Entegrasyon/bitiş | 14–16 | ~40–60 dk | ~30 dk |
| **Toplam** | 16 adım | **~3–4,5 saat** | **~2–2,5 saat** |

- Gerçekçi toplam: **~5–7 saat**, rahat tempoda **2–3 oturuma** bölünebilir (örn. A+B, C, D+E).
- Süreyi en çok uzatan şeyler: hata düzeltme turları, tasarım istekleri, şema değişikliği (scaffold yenileme) ve 14. adımın trigger/SP'lerin hazır olmasını beklemesi.
- Bu bir tahmindir; her adımın gerçek süresi bu tabloya not edilirse sonraki tahminler iyileşir.
