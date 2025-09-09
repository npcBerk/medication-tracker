## TODO — Eksikler ve Geliştirmeler

Bu dosya, uygulamadaki eksik/iyileştirme gerektiren noktaları ve uygulanacak adımları içerir. Her madde, kapsam, etkilenen dosyalar, kabul kriterleri ve önerilen adımlarla detaylandırılmıştır.

---

- [ ] Zaman dilimi (timezone) yerel konumunun doğru ayarlanması
  - Açıklama: Bildirimler `tz.local` ile planlanıyor ancak `tz.setLocalLocation(...)` hiç çağrılmıyor. Cihazın yerel saat dilimi ayarlanmadan planlanan bildirimler UTC’ye göre kayabilir.
  - Etkilenen dosyalar: `lib/core/notifications/notification_service.dart`, `lib/features/inventory/application/notification_planner.dart`
  - Kabul kriterleri:
    - Cihazın saat dilimi (örn. Europe/Istanbul) alınır ve `tz.setLocalLocation` ile kurulur.
    - Planlanan saatler cihazın yerel saatine birebir karşılık gelir.
  - Adımlar:
    1. `pubspec.yaml` içine `flutter_native_timezone` ekle.
    2. `NotificationService.init()` içinde: `tz.initializeTimeZones();` sonrası `final name = await FlutterNativeTimezone.getLocalTimezone(); tz.setLocalLocation(tz.getLocation(name));`
    3. Hata durumunda güvenli geri dönüş (örn. `tz.local`) uygula.

- [ ] iOS bildirim izni sonucunun doğru işlenmesi
  - Açıklama: `requestPermission()` iOS’ta dönen sonucu gerçek değeriyle yansıtmıyor (`granted ?? true`). Reddedilse bile izin verilmiş gibi kaydedilebilir.
  - Etkilenen dosyalar: `lib/core/notifications/notification_service.dart`
  - Kabul kriterleri:
    - iOS ve Android için ayrı ayrı sonuçlar alınır; nihai sonuç mantıksal OR değil, platformun gerçek dönüşü olmalıdır.
    - Uygulama durumuna kaydedilen `permissionGranted` gerçek kullanıcı kararını yansıtır.
  - Adımlar:
    1. iOS: `requestPermissions(...)` dönüşünü bekle ve bool olarak işle.
    2. Android: `requestNotificationsPermission()` dönüşünü doğrudan kullan.
    3. `AppStateController.requestNotificationPermission()` güncellemesi ile state doğru güncellenir.

- [ ] Günlük azalma tarih karşılaştırmasının yerel bağımsız hale getirilmesi
  - Açıklama: `lastStockUpdate` yerel formatlı metin (`EEE, dd MMM yyyy`) olarak saklanıyor. Dil/locale değişiminde aynı gün farklı formatta görülüp stok bir kez daha azaltılabilir.
  - Etkilenen dosyalar: `lib/core/storage/shared_prefs_storage.dart`, `lib/features/inventory/application/app_state_controller.dart`
  - Kabul kriterleri:
    - Tarih ISO-8601 kısa formatında (`yyyy-MM-dd`) saklanır ve karşılaştırılır.
    - Locale değişse bile bir gün içinde yalnızca bir kez azalma uygulanır.
    - Mevcut kullanıcı verisi için güvenli geçiş (migration) yapılır.
  - Adımlar:
    1. `SharedPrefsStorage` yazma/okuma metodlarını ISO gün formatına geçirecek şekilde uyarlayın.
    2. `AppStateController._applyDailyDecrementIfNeeded()` içinde eski format tespit edilirse tek seferlik dönüştürme yapın.

