import '../models/order_model.dart';
import 'api_client.dart';

class OrderService {
  final ApiClient _api = ApiClient.instance;

  Future<OrderModel> create({
    required String recipientName,
    required String recipientPhone,
    required String deliveryType,
    String? address,
    String? greetingMessage,
    required String paymentMethod,
    required List<Map<String, int>> items,
  }) =>
      _api.guard(() async {
        final res = await _api.dio.post('/orders', data: <String, dynamic>{
          'recipient_name': recipientName,
          'recipient_phone': recipientPhone,
          'delivery_type': deliveryType,
          'address': address ?? '',
          'greeting_message': greetingMessage ?? '',
          'payment_method': paymentMethod,
          'items': items,
        });
        return OrderModel.fromJson(unwrapMap(res));
      });

  Future<List<OrderModel>> myOrders() => _api.guard(() async {
        final res = await _api.dio.get('/orders/my');
        return unwrapList(res).map(OrderModel.fromJson).toList();
      });

  Future<List<OrderModel>> allOrders({String? status}) => _api.guard(() async {
        final res = await _api.dio.get('/orders',
            queryParameters: status == null ? null : <String, dynamic>{'status': status});
        return unwrapList(res).map(OrderModel.fromJson).toList();
      });

  Future<OrderModel> detail(int id) => _api.guard(() async {
        final res = await _api.dio.get('/orders/$id');
        return OrderModel.fromJson(unwrapMap(res));
      });

  Future<OrderModel> cancel(int id) => _api.guard(() async {
        final res = await _api.dio.patch('/orders/$id/cancel');
        return OrderModel.fromJson(unwrapMap(res));
      });

  Future<OrderModel> updateStatus(int id, String status) => _api.guard(() async {
        final res =
            await _api.dio.patch('/orders/$id/status', data: {'status': status});
        return OrderModel.fromJson(unwrapMap(res));
      });

  Future<OrderModel> updatePayment(int id, String paymentStatus) =>
      _api.guard(() async {
        final res = await _api.dio
            .patch('/orders/$id/payment', data: {'payment_status': paymentStatus});
        return OrderModel.fromJson(unwrapMap(res));
      });

  Future<DashboardStats> stats() => _api.guard(() async {
        final res = await _api.dio.get('/orders/stats');
        return DashboardStats.fromJson(unwrapMap(res));
      });
}
