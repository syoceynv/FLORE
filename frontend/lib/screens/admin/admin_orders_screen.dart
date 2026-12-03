import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/order_provider.dart';
import '../../utils/format.dart';
import '../../utils/labels.dart';
import '../../widgets/app_widgets.dart';
import '../shared/order_detail_screen.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();

    Widget list;
    if (provider.loading && provider.allOrders.isEmpty) {
      list = const LoadingView();
    } else if (provider.error != null && provider.allOrders.isEmpty) {
      list = ErrorView(message: provider.error!, onRetry: provider.loadAllOrders);
    } else {
      list = RefreshIndicator(
        onRefresh: () async {
          await provider.loadAllOrders();
          await provider.loadStats();
        },
        child: provider.allOrders.isEmpty
            ? ListView(children: const [
                SizedBox(height: 120),
                EmptyView(icon: Icons.receipt_long_outlined, message: 'Tidak ada pesanan'),
              ])
            : CenteredBody(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.allOrders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final o = provider.allOrders[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => OrderDetailScreen(order: o, adminMode: true)),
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
                            const SizedBox(height: 4),
                            Text('${o.customerName} → ${o.recipientName}',
                                style: const TextStyle(color: AppColors.muted)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(o.isPaid ? Icons.check_circle : Icons.schedule,
                                    size: 16,
                                    color: o.isPaid ? AppColors.sage : AppColors.muted),
                                const SizedBox(width: 4),
                                Text(paymentStatusLabel(o.paymentStatus),
                                    style: const TextStyle(fontSize: 12)),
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

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: const Text('Semua'),
                    selected: provider.adminStatusFilter == null,
                    onSelected: (_) => provider.setAdminFilter(null),
                  ),
                ),
                ...orderStatuses.map(
                  (s) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(statusLabel(s, 'delivery')),
                      selected: provider.adminStatusFilter == s,
                      onSelected: (_) => provider.setAdminFilter(s),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: list),
        ],
      ),
    );
  }
}
