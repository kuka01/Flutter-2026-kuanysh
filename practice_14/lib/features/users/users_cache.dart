import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

import 'user.dart';

/// The last good list, kept in Documents.
/// Never getTemporaryDirectory(): the OS may clear it any time.
class UsersCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/users.json');
  }

  Future<void> save(List<User> list) async {
    if (kIsWeb) return; // no Documents folder in a browser
    final file = await _file();
    await file.writeAsString(jsonEncode([for (final u in list) u.toJson()]));
  }

  /// null = nothing saved yet (the honest Offline screen, not an empty list).
  Future<List<User>?> load() async {
    if (kIsWeb) return null;
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final raw = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [for (final e in raw) User.fromJson(e as Map<String, dynamic>)];
    } on FormatException {
      return null; // unreadable file == no cache
    } on TypeError {
      return null; // file from an older model shape == no cache
    }
  }
}
