#!/usr/bin/env bash
# Builds the small signed APKs the server tests read. Run it only to change
# them: the keys are thrown away, so every run gives new certificates.
set -euo pipefail
cd "$(dirname "$0")/.."

: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK.}"
tools="$ANDROID_HOME/build-tools/36.0.0"
jar="$ANDROID_HOME/platforms/android-36/android.jar"
out="$PWD/server/test/fixtures/apk"
work="$(mktemp -d)"
mkdir -p "$out"

key() { # name, then keytool options
  local name=$1
  shift
  keytool -genkeypair -keystore "$work/$name.jks" -storepass android \
    -keypass android -alias key -validity 10000 -dname "CN=$name" "$@"
}
key main -keyalg RSA -keysize 2048
key other -keyalg RSA -keysize 2048
key big -keyalg RSA -keysize 4096
key ec -keyalg EC -groupname secp256r1

# The tests compare what the server reads with these.
for name in main other big ec; do
  digest=$(keytool -exportcert -keystore "$work/$name.jks" -storepass android \
    -alias key | sha256sum | cut -d' ' -f1)
  echo "$name $digest"
done >"$out/certificates.txt"

manifest() { # package, extra manifest attributes, body
  cat >"$work/AndroidManifest.xml" <<XML
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="$1" $2>
    $3
    <application android:hasCode="false" android:label="Sample" />
</manifest>
XML
}

# Makes an unsigned, aligned APK at $work/next.apk.
build() { # versionCode, targetSdk
  "$tools/aapt2" link -I "$jar" --manifest "$work/AndroidManifest.xml" \
    --min-sdk-version 26 --target-sdk-version "$2" \
    --version-code "$1" --version-name "$1.0" -o "$work/linked.apk"
  (cd "$work/extra" && zip -q -r -0 ../linked.apk .)
  "$tools/zipalign" -f 4 "$work/linked.apk" "$work/next.apk"
}

sign() { # file, key, then apksigner options
  local file=$1 name=$2
  shift 2
  "$tools/apksigner" sign --ks "$work/$name.jks" --ks-pass pass:android \
    "$@" --out "$out/$file" "$work/next.apk"
}

permissions() {
  for name in "$@"; do
    printf '<uses-permission android:name="android.permission.%s" />' "$name"
  done
}

modern=(--v1-signing-enabled false --v2-signing-enabled true --v3-signing-enabled true --v4-signing-enabled false)

mkdir -p "$work/extra/lib/arm64-v8a" "$work/extra/lib/x86_64"
echo library >"$work/extra/lib/arm64-v8a/libsample.so"
echo library >"$work/extra/lib/x86_64/libsample.so"

manifest org.example.sample "" "$(permissions INTERNET CAMERA)"
build 1 36
sign sample-1.apk main "${modern[@]}"
sign other-key.apk other "${modern[@]}"
sign ec.apk ec "${modern[@]}"
sign rsa4096.apk big "${modern[@]}"
sign v2-only.apk main --v1-signing-enabled false --v3-signing-enabled false --v4-signing-enabled false
sign v1-v2.apk main --v1-signing-enabled true --v3-signing-enabled false --v4-signing-enabled false
sign v1-only.apk main --v1-signing-enabled true --v2-signing-enabled false --v3-signing-enabled false --v4-signing-enabled false

"$tools/apksigner" rotate --out "$work/lineage" \
  --old-signer --ks "$work/main.jks" --ks-pass pass:android \
  --new-signer --ks "$work/other.jks" --ks-pass pass:android
for min in 28 33; do
  sign "rotated-$min.apk" main --next-signer --ks "$work/other.jks" \
    --ks-pass pass:android --lineage "$work/lineage" \
    --rotation-min-sdk-version "$min" "${modern[@]}"
done

manifest org.example.sample "" "$(permissions INTERNET CAMERA READ_CONTACTS)"
build 2 36
sign sample-2.apk main "${modern[@]}"

manifest org.example.another "" ""
build 3 36
sign other-package.apk main "${modern[@]}"

manifest org.example.sample 'split="config.en"' ""
build 1 36
sign split.apk main "${modern[@]}"

# Over 1 MB, so that the digest covers several chunks.
head -c 2500000 /dev/zero >"$work/extra/padding"
manifest org.example.sample "" ""
build 1 36
sign large.apk main "${modern[@]}"

echo "Wrote $out"
