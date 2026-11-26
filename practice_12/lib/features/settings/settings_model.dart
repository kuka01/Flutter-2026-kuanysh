import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._city,
    this._avatarFile,
  });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String? _avatarFile;

  bool get dark => _dark;
  String? get city => _city;

  /// File NAME inside Documents (not the full path: on iOS the app
  /// container path changes between updates).
  String? get avatarFile => _avatarFile;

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
}
