import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// "Which build am I holding?" — answered in one glance.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.devHost});

  /// The runtime override from Settings (debug only), shown next to Env.host.
  final String? devHost;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // A field, not a call in build(): build may run many times.
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snap) {
          final info = snap.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.tag),
                title: Text('Version $version'),
                subtitle: Text('$_mode · ${Env.name} · ${Env.host}'),
              ),
              ListTile(
                leading: const Icon(Icons.build),
                title: const Text('Build mode'),
                subtitle: const Text(_mode),
              ),
              ListTile(
                leading: const Icon(Icons.layers),
                title: const Text('Environment'),
                subtitle: Text(Env.useFakes ? '${Env.name} · fakes' : Env.name),
              ),
              ListTile(
                leading: const Icon(Icons.dns),
                title: const Text('API host'),
                subtitle: Text(
                  widget.devHost == null
                      ? Env.host
                      : '${widget.devHost} (dev override of ${Env.host})',
                ),
              ),
              if (info != null)
                ListTile(
                  leading: const Icon(Icons.android),
                  title: const Text('Package'),
                  subtitle: Text(info.packageName),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Open-source licences'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
