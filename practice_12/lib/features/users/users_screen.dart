import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'user.dart';
import 'new_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Profile',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: _body(m, city),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _body(UsersModel m, String? city) {
    if (m.loading) return const Center(child: CircularProgressIndicator());

    // Exhaustive because ApiException is sealed: no default.
    return switch (m.error) {
      null => Column(
        children: [
          if (m.fromCache) _StaleBanner(onRetry: m.load),
          Expanded(
            child: RefreshIndicator(
              onRefresh: m.load,
              child: _UserList(m.visible(city)),
            ),
          ),
        ],
      ),
      NoConnectionException() => _Message(
        icon: Icons.wifi_off,
        text: 'No connection',
        onRetry: m.load,
      ),
      NotFoundException() || UnauthorizedException() => const _Message(
        icon: Icons.lock_outline,
        text: 'Not found or not allowed',
      ),
      ServerException(:final status) => _Message(
        icon: Icons.cloud_off,
        text: 'Server error ($status)',
        onRetry: m.load,
      ),
      BadResponseException() => const _Message(
        icon: Icons.bug_report,
        text: 'We could not read the server answer',
      ),
    };
  }
}

class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      leading: const Icon(Icons.cloud_off),
      content: const Text('Saved data · no connection'),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}

class _UserList extends StatelessWidget {
  const _UserList(this.users);

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: users.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final u = users[i];
        return ListTile(
          title: Text(u.name),
          subtitle: Text('${u.email} · ${u.address.city}'),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: u)),
          ),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: 12),
          Text(text),
          if (onRetry case final retry?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: FilledButton(onPressed: retry, child: const Text('Retry')),
            ),
        ],
      ),
    );
  }
}
