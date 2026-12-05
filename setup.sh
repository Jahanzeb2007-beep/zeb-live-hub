#!/usr/bin/env bash
# One-time setup: creates the Android folder and fixes the manifest.
# Run inside this folder:  bash setup.sh
set -e

flutter create . --platforms=android --project-name iptv_player --org com.zeb.iptv
rm -rf test
flutter pub get

M=android/app/src/main/AndroidManifest.xml

# 1) Internet permission (release builds need it in the main manifest)
if ! grep -q 'android.permission.INTERNET' "$M"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$M"
fi

# 2) Allow http:// streams (many IPTV links are not https)
if ! grep -q 'usesCleartextTraffic' "$M"; then
  sed -i 's#<application#<application android:usesCleartextTraffic="true"#' "$M"
fi

# 3) App name
sed -i 's#android:label="[^"]*"#android:label="IPTV Player"#' "$M"

echo
echo "Setup complete. Now build the APK with:"
echo "  flutter build apk --release"
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
