import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Throws ApiException - the form catches it and shows a SnackBar.
  Future<void> create(User draft) async {
    final created = await _repo.create(draft);
    items = [created, ...items];
    notifyListeners();
  }

  List<String> get cities =>
      ({for (final u in items) u.address.city}.toList()..sort());

  List<User> visible(String? city) => city == null
      ? items
      : [
          for (final u in items)
            if (u.address.city == city) u,
        ];
}
