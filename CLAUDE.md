# Hayvan Sahiplendirme ve Barınak Yönetim Sistemi

Veritabanı dersi projesi. Ekip: Sefa Kahraman, Abdulsamet Pamuk (2 kişi).

## Projenin amacı

Barınaklar ile hayvan sahiplenmek isteyenleri buluşturan web tabanlı sistem.
- Kullanıcılar barınaklardaki hayvanları görür ve sahiplenme başvurusu yapar.
- Barınak personeli hayvan bilgilerini, sağlık durumlarını ve başvuruları yönetir.
- Sahiplendirme süreci ve hayvanların güncel durumu takip edilir.

## Hocanın zorunlu istekleri (her değişiklikte kontrol et)

1. Veritabanı **PostgreSQL**.
2. Dil **yalnızca C#** (Java dışında başka dil kabul edilmiyor → ayrı bir JS/React frontend YOK).
3. **En az 3 nesne için tam CRUD** (Ekle, Listele, Güncelle, Sil) arayüzden yapılabilmeli.
4. Web veya masaüstü uygulaması olabilir → **web** seçildi.
5. Stored Procedure, Trigger, Normalizasyon → **ekip yapar** (Claude yazmaz, sadece kodda kullanır).
6. **Kullanıcı giriş paneli** (login) olmalı.
7. **En az 2 kullanıcı tipi** olmalı.
8. Sorgulara **arayüz sayfaları üzerinden** erişilebilmeli.

## Teknoloji kararları

| Katman | Seçim | Neden |
|---|---|---|
| Framework | **ASP.NET Core MVC (.NET 9)** (makinede .NET SDK 9.0.200 kurulu) | Backend + arayüz tek C# projesinde; "sadece C#" şartına tam uyar |
| Arayüz | **Razor Views (.cshtml) + Bootstrap 5** | HTML/CSS yardımcı; mantık C#'ta kalır |
| Veri erişimi | **Entity Framework Core + Npgsql.EntityFrameworkCore.PostgreSQL** (Database-First) | CRUD için elle SQL gerekmez; SP'ler de EF Core üzerinden çağrılır. Dapper/ADO.NET **kullanılmaz** |
| Kimlik doğrulama | **Cookie Authentication + rol tabanlı yetki** | Basit, ek kütüphane gerektirmez |
| Şifre | **BCrypt.Net-Next** ile hash | DB'deki mevcut hash'ler `$2a$10$` (BCrypt) → `BCrypt.Verify` ile birebir uyumlu |

> Not: Ayrı bir Web API + JS frontend tercih edilmedi; çünkü frontend C# dışı bir dil olur ve hoca reddedebilir.
> Gerekirse ileride aynı projeye `[ApiController]` eklenebilir.

## Kullanıcı tipleri (roller) — `rol` tablosu

| rol_id | ad | Yetki |
|---|---|---|
| 1 | `admin` | Her şey: barınak, tür/cins, kullanıcı/personel yönetimi + personelin tüm yetkileri |
| 2 | `personel` | Hayvan, sağlık kaydı, fotoğraf CRUD; başvuruları onayla/reddet (`basvuru.degerlendiren_id` = personelin `kullanici_id`) |
| 3 | `sahiplenici` | Hayvanları listeler/filtreler, başvuru yapar, kendi başvurularını izler/iptal eder |

- Cookie'deki rol claim'i = `rol.ad` değeri (`[Authorize(Roles = "admin,personel")]`).
- Personel olan kullanıcının ayrıca `personel` tablosunda satırı vardır (barınak + görev).
- Kayıt ol (register) ekranından gelen kullanıcı her zaman `sahiplenici` (rol_id 3) olur.

## CRUD yapılacak nesneler

Asıl 3+ CRUD (hocaya gösterilecek):
1. **Hayvan** (`hayvan`) — barınak + cins seçimli, fotoğraflar (`hayvan_foto`)
2. **Barınak** (`barinak`)
3. **Sağlık Kaydı** (`saglik_kaydi`)
4. **Başvuru** (`basvuru`) — oluştur/listele/durum güncelle/iptal
5. **Kullanıcı / Personel** (`kullanici` + `personel`) — admin yönetir

Yardımcı (basit CRUD veya sadece dropdown): `tur`, `cins`, `rol`. `hayvan_durum_log` sadece okunur (geçmiş ekranı).

## Veritabanı

