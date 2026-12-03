import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/catalog_provider.dart';
import '../../utils/format.dart';
import '../../widgets/app_widgets.dart';
import 'product_form_screen.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  Future<void> _delete(BuildContext context, int id, String name) async {
    final catalog = context.read<CatalogProvider>();
    final ok = await confirmDialog(context,
        title: 'Hapus produk?', message: '"$name" akan dihapus.', confirmText: 'Hapus');
    if (!ok || !context.mounted) return;
    final error = await catalog.deleteProduct(id);
    if (!context.mounted) return;
    if (error != null) {
      showSnack(context, error, error: true);
    } else {
      showSnack(context, 'Produk dihapus');
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    Widget body;
    if (catalog.loading && catalog.products.isEmpty) {
      body = const LoadingView();
    } else if (catalog.error != null && catalog.products.isEmpty) {
      body = ErrorView(message: catalog.error!, onRetry: catalog.loadAll);
    } else if (catalog.products.isEmpty) {
      body = const EmptyView(
          icon: Icons.local_florist_outlined, message: 'Belum ada produk. Tambahkan dengan tombol +');
    } else {
      body = RefreshIndicator(
        onRefresh: catalog.loadAll,
        child: CenteredBody(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: catalog.products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final p = catalog.products[i];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  leading: ProductImage(
                      url: p.imageUrl,
                      width: 56,
                      height: 56,
                      borderRadius: BorderRadius.circular(10)),
                  title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${p.categoryName} • ${formatRupiah(p.price)}'),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => ProductFormScreen(product: p))),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Color(0xFFB23A48)),
                    onPressed: () => _delete(context, p.id, p.name),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Produk')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (catalog.categories.isEmpty) {
            showSnack(context, 'Buat kategori terlebih dahulu', error: true);
            return;
          }
          Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProductFormScreen()));
        },
        icon: const Icon(Icons.add),
        label: const Text('Produk'),
      ),
    );
  }
}