- [ ] Düşük stok bildirimlerinin planlanması (eksik işlev)
  - Açıklama: Ayarlarda `lowStockEnabled` ve `reminderDays` bulunmasına rağmen yalnızca kontrol saatleri için bildirim planlanıyor.
  - Etkilenen dosyalar: `lib/features/inventory/application/notification_planner.dart`
  - Kabul kriterleri:
    - `lowStockEnabled` açıkken ve `mode != 'off'` iken; bitmesine `<= reminderDays` kalan ürünler için günlük 1 kez (örn. 09:00) uyarı planlanır.
    - Mesajlar yerelleştirilmiş ve kalan gün sayısını içerir.
    - Sesli/sessiz davranışı `mode` ile uyumludur.
  - Adımlar:
    1. `daysUntilDepletion = quantity / dailyDecrease` (tam sayı tabanlı) hesapla.
    2. Eşik altına inenler için `tz.TZDateTime` ile bir sonraki gün 09:00’a (veya aynı gün uygun zaman) planla; günlük tekrar için `matchDateTimeComponents: DateTimeComponents.time` kullan.
    3. Bildirim ID aralığı belirle (örn. 2000+ ürün index) ve çakışmayı önle.

- [ ] Bildirim metinlerinin yerelleştirilmesi
  - Açıklama: `NotificationPlanner` sabit İngilizce metin kullanıyor (örn. "Control time approaching").
  - Etkilenen dosyalar: `lib/features/inventory/application/notification_planner.dart`, `assets/i18n/en.json`, `assets/i18n/tr.json`
  - Kabul kriterleri:
    - Bildirim başlık/gövde metinleri `AppLocalizations` anahtarları üzerinden gelir.
    - Gerekli yeni anahtarlar (örn. `notification_control_time`, `notification_low_stock`) eklenir ve her iki dilde de karşılığı vardır.
  - Adımlar:
    1. i18n dosyalarına yeni anahtarları yerleştir (parametreli metin yapısı planla: saat veya gün sayısı içerir).
    2. Planlayıcıda metinleri bu anahtarlardan üret.

- [ ] Saat girişlerinin doğrulanması ve tutarlılık
  - Açıklama: `ProfilePage` düzenleme diyaloğundaki saat alanları serbest metin; `AddProductSheet`’teki gibi `showTimePicker` ve `readOnly` kullanılmalı.
  - Etkilenen dosyalar: `lib/features/inventory/presentation/pages/profile_page.dart`
  - Kabul kriterleri:
    - Düzenleme dialogunda saat alanları yalnızca zaman seçici ile girilir.
    - HH:mm formatı garanti edilir; boş değerler opsiyonel kalır.
  - Adımlar:
    1. 4 adet saat alanını `TextField(readOnly: true, onTap: showTimePicker)` yapısına dönüştür.
    2. Kaydederken HH:mm dışı girişleri filtrelemeye devam et.

- [ ] i18n metinlerinde tutarlılık düzeltmeleri
  - Açıklama:
    - TR `validTimeFormat` değeri “SS:DD” yazıyor; “HH:MM” olmalı.
    - `notifyBeforeTimes` metni dosyalarda 30 saniye diyor, uygulama 10 dakika önce planlıyor.
    - `entries` TR’de tekil “Giriş” geçiyor; bağlam ürün sayısı, daha uygun çeviri gerekebilir.
  - Etkilenen dosyalar: `assets/i18n/tr.json`, `assets/i18n/en.json`
  - Kabul kriterleri:
    - Zaman formatı “HH:MM” olarak güncellenir.
    - 30 saniye/10 dakika tutarsızlığı giderilir (tercih: 10 dakika).
    - `entries` bağlama uygun şekilde düzeltilir (örn. “Kayıtlar” veya doğrudan `products` kullanımı).
  - Adımlar:
    1. TR/EN dosyalarında ilgili anahtarları güncelle.
    2. Gerekirse `HomePage`’de görünen etiket için uygun anahtarı kullan.