- Tablolar, trigger'lar, SP'ler ve normalizasyon **ekip tarafından** hazırlanır.
- Veritabanı: yerel PostgreSQL 18, `localhost:5432`, DB adı **`BarinakDB`**, kullanıcı `postgres`.
  Şifre bu dosyaya ve repoya yazılmaz; sadece `appsettings.Development.json` içinde tutulur.
- Şema dosyası: `database/schema.sql` (`pg_dump --schema-only` çıktısı). Kod yazmadan önce okunur; DB değişince yeniden alınır.
- Claude DB'ye **sadece okuma** amaçlı bağlanır (şema/veri inceleme).

### Tablolar (özet)

| Tablo | PK | Önemli kolonlar / kısıtlar |
|---|---|---|
| `rol` | rol_id | ad (unique) |
| `kullanici` | kullanici_id | rol_id→rol, email (unique, **küçük harf zorunlu**), sifre_hash (BCrypt), ad, soyad, telefon |
| `personel` | kullanici_id (→kullanici, CASCADE) | barinak_id→barinak, gorev |
| `barinak` | barinak_id | ad (unique), adres, kapasite (>0) |
| `tur` | tur_id | ad (unique) — örn. Kedi, Köpek |
| `cins` | cins_id | tur_id→tur, ad; (tur_id, ad) unique |
| `hayvan` | hayvan_id | barinak_id, cins_id, ad, cinsiyet (`E`/`D`), dogum_tarihi, durum |
| `hayvan_foto` | foto_id | hayvan_id (CASCADE), url; (hayvan_id, url) unique |
| `saglik_kaydi` | kayit_id | hayvan_id (CASCADE), tarih, tip, aciklama |
| `basvuru` | basvuru_id | hayvan_id, kullanici_id, degerlendiren_id→personel, tarih, durum |
| `hayvan_durum_log` | log_id | hayvan_id, eski_durum, yeni_durum, degisim_zamani (trigger ile dolacak) |

- Tüm PK'lar `GENERATED ALWAYS AS IDENTITY` → EF'de ID **asla elle verilmez**.
- Sabit değer listeleri (CHECK kısıtı; arayüzde dropdown olarak birebir aynı yazılmalı):
  - `hayvan.durum`: `Sahiplendirilebilir`, `Tedavide`, `Başvuruda`, `Sahiplendirildi`
  - `basvuru.durum`: `Beklemede`, `Onaylandı`, `Reddedildi` (Beklemede değilse `degerlendiren_id` zorunlu)
  - `saglik_kaydi.tip`: `Aşı`, `Muayene`, `Tedavi`, `Ameliyat`
- Benzersizlik kuralları: bir kullanıcı aynı hayvana aynı anda tek **Beklemede** başvuru; bir hayvanın tek **Onaylandı** başvurusu.
- Silme: `hayvan`, `barinak`, `kullanici`, `cins`, `tur` çoğu FK'de `ON DELETE RESTRICT` → ilişkili kayıt varsa silme hata verir; arayüz bu hatayı yakalayıp anlaşılır mesaj göstermeli.
- Durum (şema alındığında): **henüz trigger/function/procedure yok** — ekip ekleyecek. Eklendikçe aşağıdaki listeye yazılır.

### Ekibin trigger / SP listesi

(henüz yok)

- Claude **tablo/trigger/SP oluşturmaz veya değiştirmez**; şemaya uymayan bir ihtiyaç olursa ekibe sorar.
- **Veri erişimi yalnızca EF Core ile yapılır** (Dapper, ADO.NET komutları yok).
- **Database-First**: model sınıfları ve `AppDbContext` mevcut veritabanından scaffold ile üretilir:
  `dotnet ef dbcontext scaffold "Name=ConnectionStrings:DefaultConnection" Npgsql.EntityFrameworkCore.PostgreSQL -o Models -c AppDbContext --context-dir Data --no-onconfiguring`
  Şema değişince scaffold `--force` ile tekrar çalıştırılır; scaffold edilen dosyalara elle kalıcı değişiklik yapılmaz (gerekirse `partial` sınıf kullanılır).
- **Migration KULLANILMAZ** (`Add-Migration` / `dotnet ef database update` yok). Şema ekipte.
- Normal CRUD → EF Core (`Add`, `Update`, `Remove`, LINQ sorguları).
- Ekibin SP/function'ları da EF Core ile çağrılır (hocaya SP kullanımını göstermek için):
  - Procedure: `await db.Database.ExecuteSqlInterpolatedAsync($"CALL sp_adi({x})");`
  - Sonuç döndüren function: `db.Set<T>().FromSqlInterpolated($"SELECT * FROM fn_adi({x})")` veya keyless entity / `SqlQuery<T>`.
