#!/bin/sh
# Build the signed, obfuscated release and archive APK + symbols together.
# Run from the project root in Git Bash:  sh tool/release.sh
set -e
VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}')   # e.g. 1.0.1+2
OUT="releases/$VERSION"

flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json

mkdir -p "$OUT"
cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$OUT/users-$VERSION-arm64.apk"
cp -r build/symbols "$OUT/symbols"
ls -l "$OUT"
keytool -printcert -jarfile "$OUT/users-$VERSION-arm64.apk" | head -n 4
