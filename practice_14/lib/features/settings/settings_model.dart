import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._city,
    this._avatarFile,
    this._devHost,
  });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String? _avatarFile;
  String? _devHost;

  bool get dark => _dark;
  String? get city => _city;

  /// File NAME inside Documents (not the full path: on iOS the app
  /// container path changes between updates).
  String? get avatarFile => _avatarFile;

  /// Debug builds only: a host picked at runtime by a tester.
  /// null = use Env.host (the one baked in at build time).
  String? get devHost => _devHost;

  // The screen must not wait for the disk: notify first, write second.
  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setAvatarFile(String? name) async {
    _avatarFile = name;
    notifyListeners();
    if (name == null) {
      await _prefs.remove('avatarFile');
    } else {
      await _prefs.setString('avatarFile', name);
    }
  }

  /// Takes effect on the next cold start: main.dart reads it once.
  Future<void> setDevHost(String? host) async {
    final h = (host == null || host.trim().isEmpty) ? null : host.trim();
    _devHost = h;
    notifyListeners();
    if (h == null) {
      await _prefs.remove('devHost');
    } else {
      await _prefs.setString('devHost', h);
    }
  }
}
