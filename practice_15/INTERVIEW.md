# INTERVIEW

Format: **definition · where it lives in my code · one level deeper**, then stop.
★ = took over 40 s or started with "it depends" in the pair practice → rehearse again.
✗ = wrong or vague when checked against the slides (write what was wrong next to it).

---

## Twenty questions

**1. StatelessWidget vs StatefulWidget?**
A StatelessWidget is described only by its constructor arguments; a StatefulWidget has a separate `State` object that survives rebuilds and holds mutable fields. In my app `UsersScreen` is stateless (it watches `UsersModel`), while `LoginScreen` is stateful because it owns text controllers and a `_busy` flag. The widget itself is still immutable and rebuilt often — it is the `State` object that the framework keeps in the element tree.

**2. What does `setState` do?**
It marks the element dirty so that `build()` runs again on the next frame, after running the callback that changes fields. I use it only for state local to one screen, e.g. `_busy` in `login_screen.dart`; shared state lives in ChangeNotifiers. Calling it after `dispose()` throws, so after an `await` you check `mounted` first.

**3. What is `BuildContext`?**
It is the widget's handle to its place (its element) in the tree. I use it in `settings_screen.dart` for `Navigator.of(context)` and `context.read<AuthModel>()` — both look *up* the tree from that position. A context from above a Provider cannot find that Provider, which is why `ChangeNotifierProvider` sits above `MaterialApp` in `main.dart`.

**4. `initState` and `dispose` — what goes there?**
`initState` runs once when the State is created, `dispose` once when it is removed for good. In `dev_host_tile.dart` the `TextEditingController` is created once as a `late final` field and disposed in `dispose()`. Creating a controller inside `build()` would make a new one on every rebuild, lose the typed text and leak the old ones.

**5. When do you need a `Key`?**
When the framework cannot tell by type and position which widget is which — reordered lists, or forcing a widget to restart. In `settings_screen.dart` the city dropdown has `key: ValueKey(current)` so that it rebuilds its internal state when the saved city changes. Keys make the element match by key instead of by index, so state moves with the item instead of staying in its old slot.

**6. Why `const` constructors?**
A `const` widget is created once at compile time and reused, so Flutter can skip rebuilding that subtree. My extracted leaves like `const Icon(Icons.cloud_off)` and `const DevHostTile()` in Settings are const. Because the instance is identical between builds, the framework's `==` check short-circuits and the element is not updated at all.

**7. Future and async/await — and why is the future a field?**
A `Future` is a value that arrives later; `await` pauses the async function until it completes without blocking the UI thread. In `about_screen.dart` `PackageInfo.fromPlatform()` is stored in a `late final` field and passed to `FutureBuilder`. If I called it inside `build()`, every rebuild would start a new future and the builder would flash back to the loading state.

**8. Stream vs Future, and `setState` after dispose?**
A Future gives one value; a Stream gives many over time and must be cancelled. Every `await` in my screens (e.g. `_submit` in `login_screen.dart`) is followed by a `mounted` check before touching context or setState. A stream subscription not cancelled in `dispose()` keeps calling `setState` on a dead State — the classic "setState() called after dispose()" error.

**9. ChangeNotifier and provider?**
A ChangeNotifier holds state and calls `notifyListeners()` when it changes; provider puts it in the tree and rebuilds the widgets that listen. `UsersModel` in `users_model.dart` sets `loading`, then items or error, notifying each time. In `SettingsModel.setDark` I notify *before* writing to disk, so the UI never waits for I/O.

**10. `watch` vs `read` vs `select`?**
`watch` subscribes the widget to the model and rebuilds it on every notify; `read` gets the model once without subscribing; `select` subscribes to one derived value only. `build()` in `users_screen.dart` uses `context.watch<UsersModel>()`, while the Sign out `onTap` in `settings_screen.dart` uses `context.read<AuthModel>().logout()`. `watch` inside a callback throws in debug, and `select((SettingsModel s) => s.dark)` would rebuild only when `dark` changes, not on every city change.

**11. Navigator — how do you pass data between screens?**
`Navigator.push` puts a route on a stack and `pop` removes it, optionally returning a value. `users_screen.dart` pushes `UserDetailScreen(user: u)` through the constructor; `dev_host_tile.dart` awaits `showDialog<String>` and gets the host from `pop(value)`. `push` returns a `Future<T?>` that completes with that value, or with `null` when the user taps back.

**12. Form validation?**
A `Form` with a `GlobalKey<FormState>` groups `TextFormField`s; `validate()` runs each field's validator and shows the error strings. `login_screen.dart` and `new_user_screen.dart` use this before calling the model. I keep the rule as a plain function so a unit test can check it without pumping any widget.

