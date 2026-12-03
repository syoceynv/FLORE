import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../utils/format.dart';
import '../../widgets/app_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(p.name, overflow: TextOverflow.ellipsis)),
      body: CenteredBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ProductImage(url: p.imageUrl, width: double.infinity),
            ),
            const SizedBox(height: 16),
            Text(p.categoryName, style: const TextStyle(color: AppColors.sage)),
            const SizedBox(height: 4),
            Text(p.name,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(formatRupiah(p.price),
                style: const TextStyle(
                    fontSize: 20,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text(p.description.isEmpty ? 'Belum ada deskripsi.' : p.description),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('Jumlah', style: TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                IconButton.outlined(
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 44,
                  child: Text('$_qty',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                IconButton.outlined(
                  onPressed: _qty < CartProvider.maxQty ? () => setState(() => _qty++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                context.read<CartProvider>().add(p, quantity: _qty);
                showSnack(context, '${p.name} ditambahkan ke keranjang');
              },
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              icon: const Icon(Icons.add_shopping_cart),
              label: Text('Tambah ke Keranjang • ${formatRupiah(p.price * _qty)}'),
            ),
          ],
        ),
      ),
    );
  }
}
