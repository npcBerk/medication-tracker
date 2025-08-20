## Flutter Migration Plan — Medication Tracker (stocks → Flutter)

### Amaçlar
- React (stocks) uygulamasındaki tüm işlevleri Flutter’da birebir karşılamak.
- Kolay okunur mimari, sürdürülebilir durum yönetimi, yerel depolama ve bildirimler.
- i18n (EN/TR), karanlık mod, veri kalıcılığı, validasyon ve performans.

### Kapsam (Özellik Eşlemesi)
- Ürün yönetimi: ekle/sil/düzenle (limit 20), ad/quantity/dailyDecrease/stockControlTimes(≤4), initialQuantity.
- Günlük azalma: tarih değiştiğinde quantity = max(0, quantity - dailyDecrease).
- Hatırlatmalar: düşük stok uyarısı (kalan gün ≤ reminderDays), zaman yaklaşımı uyarısı (kontrol saatinden 10 dk önce).
- Notlar: 1000 karakter sınırı.
- Ayarlar: reminderDays, tema, dil (en/tr), bildirim izin/mode (sound/silent/off), toggles (lowStock, stockControlTime).
- Yerel kalıcılık: tüm app state tek JSON olarak saklanır, migration: `stockControlTime` → `stockControlTimes: string[]`.

---

### Hedef Platformlar
- Android, iOS (istenirse Web desteği eklenebilir; öncelik mobil).

### Mimari
- Katmanlı yapı + Riverpod durum yönetimi
  - presentation: ekranlar, widget’lar (Home, Profile, ortak UI)
  - application: usecase/servis akışları (planlayıcılar, dönüştürücüler)
  - domain: modeller, tipler, iş kuralları
  - data: depolama (SharedPreferences) ve bildirim (flutter_local_notifications)

Önerilen klasör yapısı:
```
lib/
  core/
    utils/
    theme/
    localization/
    notifications/
    storage/
  features/
    inventory/
      domain/
        models/ (Product, NotificationSettings, AppState)
        validators/
      data/
        repositories/
      application/
        controllers/ (riverpod providers)
      presentation/
        pages/
          home_page.dart
          profile_page.dart
        widgets/
  app/
    app.dart (MaterialApp, theme, locale)
    router.dart (gerekirse)
main.dart
```

### Paketler
- Durum yönetimi: `flutter_riverpod`
- Yerel depolama: `shared_preferences` (React’teki tek JSON kalıbıyla birebir eşleşir)
- Bildirim: `flutter_local_notifications`, `timezone` (scheduled local notifications)
- i18n: `flutter_localizations` + basit JSON tabanlı loader veya `easy_localization`
- Tema: standart Flutter ThemeData (light/dark), kullanıcı tercihini kaydetme

Not: Gelişmiş kalıcılık gerekirse Hive’a geçiş opsiyonel; ilk aşamada SharedPreferences yeterli.

### Domain Modelleri (Dart)
```dart
class Product {
  final String id;
  final String name;
  final int quantity;
  final int initialQuantity;
  final int dailyDecrease;
  final List<String> stockControlTimes; // "HH:mm"
  final DateTime dateAdded;
}

class NotificationSettings {
  final bool permissionGranted;
  final String mode; // 'sound' | 'silent' | 'off'
  final bool lowStockEnabled;
  final bool stockControlTimeEnabled;
}

class AppState {
  final List<Product> products;
  final String notes;
  final int reminderDays; // 3|5|7
  final bool isDarkMode;
  final String language; // 'en'|'tr'
  final NotificationSettings notifications;
}
```

JSON anahtarları React ile birebir aynı tutulacak: `stockCounterApp`, `lastStockUpdate`.

Örnek JSON (SharedPreferences → `stockCounterApp`):
```json
{
  "products": [
    {
      "id": "1713792000000",
      "name": "Parol",
      "quantity": 24,
      "initialQuantity": 30,
      "dailyDecrease": 1,
      "stockControlTimes": ["09:00", "21:00"],
      "dateAdded": "2025-04-22T10:00:00.000Z"
    }
  ],
  "notes": "...",
  "reminderDays": 3,
  "isDarkMode": false,
  "language": "en",
  "notifications": {
    "permissionGranted": false,
    "mode": "sound",
    "lowStockEnabled": true,
    "stockControlTimeEnabled": true
  }
}
```

#### Migration
- Eğer ürünlerde `stockControlTime: string` varsa → `stockControlTimes: [string]` olarak dönüştür.

### İş Kuralları ve Akışlar
- Yükleme (app start):
  1) `stockCounterApp` yükle, yoksa boş state oluştur.
  2) Migration uygula (tek saat → liste).
  3) Tema ve dil uygula.
  4) Bildirim izin durumu oku, state ile eşitle.

- Kaydetme: AppState değiştikçe JSON’a serialize edip `stockCounterApp` anahtarına yaz.

- Günlük azalma:
  - Uygulama açılışında `lastStockUpdate` ile bugünün `toDateString()` karşılaştır.
  - Farklıysa tüm ürünlerde `quantity = max(0, quantity - dailyDecrease)` uygula ve `lastStockUpdate` = bugün.
  - Ayrıca uygulama açıkken bir sonraki gece yarısına `Timer` kur veya saatlik kontrol (React’teki gibi) ile tarih değişimini yakala.

- Düşük stok durumu:
  - `daysUntilDepletion = floor(quantity / dailyDecrease)`; `daysUntilDepletion <= reminderDays` ise düşük stok uyarısı.

