# Hafıza — kişisel arama motoru

Telefonundaki bildirim, SMS ve takvimi tek bir hafızada toplayıp doğal dille aranabilir yapar. Veri cihazdan çıkmaz.

## APK'yı üç yoldan alabilirsin

### 1. GitHub Actions (yerel kurulum gerektirmez) — önerilen
1. Bu klasörü bir GitHub deposuna it (`git init && git add . && git commit && git push`).
2. Depoda **Actions** sekmesine gir, "APK derle" iş akışını çalıştır (push'ta otomatik başlar).
3. Bittiğinde **Artifacts** altından `hafiza-debug-apk` dosyasını indir.

CI, Android SDK'yı kendi kurar; senin bilgisayarına hiçbir şey kurman gerekmez.

### 2. Android Studio
1. Android Studio → **Open** → bu klasörü seç.
2. Gradle senkronunu bekle (ilk seferde bağımlılıkları indirir).
3. **Run** (yeşil ok) ya da **Build → Build APK(s)**.
4. APK: `app/build/outputs/apk/debug/app-debug.apk`

### 3. Komut satırı (yerelde Android SDK varsa)
```bash
export ANDROID_HOME=/yol/android-sdk   # SDK yolun
./gradlew assembleDebug
# çıktı: app/build/outputs/apk/debug/app-debug.apk
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

## Kurduktan sonra — izinler
Uygulama ilk açılışta izin ister. **Bildirim Erişimi zorunlu**, onsuz hiçbir veri gelmez:
- Açılışta seni **Ayarlar → Bildirim Erişimi** ekranına yönlendirir; Hafıza'yı aç.
- SMS ve Takvim izinlerini de ver.
- Bildirim erişimi verildiği an geçmiş bir yıllık takvim içeri alınır; bildirim ve SMS o andan itibaren birikir.

WhatsApp mesajları bildirim üzerinden gelir (sadece **gelen** mesajlar; kendi yazdıkların gelmez). Not bırakarak eksik kalan parçaları elle ekleyebilirsin.

## Yapı
- `app/src/main/assets/hafiza.html` — arayüz ve sorgu motoru (tek dosya)
- `Collector.kt` — SQLite deposu, bildirim dinleyici, SMS, takvim, JS köprüsü
- `MessagingStyle.kt` — WhatsApp mesaj çıkarıcı
- `MainActivity.kt` — WebView barındırıcı + izin akışı

## Notlar
- `minSdk = 28` (Android 9). MessagingStyle Person API'si bunu gerektiriyor.
- Debug APK imzasızdır, sideload için yeterlidir. Play'e koymayacaksan release/imza gerekmez.
- Yapay zekâ katmanı opsiyoneldir; kapalıyken uygulama tümüyle offline ve cihaz üstü çalışır.
