import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/format.dart';
import '../../utils/labels.dart';
import '../../widgets/app_widgets.dart';
import '../shared/order_detail_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _greeting = TextEditingController();
  String _deliveryType = 'delivery';
  String _paymentMethod = 'transfer_bank';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: context.read<AuthProvider>().user?.name ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _greeting.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    final orders = context.read<OrderProvider>();
    final navigator = Navigator.of(context);
    if (cart.isEmpty) {
      showSnack(context, 'Keranjang kosong', error: true);
      return;
    }

    setState(() => _loading = true);
    final result = await orders.createOrder(
      recipientName: _name.text.trim(),
      recipientPhone: _phone.text.trim(),
      deliveryType: _deliveryType,
      address: _deliveryType == 'delivery' ? _address.text.trim() : null,
      greetingMessage: _greeting.text.trim(),
      paymentMethod: _paymentMethod,
      items: cart.items
          .map((i) => <String, int>{'product_id': i.product.id, 'quantity': i.quantity})
          .toList(),
    );
    if (!mounted) return;
    setState(() => _loading = false);

    final order = result.order;
    if (order == null) {
      showSnack(context, result.error ?? 'Gagal membuat pesanan', error: true);
      return;
    }
    cart.clear();
    showSnack(context, 'Pesanan ${order.orderNumber} berhasil dibuat');
    navigator.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => OrderDetailScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: CenteredBody(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Pengambilan', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                      value: 'delivery',
                      label: Text('Diantar'),
                      icon: Icon(Icons.local_shipping_outlined)),
                  ButtonSegment<String>(
                      value: 'pickup',
                      label: Text('Ambil di Toko'),
                      icon: Icon(Icons.store_outlined)),
                ],
                selected: <String>{_deliveryType},
                onSelectionChanged: (s) => setState(() => _deliveryType = s.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: fieldDecoration('Nama penerima', icon: Icons.person_outline),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama penerima wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: fieldDecoration('Nomor telepon', icon: Icons.phone_outlined),
                validator: (v) => RegExp(r'^[0-9+\-\s]{8,20}$').hasMatch((v ?? '').trim())
                    ? null
                    : 'Nomor telepon tidak valid (8–20 digit)',
              ),
              if (_deliveryType == 'delivery') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  maxLines: 3,
                  decoration:
                      fieldDecoration('Alamat pengiriman', icon: Icons.location_on_outlined),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Alamat wajib diisi untuk pesanan diantar'
                      : null,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _greeting,
                maxLines: 2,
                decoration:
                    fieldDecoration('Pesan kartu ucapan (opsional)', icon: Icons.card_giftcard),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: fieldDecoration('Metode pembayaran', icon: Icons.payments_outlined),
                items: const ['transfer_bank', 'e_wallet', 'qris']
                    .map((m) => DropdownMenuItem<String>(
                        value: m, child: Text(paymentMethodLabel(m))))
                    .toList(),
                onChanged: (v) => setState(() => _paymentMethod = v ?? _paymentMethod),
              ),
              const SizedBox(height: 20),
              const Text('Ringkasan', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...cart.items.map(
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(child: Text('${i.quantity} x ${i.product.name}')),
                      Text(formatRupiah(i.subtotal)),
                    ],
                  ),
                ),
              ),
              const Divider(),
              Row(
                children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(formatRupiah(cart.totalPrice),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Pembayaran dikonfirmasi manual oleh admin setelah Anda melakukan transfer.',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _submit,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Buat Pesanan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
