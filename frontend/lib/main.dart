import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/order_provider.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/customer_shell.dart';
import 'services/api_client.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const FloreApp());
}

class FloreApp extends StatefulWidget {
  const FloreApp({super.key});

  @override
  State<FloreApp> createState() => _FloreAppState();
}

class _FloreAppState extends State<FloreApp> {
  late final AuthProvider _auth;
  late final CatalogProvider _catalog;
  late final CartProvider _cart;
  late final OrderProvider _orders;

  @override
  void initState() {
    super.initState();
    _auth = AuthProvider();
    _catalog = CatalogProvider();
    _cart = CartProvider();
    _orders = OrderProvider();

    // Token kedaluwarsa / tidak valid -> bersihkan data & kembali ke login.
    ApiClient.instance.onUnauthorized = () async {
      if (_auth.status != AuthStatus.authenticated) return;
      await _auth.logout();
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    };

    // Kosongkan data sesi saat logout agar tidak bocor ke akun berikutnya.
    _auth.addListener(() {
      if (_auth.status == AuthStatus.unauthenticated) {
        _cart.clear();
        _catalog.reset();
        _orders.reset();
      }
    });

    _auth.init();
  }

  @override
  void dispose() {
    _auth.dispose();
    _catalog.dispose();
    _cart.dispose();
    _orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _auth),
        ChangeNotifierProvider<CatalogProvider>.value(value: _catalog),
        ChangeNotifierProvider<CartProvider>.value(value: _cart),
        ChangeNotifierProvider<OrderProvider>.value(value: _orders),
      ],
      child: MaterialApp(
        title: 'FLORE',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: buildAppTheme(),
        home: const AuthGate(),
      ),
    );
  }
}

/// Menentukan halaman awal berdasarkan status login & role.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    switch (auth.status) {
      case AuthStatus.unknown:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        );
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        return auth.isAdmin ? const AdminShell() : const CustomerShell();
    }
  }
}