- [ ] iOS `DarwinNotificationDetails` ile ayrıntılı bildirim ayarları
  - Açıklama: iOS için `NotificationDetails` içinde `DarwinNotificationDetails` belirtilmemiş. Varsayılanlar çalışsa da sesi/sessizi açıkça yönetmek iyi olur.
  - Etkilenen dosyalar: `lib/core/notifications/notification_service.dart`
  - Kabul kriterleri:
    - `mode == 'sound'` iken ses açık, `silent` iken sessiz bildirim oluşturulur.
    - iOS tarafı için `DarwinNotificationDetails` atanır.
  - Adımlar:
    1. `showInstant` ve `scheduleAt` için iOS detaylarını ekle; `presentSound` vb. bayrakları `mode`’a göre ayarla.

- [ ] Bildirim yeniden planlama stratejisinin optimize edilmesi
  - Açıklama: Her state değişiminde tüm bildirimlerin iptal edilip yeniden planlanması performans maliyetli. Örn. notlar değiştiğinde planlamaya gerek yok.
  - Etkilenen dosyalar: `lib/features/inventory/application/app_state_controller.dart`, `lib/features/inventory/application/notification_planner.dart`
  - Kabul kriterleri:
    - Yalnızca bildirimle ilişkili alanlar değiştiğinde yeniden planlama yapılır (ürün listesi, kontrol saatleri, izin/mod ayarları, `reminderDays`).
  - Adımlar:
    1. `AppStateController` içinde önceki state ile farkı kontrol eden basit bir karşılaştırma ekle veya ilgili setter’larda `replan` çağır.
    2. Gerekirse kısa bir debounce ekle.

- [ ] Android yeniden başlatma sonrası planların korunması (opsiyonel)
  - Açıklama: Cihaz yeniden başlatıldığında planlanan bildirimler sıfırlanabilir.
  - Etkilenen dosyalar: Android manifest/receiver (gerekiyorsa), planlayıcı
  - Kabul kriterleri:
    - Uygulama ilk açılışında `replan` mutlaka tetiklenir (mevcut: var) ve/veya BOOT_COMPLETED ile tekrar planlanır.
  - Adımlar:
    1. Mevcut açılışta `replan` zaten çalışıyor; ek olarak ihtiyaç halinde BOOT receiver değerlendirilir.

- [ ] Android 14+ exact alarm izinlerinin değerlendirilmesi (opsiyonel)
  - Açıklama: `AndroidScheduleMode.exactAllowWhileIdle` bazı sürümlerde ek izin gerektirebilir (`SCHEDULE_EXACT_ALARM`).
  - Etkilenen dosyalar: Android manifest
  - Kabul kriterleri:
    - Hedef API düzeyine göre ek izin gereksinimi analiz edilir; gerekiyorsa dokümante edilir veya uygulanır.

- [ ] Küçük temizlikler
  - Açıklama:
    - `home_page.dart` içinde `flutter_riverpod` iki kez import edilmiş (biri `show StateProvider` ile). Tek import yeterli.
    - Kullanılmayan `dismissedBannerProvider` kaldırılmalı veya işlevi eklenmeli.
  - Etkilenen dosyalar: `lib/features/inventory/presentation/pages/home_page.dart`
  - Kabul kriterleri:
    - Tekrarlayan import kaldırılır.
    - Kullanılmayan provider kaldırılır veya banner gösterimi eklenir.

- [ ] Testler (öneri)
  - Açıklama: Ana akışlar için basit widget ve birim testleri eklemek geriye kaymayı önler.
  - Etkilenen dosyalar: `test/`
  - Kabul kriterleri:
    - Ürün ekle/düzenle/sil akışı için widget testi.
    - `NotificationPlanner` için birim testi (mock ile plan sayısı ve ID’ler).

---

Notlar:
- Mevcut veri göçleri: `Product.fromMap` tekli `stockControlTime` alanını listeye migrasyon yapıyor; bu davranış korunmalı.
- Yeni tarih formatına geçişte eski `lastStockUpdate` değerinin tek seferlik dönüştürülmesi, çift azalma riskini önler.


