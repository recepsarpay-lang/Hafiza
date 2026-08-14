# Termux'ta APK derleme

## Başlamadan — dosya yolları

Termux'un ev dizini ile Android'in dosya yöneticisinde gördüğün depolama ayrı yerler. İndirdiğin zip'i Termux'un görebilmesi için önce depolama erişimini açman gerekir.

```bash
# 1) Depolama erişimini aç (bir kez; telefonda izin penceresi çıkar)
termux-setup-storage

# 2) İndirdiğin zip genelde buradadır:
#    /storage/emulated/0/Download/hafiza-android-proje.zip
#    Termux içinden aynı yer:  ~/storage/downloads/
ls ~/storage/downloads/hafiza-android-proje.zip

# 3) Ev dizinine aç (derlemeyi paylaşımlı depoda değil, ev dizininde yap)
cd ~
unzip ~/storage/downloads/hafiza-android-proje.zip

# 4) Proje klasörüne gir — bundan sonraki her komut BURADA çalışır
cd ~/proj
```

Artık `~/proj` içindesin. Tam yol: `/data/data/com.termux/files/home/proj`

Derleme bitince APK şurada olur:
```
~/proj/app/build/outputs/apk/debug/app-debug.apk
```
Betik bunu ayrıca `~/storage/downloads/` içine de kopyalar; oradan dosya yöneticisiyle açıp kurarsın.

---

## Yol 1 — proot + Ubuntu (önerilen, güvenilir)

`~/proj` içindeyken:

```bash
bash termux-build.sh
```

Betik şunları yapar: proot-distro ile Ubuntu kurar, içine JDK 17 ve Android SDK'yı indirir, sonra normal `./gradlew assembleDebug` çalıştırır. Çıktı:

```
~/proj/app/build/outputs/apk/debug/app-debug.apk
```

Betik bu APK'yı derleme sonunda `~/storage/downloads/hafiza.apk` olarak da kopyalar. Kurmak için ya dosya yöneticisinde `Download` klasöründen `hafiza.apk`'ye dokun, ya da:
```bash
termux-open ~/storage/downloads/hafiza.apk
```

**Neden proot?** Modern Gradle, `aapt2` ve `d8` adında glibc için derlenmiş ikili dosyalar çalıştırır. Termux bionic libc kullandığından bunlar çıplak Termux'ta "cannot execute" hatasıyla kırılır. proot içindeki Ubuntu gerçek glibc taşır, sorun ortadan kalkar. İlk çalıştırma birkaç yüz MB indirir; sonraki derlemeler hızlıdır.

> `termux-open` için `pkg install termux-api` gerekir; yoksa APK'yı dosya yöneticisiyle açıp kurabilirsin.

---

## Yol 2 — saf Termux, Gradle'sız (ileri seviye)

Bu proje **sıfır dış bağımlılık** taşıdığı için (yalnızca Android çerçevesi), Gradle olmadan elle de derlenebilir. Avantajı: proot'a gerek yok. Dezavantajı: build-tools ikili dosyalarının Termux'ta çalışan sürümlerini kurman gerekir.

Gerekenler (its-pointless deposundan):
```bash
pkg install openjdk-17 kotlin dx aapt aapt2 apksigner
```
Not: Bu paketlerin Termux için derlenmiş sürümleri sürekli değişir; bazı cihazlarda `aapt2` yerine `aapt` ile klasik `apkbuilder` akışı gerekebilir. Kırılırsa Yol 1'e dön.

Kabaca akış (android.jar'ı SDK'dan ya da bir aynadan alman gerekir):
```bash
# 1) Kotlin -> class
kotlinc -classpath android.jar app/src/main/java/com/srpy/hafiza/*.kt -d classes/

# 2) class -> dex
d8 --lib android.jar --output . classes/**/*.class

# 3) kaynakları derle + APK iskeleti
aapt2 compile --dir app/src/main/res -o res.zip
aapt2 link -o app-unsigned.apk -I android.jar \
  --manifest app/src/main/AndroidManifest.xml \
  -R res.zip --java gen/ -A app/src/main/assets

# 4) dex'i APK'ya ekle
zip -uj app-unsigned.apk classes.dex

# 5) imzala (debug anahtarıyla)
apksigner sign --ks debug.keystore --ks-pass pass:android \
  --out app-debug.apk app-unsigned.apk
```

Bu yol çalışır ama build-tools sürüm uyumu kırılgandır. Sadece proot istemiyorsan uğraş; aksi halde Yol 1 her zaman daha az baş ağrısıdır.

---

## Hangisini seçmeli?

- Sadece APK'yı istiyorsan → **Yol 1**.
- Telefonda tek satır Gradle çalıştırmadan, minimum kurulumla derlemek bir meydan okumaysa → Yol 2.
- Bilgisayarın varsa, en kolayı hâlâ GitHub Actions (repoya it, Artifacts'tan indir) — `README.md`'ye bak.
