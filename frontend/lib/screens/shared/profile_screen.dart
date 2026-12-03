import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../utils/image_picking.dart';
import '../../widgets/app_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameFormKey = GlobalKey<FormState>();
  final _passFormKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  final _currentPass = TextEditingController();
  final _newPass = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: context.read<AuthProvider>().user?.name ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _currentPass.dispose();
    _newPass.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() action, String okMessage) async {
    setState(() => _busy = true);
    final error = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showSnack(context, error, error: true);
    } else {
      showSnack(context, okMessage);
    }
  }

  Future<void> _pickPhoto() async {
    final auth = context.read<AuthProvider>();
    final image = await pickImageFromGallery();
    if (image == null || !mounted) return;
    await _run(() => auth.uploadPhoto(image), 'Foto profil diperbarui');
  }

  Future<void> _removePhoto() async {
    final auth = context.read<AuthProvider>();
    final ok = await confirmDialog(context,
        title: 'Hapus foto?', message: 'Foto profil akan dihapus.', confirmText: 'Hapus');
    if (!ok || !mounted) return;
    await _run(() => auth.deletePhoto(), 'Foto profil dihapus');
  }

  Future<void> _saveName() async {
    if (!_nameFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    await _run(() => auth.updateProfile(name: _name.text.trim()), 'Nama diperbarui');
  }

  Future<void> _savePassword() async {
    if (!_passFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    setState(() => _busy = true);
    final error = await auth.updateProfile(
      currentPassword: _currentPass.text,
      newPassword: _newPass.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showSnack(context, error, error: true);
    } else {
      _currentPass.clear();
      _newPass.clear();
      showSnack(context, 'Password diperbarui');
    }
  }

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    final ok = await confirmDialog(context,
        title: 'Keluar?', message: 'Anda akan keluar dari akun ini.', confirmText: 'Keluar');
    if (!ok) return;
    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: CenteredBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: const Color(0xFFF7E4E8),
                    child: ClipOval(
                      child: SizedBox(
                        width: 104,
                        height: 104,
                        child: ProductImage(
                          url: user.photoUrl,
                          width: 104,
                          height: 104,
                          borderRadius: BorderRadius.circular(52),
                        ),
                      ),
                    ),
                  ),
                  Material(
                    color: AppColors.primary,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: _busy ? null : _pickPhoto,
                      icon: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                      tooltip: 'Ganti foto',
                    ),
                  ),
                ],
              ),
            ),
            if (user.photoUrl != null)
              Center(
                child: TextButton(
                  onPressed: _busy ? null : _removePhoto,
                  child: const Text('Hapus foto'),
                ),
              ),
            const SizedBox(height: 8),
            Center(
              child: Text(user.email, style: const TextStyle(color: AppColors.muted)),
            ),
            Center(
              child: Chip(
                label: Text(user.isAdmin ? 'Admin' : 'Pelanggan'),
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Ubah nama', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Form(
              key: _nameFormKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _name,
                      decoration: fieldDecoration('Nama'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: FilledButton(
                      onPressed: _busy ? null : _saveName,
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Ubah password', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Form(
              key: _passFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _currentPass,
                    obscureText: true,
                    decoration: fieldDecoration('Password saat ini'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Password saat ini wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _newPass,
                    obscureText: true,
                    decoration: fieldDecoration('Password baru (min. 6 karakter)'),
                    validator: (v) =>
                        (v == null || v.length < 6) ? 'Password minimal 6 karakter' : null,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _busy ? null : _savePassword,
                      child: const Text('Ganti Password'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _busy ? null : _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