- Trigger'ın değiştirdiği bir alan aynı ekranda gösterilecekse kayıt `SaveChanges` sonrası tekrar okunur (`Reload` veya yeni sorgu).
- Bağlantı cümlesi `appsettings.json` → `ConnectionStrings:DefaultConnection`. Gerçek şifre repoya konmaz (`appsettings.Development.json` veya user-secrets).

## Klasör yapısı (planlanan)

```
Hayvan Barınak Sistemi/
├─ CLAUDE.md
├─ database/                 # ekibin SQL dosyaları (schema, trigger, SP)
└─ src/BarinakApp/           # ASP.NET Core MVC projesi
   ├─ Controllers/           # AccountController, HayvanController, BarinakController, BasvuruController ...
   ├─ Models/                # Scaffold edilen entity sınıfları
   ├─ ViewModels/            # Form ve liste ekranlarına özel modeller
   ├─ Data/                  # AppDbContext (scaffold)
   ├─ Views/                 # Razor sayfaları (her controller için klasör)
   ├─ wwwroot/               # css, js, resimler
   ├─ Program.cs
   └─ appsettings.json
```

## Kodlama kuralları

- Katmanlar: **Controller → AppDbContext (EF Core) → PostgreSQL**. `AppDbContext` DI ile controller'a enjekte edilir. Ek repository katmanı yok.
- Ham SQL yalnızca SP/function çağırmak için, `...Interpolated` metodlarıyla (parametreli) yazılır.
- SQL'de her zaman **parametre** kullanılır (string birleştirme yok → SQL injection önlenir).
- Yetki: personel sayfaları `[Authorize(Roles = "...")]` ile korunur.
- Sınıf/değişken adları Türkçe tablo adlarıyla uyumlu olabilir (örn. `Hayvan`, `Basvuru`); C# isimlendirme kuralı (PascalCase) korunur.
- Arayüz metinleri Türkçe.
- Basit tutulur: ders projesi, gereksiz katman/desen eklenmez.

## Geliştirme sırası (plan)

**Asıl plan: [PLAN.md](PLAN.md).** Çalışma şekli:
- Kullanıcı "N. adımı yap" der → Claude **yalnızca o adımı** yapar, sonraki adıma kendiliğinden geçmez.
- Adım bitince: `dotnet build` hatasız, kısa rapor + kontrol listesi, PLAN.md'de durum `✅`, gerekiyorsa CLAUDE.md güncellenir.
- Adımın kapsamı dışında bir değişiklik gerekiyorsa önce sorulur.

Özet sıra (eski liste, detay PLAN.md'de):

1. ~~Şema `database/schema.sql`'e alındı.~~ ✔
2. MVC projesi oluşturulur, EF Core paketleri (`Npgsql.EntityFrameworkCore.PostgreSQL`, `Microsoft.EntityFrameworkCore.Design`) + BCrypt eklenir, `dotnet ef dbcontext scaffold` çalıştırılır, bağlantı test edilir.
3. Login / Logout / Kayıt ol + rol bazlı yetki.
4. Hayvan CRUD (listeleme + filtre, detay, ekle, düzenle, sil).
5. Barınak CRUD.
6. Başvuru: kullanıcı başvuru yapar, personel onaylar/reddeder (trigger'ın etkisi arayüzde görünür, örn. hayvan durumu "Sahiplendirildi").
7. Sağlık kaydı / Kullanıcı CRUD.
8. Rapor/sorgu sayfaları (SP veya view sonuçları arayüzde).
9. Görsel düzen, son kontrol (yukarıdaki zorunlu istekler listesi).

## Çalıştırma

İlk kurulum (yeni makine):
1. `src/BarinakApp/appsettings.Development.example.json` → `appsettings.Development.json` olarak kopyala, DB şifresini yaz (bu dosya git'e girmez).
2. Kök klasörde `dotnet tool restore` (dotnet-ef 9.0.4 yerel aracı, `.config/dotnet-tools.json`).

Çalıştırma:
```
cd src/BarinakApp
dotnet run --launch-profile http     # http://localhost:5130
```

Paket sürümleri sabit: Npgsql.EntityFrameworkCore.PostgreSQL 9.0.4, Microsoft.EntityFrameworkCore.Design 9.0.4, BCrypt.Net-Next 4.2.0.
