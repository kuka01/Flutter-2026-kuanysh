# Users — a Flutter REST client

A small Android/iOS app that lists users from a REST API, shows details, works offline from a cache and keeps the sign-in token in secure storage — built for the KBTU Mobile Development course, 2026.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it

```
flutter pub get
flutter run                                            # defaults: local · jsonplaceholder.typicode.com
flutter run --dart-define=USE_FAKES=true               # no network needed (two fake users)
flutter run --dart-define-from-file=env/local.json     # local environment
flutter build apk --release --dart-define-from-file=env/prod.json
```

Staging check (host that does not exist → Offline view):
`flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid`

Release APK (arm64): see **Releases** → v1.0.1. Interview prep (Practice 15): [`../practice_15`](../practice_15) — install on any Android phone.
Full signed + obfuscated build with archived symbols: `sh tool/release.sh` (needs `android/key.properties`, see `android/key.properties.example`).

## Architecture (five lines)

- `features/<name>/` — screen, ChangeNotifier, repository, per feature (users, auth, settings, profile, about)
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException; `core/env.dart` — the only `fromEnvironment`
- repositories behind interfaces (`UserRepository` → `HttpUserRepository` / `FakeUserRepository`); fakes for tests and demo mode
- storage: shared_preferences (settings), secure storage (token), file cache (`users.json` in Documents)
- `flutter test`: [N] tests — models, error mapping, one widget test

## Decisions

- provider + ChangeNotifier instead of setState: the users list and the city filter are read by three screens.
- The repository takes `ApiClient` (which takes `http.Client`) through the constructor → tests use `MockClient`, demo mode uses `FakeUserRepository`.
- The server's contract breaks become `BadResponseException` in the repository, not a crash in a widget.
- Environments are compile-time (`--dart-define-from-file`), so a release can never point at a laptop by accident; the runtime host switch exists only in debug.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| users list, details, offline cache | Kuanysh Tashbolat | [classmate] |
| auth, settings, about, release | Kuanysh Tashbolat | [classmate] |

## Pre-release checklist (Practice 14 — 14 boxes)

Tick each box only after you have checked it; the proof is in brackets.

- [ ] 1. applicationId is mine and reverse-domain — `kz.kuanysh.users` (android/app/build.gradle.kts)
- [ ] 2. Version bumped in one place — pubspec `1.0.1+2`; versionCode/versionName = `flutter.*` (About shows `1.0.1 (2)`)
- [ ] 3. Release signed with my upload key, not debug — `keytool -printcert -jarfile …` (NOTES.md)
- [ ] 4. No secret ever committed — `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [ ] 5. Keystore backed up off this laptop — (NOTES.md, place only, no password)
- [ ] 6. Host baked in at build time — `--dart-define-from-file=env/prod.json`; About says `release · prod`
- [ ] 7. INTERNET permission in the main manifest — android/app/src/main/AndroidManifest.xml
- [ ] 8. Display name "Users" — AndroidManifest `android:label`, Info.plist `CFBundleDisplayName`
- [ ] 9. Own icon, adaptive on Android — `dart run flutter_launcher_icons` (assets/icon/)
- [ ] 10. Own splash, Android 12 included — `dart run flutter_native_splash:create` (assets/splash/)
- [ ] 11. Obfuscated, symbols archived with the APK — `--obfuscate --split-debug-info`; releases/1.0.1+2/symbols
- [ ] 12. Code quality — `flutter analyze` 0 · `dart format .` clean · `flutter test` green · `tool/check_layers.sh` empty
- [ ] 13. Installed from the file on a real phone over mobile data — first launch, airplane mode, denied camera, rotation (screenshot_about_release.png)
- [ ] 14. GitHub Release v1.0.1 with the arm64 APK, pubspec version in the title (screenshot_release_page.png)

## Quality checks (output)

```
$ flutter analyze
[paste output — expected: No issues found!]

$ dart format .
[paste output — expected: Formatted N files (0 changed)]

$ flutter test
[paste output — expected: All tests passed!]

$ sh tool/check_layers.sh
[expected: nothing]
```
