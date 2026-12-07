#!/usr/bin/env bash
# One-shot build of the Echo Android app bundle (.aab) for Google Play.
# Needs network to: dl.google.com (Android SDK), public-assets.chakrahq.com (icon), Maven/Gradle (allowed by default).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SDK="${ANDROID_HOME:-$HOME/android-sdk}"
BW="${BW_DIR:-$HERE/.bw}"   # where @bubblewrap/core is installed

# 1) Android SDK command-line tools
if [ ! -x "$SDK/cmdline-tools/latest/bin/sdkmanager" ]; then
  mkdir -p "$SDK/cmdline-tools"; cd "$SDK/cmdline-tools"
  curl -fsSLo tools.zip https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip
  unzip -q tools.zip && rm tools.zip && mv cmdline-tools latest
fi
export ANDROID_HOME="$SDK" ANDROID_SDK_ROOT="$SDK"
yes | "$SDK/cmdline-tools/latest/bin/sdkmanager" --licenses >/dev/null || true

# 2) Bubblewrap library
if [ ! -d "$BW/node_modules/@bubblewrap/core" ]; then mkdir -p "$BW"; (cd "$BW" && npm init -y >/dev/null && npm i @bubblewrap/core@1.28.1); fi
export BW_CORE="$BW/node_modules/@bubblewrap/core"

# 3) Generate the Android project
rm -rf "$HERE/twa"; node "$HERE/gen.js"

# 4) Install the SDK parts the project asks for
cd "$HERE/twa"
CSDK=$(grep -Eo 'compileSdk(Version)?[ =]+[0-9]+' app/build.gradle | grep -Eo '[0-9]+$' | head -1)
yes | "$SDK/cmdline-tools/latest/bin/sdkmanager" "platforms;android-$CSDK" "build-tools;$CSDK.0.0" "platform-tools" >/dev/null
echo "sdk.dir=$SDK" > local.properties

# 5) Upload key (made once; KEEP keys/ SAFE - lose it and Google must reset it)
KS="$HERE/keys/echo-upload.keystore"; PWF="$HERE/keys/password.txt"
if [ ! -f "$KS" ]; then
  mkdir -p "$HERE/keys"; openssl rand -base64 24 | tr -d '/+=' > "$PWF"
  keytool -genkeypair -v -keystore "$KS" -alias echo-upload -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$(cat "$PWF")" -keypass "$(cat "$PWF")" -dname "CN=BioQuant IQ GmbH, O=BioQuant IQ GmbH, C=CH"
fi

# 6) Build and sign
chmod +x gradlew; ./gradlew --no-daemon -q bundleRelease
AAB=app/build/outputs/bundle/release/app-release.aab
jarsigner -keystore "$KS" -storepass "$(cat "$PWF")" -keypass "$(cat "$PWF")" "$AAB" echo-upload >/dev/null
mkdir -p "$HERE/build"; cp "$AAB" "$HERE/build/echo-1.0.0-vc1.aab"
echo; echo "DONE: $HERE/build/echo-1.0.0-vc1.aab"
echo "Upload key SHA-256 (for assetlinks.json):"
keytool -list -v -keystore "$KS" -storepass "$(cat "$PWF")" -alias echo-upload | grep 'SHA256:'
grep -Eo '(targetSdk(Version)?|compileSdk(Version)?)[ =]+[0-9]+' app/build.gradle
