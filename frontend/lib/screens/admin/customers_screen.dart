import 'package:flutter/material.dart';

import '../../config/theme.dart';
import '../../models/user_model.dart';
import '../../services/api_client.dart';
import '../../services/user_service.dart';
import '../../widgets/app_widgets.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final UserService _service = UserService();
  List<CustomerSummary> _customers = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _service.customers();
      if (!mounted) return;
      setState(() => _customers = result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const LoadingView();
    } else if (_error != null) {
      body = ErrorView(message: _error!, onRetry: _load);
    } else if (_customers.isEmpty) {
      body = const EmptyView(icon: Icons.people_outline, message: 'Belum ada pelanggan');
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: CenteredBody(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _customers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final c = _customers[i];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFF7E4E8),
                    child: Text(c.name.isEmpty ? '?' : c.name[0].toUpperCase()),
                  ),
                  title: Text(c.name),
                  subtitle: Text(c.email),
                  trailing: Text('${c.totalOrders} pesanan',
                      style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ),
              );
            },
          ),
        ),
      );
    }
    return Scaffold(appBar: AppBar(title: const Text('Pelanggan')), body: body);
  }
}
