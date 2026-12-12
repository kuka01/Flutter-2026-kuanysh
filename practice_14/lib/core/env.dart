// lib/core/env.dart — the only file that knows the variable names.
// Values are baked in at BUILD time by --dart-define / --dart-define-from-file.
// `grep -rn fromEnvironment lib/` must print only this file.
abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
