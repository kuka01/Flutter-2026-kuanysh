import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

/// No network, no disk: used by `--dart-define=USE_FAKES=true` (demo mode,
/// airplane mode) and by the tests. Lives in lib/ because main.dart picks it.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, List<User>? users})
    : _users = [...(users ?? _seed)];

  /// true → every call throws NoConnectionException (the Offline view).
  bool fail;
  final List<User> _users;

  static const _seed = [
    User(
      id: 1,
      name: 'Aigerim Sadykova',
      username: 'aigerim',
      email: 'aigerim@example.kz',
      phone: '+7 701 000 0001',
      website: 'example.kz',
      address: Address(
        street: 'Tole Bi',
        suite: '59',
        city: 'Almaty',
        zipcode: '050000',
        geo: Geo(lat: 43.2557, lng: 76.9435),
      ),
      company: (name: 'KBTU', catchPhrase: 'Offline first'),
    ),
    User(
      id: 2,
      name: 'Daniyar Omarov',
      username: 'daniyar',
      email: 'daniyar@example.kz',
      phone: '+7 702 000 0002',
      address: Address(
        street: 'Kabanbay Batyr',
        suite: '53',
        city: 'Astana',
        zipcode: '010000',
        geo: Geo(lat: 51.0906, lng: 71.4180),
      ),
      company: (name: 'Fake Inc.', catchPhrase: 'Works without Wi-Fi'),
    ),
  ];

  @override
  Future<UsersResult> getAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (fail) throw const NoConnectionException();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    if (fail) throw const NoConnectionException();
    for (final u in _users) {
      if (u.id == id) return u;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    if (fail) throw const NoConnectionException();
    final created = User(
      id: _users.length + 1,
      name: draft.name,
      username: draft.username,
      email: draft.email,
      phone: draft.phone,
      website: draft.website,
      address: draft.address,
      company: draft.company,
    );
    _users.insert(0, created);
    return created;
  }
}
