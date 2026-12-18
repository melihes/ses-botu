# Reyting: Kişisel Rehberim

Bu dosya oyunla ilgili her şeyin **nerede durduğunu** ve **ne işe yaradığını** anlatır.
Şifre, anahtar gibi gizli bilgiler burada **yazmaz**: sadece nerede saklandıkları yazar.

Son güncelleme: sürüm **1.3.0 (kod 40)**, İngilizce dil desteği eklendi.

---

## 1. Kısa özet

| Ne | Değer |
|---|---|
| Oyun adı | Reyting |
| Paket adı (Play'deki kimlik) | `com.esmgames.reyting` |
| Firebase projesi | `reyting-e7d32` |
| Herkese açık iletişim e-postası | esmgames59@gmail.com |
| Kod deposu (GitHub) | `github.com/melihes/ses-botu` |
| Çalışma dalı (branch) | `claude/reyting-mobile-game-6ffpgn` |
| Oyunun klasörü | depodaki `reyting/` klasörü |
| Son sürüm | 1.3.0+40 (`pubspec.yaml` dosyasında yazar) |

---

## 2. İnternet adresleri (linkler)

| Ne | Adres |
|---|---|
| Ana sayfa | https://reyting-e7d32.web.app |
| **Yönetici paneli (admin)** | https://reyting-e7d32.web.app/admin |
| Gizlilik politikası | https://reyting-e7d32.web.app/gizlilik |
| Hesap silme sayfası | https://reyting-e7d32.web.app/hesap-silme |
| Firebase konsolu | https://console.firebase.google.com/project/reyting-e7d32 |
| Google Play Console | https://play.google.com/console |
| AdMob (reklamlar) | https://admob.google.com |
| GitHub otomatik yüklemeler | https://github.com/melihes/ses-botu/actions |

**Admin paneline kimler girebilir?** Firebase'de Firestore → `config` → `admins` belgesindeki
`emails` listesinde e-postası olanlar. Yeni yönetici eklemek için oraya e-posta eklenir.

---

## 3. Gizli dosyalar ve anahtarlar (ÇOK ÖNEMLİ)

Bunlar **asla** GitHub'a yüklenmez, kimseyle paylaşılmaz.

| Dosya / anahtar | Nerede | Ne işe yarar |
|---|---|---|
| `reyting-upload.jks` | Sende olan **ZIP dosyasında** | Play'e yüklenen dosyaları imzalayan anahtar. **Kaybolursa güncelleme yüklenemez!** |
| `key.properties` | Aynı ZIP'te | Yukarıdaki anahtarın şifrelerini tutar |
| Firebase servis anahtarı (JSON) | GitHub → Settings → Secrets → `FIREBASE_SERVICE_ACCOUNT` | Sunucu kodunu otomatik yüklemek için |

➡️ ZIP dosyasını **en az 2 yerde** sakla (ör. Google Drive + bilgisayar/USB).

---

## 4. Play Store'a yüklenecek dosyalar

| Dosya | Yeri (depoda) |
|---|---|
| Son sürüm (1.3.0) | `reyting/store/reyting-1.3.0.aab` |
| Önceki sürüm (1.2.0) | `reyting/store/reyting-1.2.0.aab` |
| Mağaza metinleri (açıklama vb.) | `reyting/store/MAGAZA_METINLERI.md` |
| Uygulama simgesi 512×512 | `reyting/store/ikon_512.png` |
| Öne çıkan görsel 1024×500 | `reyting/store/one_cikan_gorsel_1024x500.png` |
| Ekran görüntüleri | `reyting/store/ekran_1_home.png` … `ekran_8_brands.png` |
| Ürün (satın alma) simgeleri | `reyting/store/urun_simgeleri/` |

> Not: `.aab` dosyaları büyük olduğu için GitHub'a **yüklenmez**. Sana sohbette gönderilir,
> kendi bilgisayarında/Drive'da sakla.

**Play'de satın alma ürünleri:** `reklamsiz` (reklamsız oyun), `vip_paket` (VIP paket).

---

## 5. Sunucu (Firebase)

Sunucu kodları: `reyting/server/`

| Parça | Dosya | Ne yapar |
|---|---|---|
| Sunucu ayarları | `server/firebase.json` | Neyin nereye yükleneceği |
| Güvenlik kuralları | `server/firestore.rules` | Kim hangi veriyi okuyup yazabilir |
| Sunucu fonksiyonları | `server/functions/src/` | Oyunun sunucuda çalışan kodları |
| Web sayfaları | `server/public/` | Admin paneli, gizlilik, hesap silme sayfaları |

### Sunucu fonksiyonları (Cloud Functions, bölge: europe-west1)

| Fonksiyon | Dosya | Görevi |
|---|---|---|
| `submitSave` | `index.ts` | Oyuncunun kaydını buluta yazar, hile kontrolü yapar |
| `verifyPurchase` | `index.ts` | Satın almaları Google ile doğrular |
| `deleteAccount` | `index.ts` | Oyuncu hesabını siler |
| `top100` | `index.ts` | Her 5 dakikada sıralamayı (leaderboard) günceller |
| `adminList` / `adminPlayer` | `admin.ts` | Panelde oyuncu listesi / oyuncu detayı |
| `adminAction` | `admin.ts` | Panelden para/elmas verme, sıfırlama vb. |
| `adminResetAll` | `admin.ts` | Herkesin ilerlemesini sıfırlar |
| `adminDeleteAll` | `admin.ts` | Herkesi TAMAMEN siler (telefon verisi dahil) |
| `createTransferCode` / `redeemTransferCode` | `admin.ts` | Hesap taşıma kodu |
| `ackGrants` | `admin.ts` | Hediyelerin oyuncuya ulaştığını işaretler |

### Veritabanı (Firestore) bölümleri

| Bölüm | İçinde ne var |
|---|---|
| `players` | Oyuncu kayıtları |
| `leaderboard` | Sıralama |
| `grants` | Panelden gönderilen hediyeler |
| `purchases` | Satın alma kayıtları |
| `transfers` | Hesap taşıma kodları |
| `config` | Ayarlar (`admins` = yönetici listesi) |
| `meta` | Sistem bilgileri |

### Sunucu nasıl güncellenir?
`reyting/server/` içinde bir şey değişip GitHub'a gönderildiğinde **otomatik** yüklenir.
Bunu yapan dosya: `.github/workflows/firebase-deploy.yml`.
Durumu görmek için: GitHub → **Actions** sekmesi (yeşil tik = başarılı).

---

## 6. Oyunun kendi kodu (`reyting/lib/`)

| Klasör | İçinde ne var |
|---|---|
| `lib/main.dart` | Oyunun başlangıç noktası |
| `lib/core/` | Genel araçlar: tema, sayı biçimi, reklam (`ads.dart`), mağaza (`shop.dart`), bulut (`cloud.dart`), bildirim (`notify.dart`), çökme raporu (`telemetry.dart`), **dil** (`lang.dart`, `translate.dart`) |
| `lib/core/monetization_config.dart` | **Reklam kimlikleri** ve satın alma ürün adları |
| `lib/engine/` | Oyunun beyni: para, reyting, takvim, kriz, sosyal medya, kulis dramaları |
| `lib/data/` | İçerikler: program türleri, isimler, şehirler, özel günler, kriz ve sosyal medya yazıları |
| `lib/models/` | Veri yapıları (kişi, program vb.) |
| `lib/ui/` | Bütün ekranlar ve pencereler |
| `lib/i18n/en_dict.dart` | **İngilizce çeviri sözlüğü** (otomatik üretilir) |

### Android ayarları
| Dosya | Ne |
|---|---|
| `android/app/build.gradle.kts` | Paket adı, imza ayarı |
| `android/app/src/main/AndroidManifest.xml` | İzinler (internet, bildirim vb.) |
| `android/app/google-services.json` | Firebase bağlantısı |

---

## 7. İngilizce çeviri sistemi

- Oyun **Türkçe** açılır. Ayarlar → **🌐 Dil / Language** → English.
- Çeviri dosyaları: `reyting/tool/i18n/`
  - `out_0.json` … `out_7.json`: ana çeviriler
  - `extra_0.json` … `extra_2.json`: sonradan eklenen düzeltmeler
- Yeni metin eklenince yapılacaklar (bunu ben yaparım):
  1. `python3 tool/i18n_extract.py`: yeni Türkçe metinleri bulur
  2. Çevirileri `extra_*.json` dosyasına ekle
  3. `python3 tool/i18n_build.py`: sözlüğü yeniden üretir

---

## 8. Testler ve yardımcı araçlar

| Yer | Ne |
|---|---|
| `reyting/test/` | Otomatik testler (oyunun bozulmadığını kontrol eder) |
| `test/ui_monkey_test.dart` | Bütün ekranlara rastgele dokunup çökme/taşma arar |
| `test/english_coverage_test.dart` | İngilizcede çevrilmemiş yazı kaldı mı bakar |
| `reyting/tool/` | Yardımcı programlar (çeviri, önizleme) |
| `reyting/docs/DERSLER.md` | Benzer oyunların hatalarından çıkarılan dersler |

---

## 9. Yeni sürüm çıkarma adımları (ben yaparım, bilgi için)

1. `pubspec.yaml` içinde sürüm artırılır (ör. `1.3.0+40` → `1.3.1+41`). **Sondaki sayı her seferinde büyümeli.**
2. Testler çalıştırılır.
3. `flutter build appbundle --release --dart-define=REAL_ADS=true`
4. Çıkan dosya `store/reyting-X.Y.Z.aab` olarak kopyalanıp sana gönderilir.
5. **Sen:** Play Console → Test ve yayınla → Kapalı test → Yeni sürüm oluştur → `.aab` dosyasını yükle.

---

## 10. Play Console'da yapılacaklar (senin tarafın)

- [ ] **Veri güvenliği** formu: Uygulama içeriği bölümünde
- [ ] **Reklam kimliği** beyanı: amaç olarak "Analiz" ve "Reklam" seçili olmalı
- [ ] `reyting-1.3.0.aab` dosyasını kapalı teste yükle
- [ ] Kapalı testte 12+ test kullanıcısı, 14 gün kuralı

---

## 11. Sonraya bıraktığımız fikirler

- Miras sistemi (uzun oynayıştan sonra açılır, 2 kat hızlı gelişme)
- Spor yayın hakları, son dakika haberleri, detaylı teknoloji ağacı
- Mini oyunlar (doğru yaparsan bonus)
- Stüdyo binası görselleri
- Mağaza sayfası için İngilizce açıklama ve ekran görüntüleri
