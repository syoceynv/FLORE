import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../services/api_client.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _service = OrderService();

  List<OrderModel> myOrders = [];
  List<OrderModel> allOrders = [];
  DashboardStats stats = const DashboardStats();
  bool loading = false;
  String? error;
  String? adminStatusFilter;

  Future<void> loadMyOrders() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      myOrders = await _service.myOrders();
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadAllOrders() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      allOrders = await _service.allOrders(status: adminStatusFilter);
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> setAdminFilter(String? status) {
    adminStatusFilter = status;
    return loadAllOrders();
  }

  Future<void> loadStats() async {
    error = null;
    try {
      stats = await _service.stats();
    } on ApiException catch (e) {
      error = e.message;
    }
    notifyListeners();
  }

  /// Mengembalikan (pesanan, pesanError). Salah satunya null.
  Future<({OrderModel? order, String? error})> createOrder({
    required String recipientName,
    required String recipientPhone,
    required String deliveryType,
    String? address,
    String? greetingMessage,
    required String paymentMethod,
    required List<Map<String, int>> items,
  }) async {
    try {
      final order = await _service.create(
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        deliveryType: deliveryType,
        address: address,
        greetingMessage: greetingMessage,
        paymentMethod: paymentMethod,
        items: items,
      );
      myOrders = [order, ...myOrders];
      notifyListeners();
      return (order: order, error: null);
    } on ApiException catch (e) {
      return (order: null, error: e.message);
    }
  }

  Future<OrderModel?> fetchDetail(int id) async {
    try {
      return await _service.detail(id);
    } on ApiException {
      return null;
    }
  }

  void _replace(OrderModel updated) {
    myOrders = myOrders.map((o) => o.id == updated.id ? updated : o).toList();
    allOrders = allOrders.map((o) => o.id == updated.id ? updated : o).toList();
    notifyListeners();
  }

  Future<({OrderModel? order, String? error})> cancel(int id) async {
    try {
      final o = await _service.cancel(id);
      _replace(o);
      return (order: o, error: null);
    } on ApiException catch (e) {
      return (order: null, error: e.message);
    }
  }

  Future<({OrderModel? order, String? error})> updateStatus(
      int id, String status) async {
    try {
      final o = await _service.updateStatus(id, status);
      _replace(o);
      return (order: o, error: null);
    } on ApiException catch (e) {
      return (order: null, error: e.message);
    }
  }

  Future<({OrderModel? order, String? error})> updatePayment(
      int id, String paymentStatus) async {
    try {
      final o = await _service.updatePayment(id, paymentStatus);
      _replace(o);
      return (order: o, error: null);
    } on ApiException catch (e) {
      return (order: null, error: e.message);
    }
  }

  void reset() {
    myOrders = [];
    allOrders = [];
    stats = const DashboardStats();
    adminStatusFilter = null;
    error = null;
    notifyListeners();
  }
}