- Kontrol zamanı yaklaşımı (banner ve/veya bildirim):
  - Her dakika `DateTime.now()` ile timeslot’ları karşılaştır, herhangi bir stok kontrol zamanı için T-10dk penceresindeyse uyarı göster.
  - Dismiss edilen banner’ları oturum süresince `Set<String>` ile (productId) tut.
  - Bildirimler aktifse local notification planla (bkz. Bildirim tasarımı).

- Ürün düzenleme:
  - Miktar değişiminde `newInitial = old.initialQuantity + (newQuantity - old.quantity)` kuralı korunur.
  - Saatler en fazla 4 giriş; saat formatı `HH:mm` regex ile doğrulanır.

- Notlar: 1000 karakter sınırı; anlık kaydet.

### Bildirim Tasarımı
- İzin: platform izni istendiğinde `permissionGranted` güncellenir.
- Modlar:
  - sound: ses + bildirim
  - silent: sessiz bildirim
  - off: tüm toggles otomatik pasif
- Tipler:
  - lowStock: uygulama içi banner + opsiyonel planlı bildirim (günlük bir kez, tetikleyici saat belirlenebilir — ilk sürümde sadece banner)
  - stockControlTime: her tanımlı saat için T-10dk’da planlı local notification
- Planlama:
  - `flutter_local_notifications` + `timezone` ile günün kalan zamanları için alarm kur.
  - Dil/tema/mode değişince ve ürün saatleri güncellenince yeniden planla.

### i18n
- EN/TR sözlükleri React’teki `TranslationContext.tsx` içeriğinden taşınacak.
- `lib/core/localization/` altında JSON dosyaları: `en.json`, `tr.json`.
- `MaterialApp` → `supportedLocales`, `localizationsDelegates` ve basit `t(key)` yardımcıları.

### Tema
- Light/Dark `ThemeData` setleri; kullanıcı tercihini `AppState.isDarkMode` ile sakla.
- Uygulama açılışında uygula, toggle ile değiştir.

### Doğrulamalar
- name: boş olamaz
- quantity: 1–500
- dailyDecrease: 1–500
- time: `^([0-1]?\d|2[0-3]):[0-5]\d$`

### UI Haritası
- BottomNavigation: `Home`, `Profile` 
- Home:
  - Ürün kartları (quantity, adet, durum rozetleri, progress bar: quantity/initialQuantity)
  - Zaman yaklaşımı banner listesi (dismiss edilebilir)
- Profile:
  - Ürün listesi (düzenle/sil)
  - Ürün ekle/düzenle dialog (4 time alanı, placeholder HH:MM, validasyon)
  - Notlar alanı + sayaç
  - Ayarlar: bildirim izin ve modlar, toggles; reminderDays (7/5/3); dil; dark mode

### Uygulama Akış Diyagramı (özet)
1) App start → state yükle → migration → tema/dil uygula → günlük azalma → bildirim planla
2) Kullanıcı etkileşimleri → providers güncellenir → JSON’a yazılır → gerekirse bildirimler yeniden planlanır

### Adım Adım Uygulama Planı
1. Altyapı
   - Paketleri ekle: riverpod, shared_preferences, flutter_local_notifications, timezone, flutter_localizations (gerekirse easy_localization)
   - `core/storage/shared_prefs_storage.dart`, `core/notifications/notification_service.dart`
2. Modeller ve Serileştirme
   - `Product`, `NotificationSettings`, `AppState` + `fromJson/toJson`
   - Migration helper (`migrateV1ToV2` → tek saatten listeye)
3. State Yönetimi
   - Riverpod providers: `appStateProvider`, `productsProvider`, `notificationSettingsProvider`, türetilmiş seçiciler (low stock list, upcoming control times, vb.)
4. Günlük Azalma ve Zamanlayıcılar
   - Açılışta kontrol + gece yarısına `Timer` (veya saatlik kontrol)
5. Bildirim Entegrasyonu
   - İzin akışı, mode/toggle’lara göre planlama; kontrol saatleri için T-10dk local notification
6. i18n & Tema
   - Strings’i taşı, `t(key)` yardımcıları; tema switch
7. UI
   - BottomNav & sayfalar (Home, Profile) + formlar, validasyonlar
8. Testler
   - JSON serileştirme, low-stock hesap, next-control-time hesap, migration

### Riskler & Notlar
- iOS arka plan görev kısıtları: gerçek arka plan decrement/bildirim için ek paket/ayar gerekir. İlk sürümde uygulama açıkken ve planlı local notifications ile ilerleyelim.
- Zaman dilimi: `timezone` paketi ile yerel TZ yüklenmeli, aksi halde planlı bildirim saat kayabilir.
- Banner dismiss durumu kalıcı değil (React ile aynı davranış). İleride kalıcılaştırılabilir.

### Geliştirme Checklist
- [ ] Paketler eklendi
- [ ] Modeller & JSON & migration
- [ ] Storage servis
- [ ] Notification servis
- [ ] Providers
- [ ] Home UI
- [ ] Profile UI (ekle/düzenle/sil)
- [ ] i18n
- [ ] Tema toggle
- [ ] Günlük azalma
- [ ] Bildirim planlama
- [ ] Testler

---

Bu plan React uygulamasındaki davranışları birebir taşımayı hedefler. İlk sürüm SharedPreferences + local notifications ile yayınlanabilir; ihtiyaç halinde Hive ve daha gelişmiş arka plan görevleri eklenebilir.