**13. How do you handle HTTP errors?**
Status first, body second: map the response to a typed exception before reading JSON. `ApiClient._check` in `core/api/api_client.dart` throws `UnauthorizedException`, `NotFoundException` or `ServerException`; `SocketException`/timeout become `NoConnectionException`. Because `ApiException` is `sealed`, the `switch` in `users_screen.dart` is exhaustive with no `default` — a new exception type is a compile error, not a forgotten case.

**14. JSON: int vs double?**
`jsonDecode` returns `int` for `5` and `double` for `5.0`, so `json['x'] as double` crashes when the server sends a whole number. In `user.dart` `Geo.fromJson` parses lat/lng, which the server sends as *strings*, so it uses `double.parse(json['lat'] as String)`. The safe pattern for numbers is `(json['x'] as num).toDouble()`; on the web, every JS number is a double, so the same code can behave differently there.

**15. shared_preferences vs secure storage vs files?**
shared_preferences is for small non-secret settings, secure storage is encrypted (Keychain/Keystore) for secrets, files are for larger data. Dark mode and city filter are in prefs (`settings_model.dart`), the token in `core/storage/secure_store.dart`, the cached list in `users.json` (`users_cache.dart`). The cache lives in the Documents directory, never the temporary one, because the OS may clear temp at any time.

**16. Loading, error, empty, data — how do you show them?**
Four states, one `switch` in one place, so no state is forgotten. `UsersScreen._body` shows a spinner while `loading`, a message per exception type with Retry, and the list with a "saved data" banner when `fromCache`. "Nothing saved yet" returns `null` from the cache rather than an empty list, so the user sees an honest Offline screen instead of "no users".

**17. Repository pattern and dependency injection?**
A repository hides where data comes from behind an interface; the model gets it through the constructor instead of creating it. `UserRepository` in `user_repository.dart` has `HttpUserRepository` and `FakeUserRepository`; `main.dart` is the only place that chooses one. That is what lets `UsersModel` be tested with a fake that fails on demand, and lets `USE_FAKES=true` run the app with no network.

**18. Unit vs widget vs integration tests?**
A unit test checks a function or class, a widget test pumps a widget tree without a device, an integration test drives the real app on a device. My tests check `User.fromJson`, `UsersModel` with a fake, status mapping with `MockClient`, and one widget test for the offline view with Retry. `MockClient` from `package:http/testing` replaces the network, so the whole suite runs offline in seconds.

**19. Hot reload vs hot restart?**
Hot reload injects changed code and keeps the State; hot restart re-runs `main()` and loses all state. Changing a `build()` method is a reload; changing `main.dart`, `initState`, or a `const` from `Env` needs a restart. `--dart-define` values are compiled in, so changing them needs a full `flutter run`, not even a restart.

**20. What makes a release build different?**
It is AOT-compiled, has no debug asserts and is signed with the developer's key. In my project `build.gradle.kts` uses `signingConfigs.getByName("release")` from `key.properties`, and the version comes from pubspec. `--obfuscate --split-debug-info` strips names, so crash logs need the archived symbols and `flutter symbolize`.

---

## Three stories

### A bug in five beats
- **Symptom:** the Settings screen showed a red error screen, but only sometimes — when the app had started offline.
- **Wrong first guess:** I thought shared_preferences returned a broken value and started clearing app data.
- **What found it:** reading the first line of the error instead of the screen: "There should be exactly one item with [DropdownButton]'s value". The saved city ("Gwenborough") was not in the list, because offline the list of cities was empty.
- **The fix:** in `settings_screen.dart`, use the saved city only if it is in the list (`cities.contains(settings.city) ? settings.city : null`), plus a `ValueKey` so the dropdown resets when the list arrives.
- **The habit:** I read the message and the first frame from my own code before guessing — and I test every screen once in airplane mode.

### A design decision
The repository receives its `ApiClient` (and the client receives `http.Client`) through the constructor instead of creating them inside. The alternative was `http.get(...)` directly in the model: less code on day one, but then every test would need the real internet and I could never show the Offline state on demand. With injection, tests use `MockClient`, demo mode uses `FakeUserRepository`, and `main.dart` is the one place that wires real objects.

### One thing I would do differently
I would write the fake repository first and build every screen against it — loading, error, empty and data — before touching the real API. Here the real API came first, the screens were shaped around its happy path, and the offline and error states were added later and needed refactoring in Practice 13. Next project: interface + fake on day one, the HTTP version last.
