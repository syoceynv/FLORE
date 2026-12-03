import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../utils/format.dart';
import '../../utils/labels.dart';
import '../../widgets/app_widgets.dart';

/// Detail pesanan. [adminMode] = true menampilkan kontrol status & pembayaran,
/// false menampilkan tombol batalkan (jika masih "menunggu").
class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;
  final bool adminMode;

  const OrderDetailScreen({super.key, required this.order, this.adminMode = false});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late OrderModel _order;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  Future<void> _apply(Future<({OrderModel? order, String? error})> Function() action) async {
    setState(() => _busy = true);
    final result = await action();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.order != null) _order = result.order!;
    });
    if (result.error != null) {
      showSnack(context, result.error!, error: true);
    } else {
      showSnack(context, 'Pesanan diperbarui');
    }
  }

  Future<void> _cancel() async {
    final provider = context.read<OrderProvider>();
    final ok = await confirmDialog(context,
        title: 'Batalkan pesanan?',
        message: 'Pesanan ${_order.orderNumber} akan dibatalkan.',
        confirmText: 'Batalkan');
    if (!ok || !mounted) return;
    await _apply(() => provider.cancel(_order.id));
  }

  Future<void> _changeStatus(String status) async {
    final provider = context.read<OrderProvider>();
    final label = statusLabel(status, _order.deliveryType);
    final ok = await confirmDialog(context,
        title: 'Ubah status?', message: 'Ubah status menjadi "$label"?', confirmText: 'Ubah');
    if (!ok || !mounted) return;
    await _apply(() => provider.updateStatus(_order.id, status));
  }

  Future<void> _togglePayment() async {
    final provider = context.read<OrderProvider>();
    final target = _order.isPaid ? 'belum_dibayar' : 'sudah_dibayar';
    await _apply(() => provider.updatePayment(_order.id, target));
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(label, style: const TextStyle(color: AppColors.muted)),
            ),
            Expanded(child: Text(value)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final o = _order;
    final next = nextStatuses(o.status);

    return Scaffold(
      appBar: AppBar(title: Text(o.orderNumber)),
      body: CenteredBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                StatusChip(status: o.status, deliveryType: o.deliveryType),
                const Spacer(),
                Text(formatDateTime(o.createdAt),
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Produk', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...o.items.map(
              (i) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: ProductImage(
                      url: i.imageUrl,
                      width: 48,
                      height: 48,
                      borderRadius: BorderRadius.circular(8)),
                  title: Text(i.productName),
                  subtitle: Text('${i.quantity} x ${formatRupiah(i.price)}'),
                  trailing: Text(formatRupiah(i.subtotal),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(formatRupiah(o.totalPrice),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: AppColors.primary)),
                ],
              ),
            ),
            const Divider(),
            if (widget.adminMode) _row('Pemesan', o.customerName),
            _row('Penerima', o.recipientName),
            _row('Telepon', o.recipientPhone),
            _row('Pengambilan', deliveryTypeLabel(o.deliveryType)),
            if (o.deliveryType == 'delivery') _row('Alamat', o.address ?? '-'),
            _row('Kartu ucapan', o.greetingMessage ?? '-'),
            _row('Pembayaran', paymentMethodLabel(o.paymentMethod)),
            _row('Status bayar', paymentStatusLabel(o.paymentStatus)),
            const SizedBox(height: 16),
            if (widget.adminMode && o.status != 'dibatalkan') ...[
              OutlinedButton.icon(
                onPressed: _busy ? null : _togglePayment,
                icon: Icon(o.isPaid ? Icons.money_off : Icons.payments_outlined),
                label: Text(o.isPaid ? 'Tandai Belum Dibayar' : 'Tandai Sudah Dibayar'),
              ),
              const SizedBox(height: 8),
            ],
            if (widget.adminMode && next.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: next
                    .map(
                      (s) => FilledButton(
                        onPressed: _busy ? null : () => _changeStatus(s),
                        style: s == 'dibatalkan'
                            ? FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFB23A48))
                            : null,
                        child: Text(s == 'dibatalkan'
                            ? 'Batalkan Pesanan'
                            : 'Ubah ke ${statusLabel(s, o.deliveryType)}'),
                      ),
                    )
                    .toList(),
              ),
            if (!widget.adminMode && o.status == 'menunggu')
              FilledButton.icon(
                onPressed: _busy ? null : _cancel,
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB23A48)),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Batalkan Pesanan'),
              ),
          ],
        ),
      ),
    );
  }
}
