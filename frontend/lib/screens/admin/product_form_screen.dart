import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/product_model.dart';
import '../../providers/catalog_provider.dart';
import '../../services/image_upload.dart';
import '../../utils/image_picking.dart';
import '../../widgets/app_widgets.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _description;
  int? _categoryId;
  PickedImage? _image;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(text: p == null ? '' : p.price.toStringAsFixed(0));
    _description = TextEditingController(text: p?.description ?? '');
    final categories = context.read<CatalogProvider>().categories;
    final wanted = p?.categoryId;
    if (wanted != null && categories.any((c) => c.id == wanted)) {
      _categoryId = wanted;
    } else if (categories.isNotEmpty) {
      _categoryId = categories.first.id;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final img = await pickImageFromGallery();
    if (img != null && mounted) setState(() => _image = img);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final categoryId = _categoryId;
    if (categoryId == null) {
      showSnack(context, 'Pilih kategori', error: true);
      return;
    }
    final catalog = context.read<CatalogProvider>();
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await catalog.saveProduct(
      id: widget.product?.id,
      categoryId: categoryId,
      name: _name.text.trim(),
      description: _description.text.trim(),
      price: double.parse(_price.text.trim()),
      image: _image,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showSnack(context, error, error: true);
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CatalogProvider>().categories;
    final existingUrl = widget.product?.imageUrl;

    Widget preview;
    final picked = _image;
    if (picked != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.memory(picked.bytes, fit: BoxFit.cover, width: double.infinity),
      );
    } else {
      preview = ProductImage(url: existingUrl, width: double.infinity);
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: CenteredBody(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AspectRatio(aspectRatio: 16 / 10, child: preview),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _saving ? null : _pick,
                icon: const Icon(Icons.image_outlined),
                label: Text(picked != null || existingUrl != null
                    ? 'Ganti Gambar'
                    : 'Pilih Gambar'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _categoryId,
                decoration: fieldDecoration('Kategori', icon: Icons.category_outlined),
                items: categories
                    .map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Kategori wajib dipilih' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: fieldDecoration('Nama produk'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama produk wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration: fieldDecoration('Harga (Rp)', hint: 'contoh: 285000'),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  if (n == null) return 'Harga harus berupa angka';
                  if (n < 0) return 'Harga tidak boleh negatif';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLines: 4,
                decoration: fieldDecoration('Deskripsi'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
