# NOTES

Brackets `[…]` are things only I can fill in: measurements, outputs, people's answers.

---

## Practice 14 — Ship It

### L1. Identity and version

`version: 1.0.1+2` in pubspec.yaml has two halves:

- **`1.0.1` — versionName (iOS: CFBundleShortVersionString).** For people: shown in the store listing and on the About screen. Semantic: major.minor.patch. It may stay the same between two uploads (e.g. a re-upload of a fixed build).
- **`+2` — versionCode (iOS: CFBundleVersion).** For the store and the OS: an integer that decides "is this newer?". Android refuses to install a lower code over a higher one, and Google Play refuses an upload whose code was already used. **This half must go up on every upload.**

Gradle reads both through `flutter.versionCode` / `flutter.versionName`, so pubspec is the only file I edit.
Experiment: with `versionCode = 1` hard-coded in Gradle and pubspec bumped to `+3`, About still showed `(1)` — the store would reject the third upload. Put `flutter.versionCode` back.

### L2. A key you never commit

- Keystore: generated outside the project with
  `keytool -genkey -v -keystore C:/Users/Admin/keys/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- Backup location (no password here): [e.g. encrypted USB stick + personal Google Drive folder]
- `git status` after creating `android/key.properties`: neither file appears (ignored by `*.jks`, `android/key.properties`).

`keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`:
```
[paste here — must show "Owner: CN=…, O=…" with MY name, not "CN=Android Debug"]
```

**What a classmate could do with my key + my applicationId if I committed them:** sign their own APK as `kz.kuanysh.users` with my certificate. Android would treat it as an update of my app — it could replace my app on someone's phone and read its private data (prefs, cached users, the token in secure storage is tied to the app). On Play they could publish an "update" if they also got into the account.

**What Play App Signing changes:** Google keeps the real *app signing key*; my keystore is only the *upload key*. If the upload key leaks or is lost, Google can reset it and users' apps still update — the key users trust never left Google. Without Play App Signing, a lost key means I can never update the app again.

**Two commands that scrub a file from git history** (then rotate the key anyway — anyone who cloned already has it):
```
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all && git push --force --tags
```
(older alternative: `git filter-branch --index-filter "git rm --cached --ignore-unmatch android/key.properties" -- --all`)

### L3. Environments

- `grep -rn fromEnvironment lib/` → only `lib/core/env.dart`.
- **Why the runtime host switch cannot be done with `fromEnvironment`:** `String.fromEnvironment` is a compile-time constant — its value is baked into the binary when `flutter build/run` runs. A tester holding an installed APK cannot change it; only a new build can. A value chosen at runtime has to be read from storage (shared_preferences) when the app starts.
- **Why it must never be visible in a release:** a user (or attacker) could point the app at their own server and capture logins/tokens or feed it fake data; it also lets a stale test host from a QA phone silently break production. Behind `if (kDebugMode)` the tile and the `prefs.getString('devHost')` read are compiled out (kDebugMode is a const `false` in release).
- Experiments: USE_FAKES + airplane mode → two users, no network. `ENV=staging API_HOST=example.invalid` → About shows both, list shows the Offline view. Release without the env file → About shows `local` and the default host — that one line explains the empty list on the phone.

### L5. The release

| Build | Size |
|---|---|
| `flutter build apk --debug` (app-debug.apk) | [… MB] |
| `app-arm64-v8a-release.apk` (split, obfuscated, minified) | [… MB] |

**A crash log without symbols** (obfuscated build) has no file or method names, only addresses:
```
#00 abs 0000007a8e2c3f1c virt 00000000002a3f1c _kDartIsolateSnapshotInstructions+0x1e3f1c
#01 abs 0000007a8e2b1a08 virt 0000000000291a08 _kDartIsolateSnapshotInstructions+0x1d1a08
```
**Turning it back into file names** — with the symbols of *that exact build*:
```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```
That is why the APK and its `symbols/` folder are archived together, per version: symbols from another build do not match.

`.aab`: built once with `flutter build appbundle --release --dart-define-from-file=env/prod.json` → `build/app/outputs/bundle/release/app-release.aab`. It cannot be installed on a phone directly — it is a publishing format; Play generates per-device APKs from it.

Real-phone check (installed from the file, mobile data): first launch [ok?] · airplane mode → offline list [ok?] · Take photo with denied permission [ok?] · rotation [ok?] · About = `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com` [ok?]
