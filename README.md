# Medication Tracker

İlaç takip uygulaması - Flutter ile geliştirilmiş cross-platform mobil uygulama.

## Özellikler

- İlaç hatırlatıcıları ve bildirimler
- Exact alarm izni desteği (Android 12+)
- Çoklu dil desteği (Türkçe/İngilizce)
- Offline çalışma
- Modern ve kullanıcı dostu arayüz

## Gereksinimler

- Flutter 3.9.0+
- Dart 3.9.0+
- Android SDK 21+ (API level 21+)
- iOS 11.0+

## Kurulum

1. Projeyi klonlayın:
```bash
git clone <repository-url>
cd medication_tracker
```

2. Bağımlılıkları yükleyin:
```bash
flutter pub get
```

3. Uygulamayı çalıştırın:
```bash
flutter run
```

## Exact Alarm İzni

Android 12 ve üzeri sürümlerde, uygulama exact alarm izni gerektirir. Bu izin:

- `SCHEDULE_EXACT_ALARM`: Tam zamanında bildirim gönderme izni
- `USE_EXACT_ALARM`: Exact alarm kullanma izni

### İzin Kontrolü

Uygulama otomatik olarak exact alarm iznini kontrol eder ve gerekirse kullanıcıyı ayarlara yönlendirir.

### Manuel İzin Verme

1. Android Ayarlar > Uygulamalar > Medication Tracker
2. İzinler > Exact Alarm
3. "Tam zamanında bildirim gönder" seçeneğini etkinleştirin

## Geliştirme

### Test Çalıştırma

```bash
flutter test
```

### Build

```bash
# Android APK
flutter build apk

# iOS
flutter build ios
```

## Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'feat: add amazing feature'`)
4. Push yapın (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## Lisans

Bu proje MIT lisansı altında lisanslanmıştır.
