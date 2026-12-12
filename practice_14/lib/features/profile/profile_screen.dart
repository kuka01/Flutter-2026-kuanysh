import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _avatarName = 'avatar.jpg';

  File? _avatar;
  MemoryImage? _webAvatar; // browsers have no Documents folder: keep in memory

  @override
  void initState() {
    super.initState();
    unawaited(_loadAvatar());
  }

  Future<void> _loadAvatar() async {
    if (kIsWeb) return;
    final name = context.read<SettingsModel>().avatarFile;
    if (name == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$name');
    if (!await file.exists()) return;
    if (!mounted) return;
    setState(() => _avatar = file);
  }

  Future<void> _pick(ImageSource source) async {
    final settings = context.read<SettingsModel>();
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return; // Cancel: the feature works without a photo

    if (kIsWeb) {
      final image = MemoryImage(await picked.readAsBytes());
      if (!mounted) return;
      setState(() => _webAvatar = image);
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    final dest = File('${dir.path}/$_avatarName');
    await File(picked.path).copy(dest.path);
    await FileImage(dest).evict(); // same file name, new bytes
    await settings.setAvatarFile(_avatarName);

    if (!mounted) return;
    setState(() => _avatar = dest);
  }

  // The request happens at the moment of the tap, never in initState.
  Future<void> _takePhoto() async {
    if (kIsWeb) {
      // The browser asks for the camera itself; permission_handler has no web support.
      await _pick(ImageSource.camera);
      return;
    }
    final status = await Permission.camera.request();
    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        await _pick(ImageSource.camera);
      case PermissionStatus.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The camera is needed to take a profile photo.'),
          ),
        );
      case PermissionStatus.restricted:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The camera is restricted on this device.'),
          ),
        );
      case PermissionStatus.permanentlyDenied:
        await _showSettingsDialog();
    }
  }

  Future<void> _showSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera is turned off'),
        content: const Text(
          'To take a photo, allow the camera for this app in Settings. '
          'You can still choose a photo from the gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open ?? false) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _avatar;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 64,
              backgroundImage: _webAvatar ?? (avatar == null ? null : FileImage(avatar)),
              child: (_webAvatar == null && avatar == null)
                  ? const Icon(Icons.person, size: 64)
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _pick(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose photo'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.photo_camera),
              label: const Text('Take photo'),
            ),
          ],
        ),
      ),
    );
  }
}
