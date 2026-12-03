import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/format.dart';
import '../../widgets/app_widgets.dart';
import 'customers_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Widget _card(String label, String value, IconData icon, Color color,
      {VoidCallback? onTap}) {
    final content = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>();
    final auth = context.watch<AuthProvider>();
    final s = orders.stats;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: orders.loadStats,
        child: CenteredBody(
          maxWidth: 800,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Halo, ${auth.user?.name ?? 'Admin'}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Ringkasan toko FLORE',
                  style: TextStyle(color: AppColors.muted)),
              if (orders.error != null) ...[
                const SizedBox(height: 12),
                ErrorView(message: orders.error!, onRetry: orders.loadStats),
              ],
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _card('Total Pesanan', '${s.totalOrders}', Icons.receipt_long,
                      AppColors.primary),
                  _card('Menunggu', '${s.pendingOrders}', Icons.hourglass_top,
                      const Color(0xFFE09F3E)),
                  _card('Diproses', '${s.processingOrders}', Icons.inventory_2_outlined,
                      const Color(0xFF3E7CB1)),
                  _card('Pendapatan', formatRupiah(s.revenue), Icons.payments_outlined,
                      AppColors.sage),
                  _card('Produk', '${s.totalProducts}', Icons.local_florist,
                      AppColors.primary),
                  _card('Pelanggan', '${s.totalCustomers}', Icons.people_outline,
                      const Color(0xFF8E5BB5),
                      onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => const CustomersScreen()),
                          )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
