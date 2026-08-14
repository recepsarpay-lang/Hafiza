#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
# Hafıza — Termux'ta APK derleme (proot-distro / Ubuntu yolu)
# ============================================================
# Neden proot: modern Android Gradle eklentisi aapt2/d8 gibi glibc
# ikili dosyaları çalıştırır. Termux bionic libc kullandığı için bunlar
# çıplak Termux'ta kırılır. proot içinde gerçek bir Ubuntu çalıştırıp
# derlemeyi orada yaparız; glibc sorunu tümden ortadan kalkar.
#
# KULLANIM (Termux'ta, bu proje klasörünün içinde):
#   bash termux-build.sh
#
# İlk çalıştırma bağımlılıkları indireceği için uzun sürer; sonrakiler hızlı.
set -e

echo ">> Termux paketleri kuruluyor..."
pkg update -y
pkg install -y proot-distro wget

echo ">> Ubuntu (proot) kuruluyor..."
proot-distro install ubuntu 2>/dev/null || echo "   (zaten kurulu)"

# Proje klasörünün mutlak yolu — proot içine bağlayacağız
PROJ="$(pwd)"

echo ">> Ubuntu içinde derleme başlıyor..."
proot-distro login ubuntu --bind "$PROJ:/proj" -- bash -c '
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y openjdk-17-jdk-headless wget unzip

# Android komut satırı araçları (SDK) — bir kez kurulur
SDK=/opt/android-sdk
if [ ! -d "$SDK/cmdline-tools/latest" ]; then
  mkdir -p "$SDK/cmdline-tools"
  cd /tmp
  wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -O cmdtools.zip
  unzip -q cmdtools.zip
  mv cmdline-tools "$SDK/cmdline-tools/latest"
fi
export ANDROID_HOME="$SDK"
export PATH="$SDK/cmdline-tools/latest/bin:$PATH"

yes | sdkmanager --licenses >/dev/null 2>&1 || true
sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0" >/dev/null

cd /proj
chmod +x gradlew
echo "sdk.dir=$SDK" > local.properties
./gradlew assembleDebug --no-daemon
'

APK="$PROJ/app/build/outputs/apk/debug/app-debug.apk"
if [ -f "$APK" ]; then
  echo ""
  echo ">> BAŞARILI. APK burada:"
  echo "   $APK"

  # Dosya yöneticisinin görebilmesi için paylaşımlı Download'a kopyala
  DL="$HOME/storage/downloads"
  if [ -d "$DL" ]; then
    cp "$APK" "$DL/hafiza.apk"
    echo ""
    echo ">> Ayrıca buraya kopyalandı (dosya yöneticisinden kurabilirsin):"
    echo "   $DL/hafiza.apk"
    echo "   Android'de görünen yol:  /storage/emulated/0/Download/hafiza.apk"
    echo ""
    echo ">> Doğrudan kurmak için:"
    echo "   termux-open \"$DL/hafiza.apk\""
  else
    echo ""
    echo ">> Not: paylaşımlı depolama açık değil. Şununla açıp Download'a kopyalayabilirsin:"
    echo "   termux-setup-storage"
    echo "   cp \"$APK\" ~/storage/downloads/hafiza.apk"
  fi
else
  echo ">> Derleme bitti ama APK bulunamadı; yukarıdaki çıktıda hatayı ara."
  exit 1
fi
