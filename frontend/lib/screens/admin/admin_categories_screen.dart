import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/category_model.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/app_widgets.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  Future<void> _openForm(BuildContext context, {CategoryModel? category}) async {
    final catalog = context.read<CatalogProvider>();
    final nameCtrl = TextEditingController(text: category?.name ?? '');
    final descCtrl = TextEditingController(text: category?.description ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(category == null ? 'Tambah Kategori' : 'Edit Kategori'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: fieldDecoration('Nama kategori'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descCtrl,
                maxLines: 3,
                decoration: fieldDecoration('Deskripsi'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.of(ctx).pop(true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    final name = nameCtrl.text.trim();
    final desc = descCtrl.text.trim();
    // Controller sengaja tidak di-dispose di sini: animasi tutup dialog masih berjalan.
    if (saved != true || !context.mounted) return;

    final error = await catalog.saveCategory(id: category?.id, name: name, description: desc);
    if (!context.mounted) return;
    if (error != null) {
      showSnack(context, error, error: true);
    } else {
      showSnack(context, 'Kategori disimpan');
    }
  }

  Future<void> _delete(BuildContext context, CategoryModel c) async {
    final catalog = context.read<CatalogProvider>();
    final ok = await confirmDialog(context,
        title: 'Hapus kategori?', message: '"${c.name}" akan dihapus.', confirmText: 'Hapus');
    if (!ok || !context.mounted) return;
    final error = await catalog.deleteCategory(c.id);
    if (!context.mounted) return;
    if (error != null) {
      showSnack(context, error, error: true);
    } else {
      showSnack(context, 'Kategori dihapus');
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    Widget body;
    if (catalog.loading && catalog.categories.isEmpty) {
      body = const LoadingView();
    } else if (catalog.error != null && catalog.categories.isEmpty) {
      body = ErrorView(message: catalog.error!, onRetry: catalog.loadAll);
    } else if (catalog.categories.isEmpty) {
      body = const EmptyView(
          icon: Icons.category_outlined, message: 'Belum ada kategori. Tambahkan dengan tombol +');
    } else {
      body = RefreshIndicator(
        onRefresh: catalog.loadAll,
        child: CenteredBody(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: catalog.categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final c = catalog.categories[i];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${c.productCount} produk${c.description == null ? '' : ' • ${c.description}'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => _openForm(context, category: c),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Color(0xFFB23A48)),
                    onPressed: () => _delete(context, c),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Kategori'),
      ),
    );
  }
}
