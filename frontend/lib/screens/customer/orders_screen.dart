import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/order_provider.dart';
import '../../utils/format.dart';
import '../../widgets/app_widgets.dart';
import '../shared/order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();

    Widget body;
    if (provider.loading && provider.myOrders.isEmpty) {
      body = const LoadingView();
    } else if (provider.error != null && provider.myOrders.isEmpty) {
      body = ErrorView(message: provider.error!, onRetry: provider.loadMyOrders);
    } else {
      body = RefreshIndicator(
        onRefresh: provider.loadMyOrders,
        child: provider.myOrders.isEmpty
            ? ListView(children: const [
                SizedBox(height: 120),
                EmptyView(icon: Icons.receipt_long_outlined, message: 'Belum ada pesanan'),
              ])
            : CenteredBody(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.myOrders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final o = provider.myOrders[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => OrderDetailScreen(order: o)),
                      ),
                      child: Ink(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(o.orderNumber,
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                                StatusChip(status: o.status, deliveryType: o.deliveryType),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              o.items.map((e) => '${e.quantity}x ${e.productName}').join(', '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.muted),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(formatDateTime(o.createdAt),
                                    style: const TextStyle(
                                        color: AppColors.muted, fontSize: 12)),
                                const Spacer(),
                                Text(formatRupiah(o.totalPrice),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      );
    }

    return Scaffold(appBar: AppBar(title: const Text('Pesanan Saya')), body: body);
  }
}
