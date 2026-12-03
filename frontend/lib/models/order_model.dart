import '../utils/format.dart';
import '../utils/labels.dart';

class OrderItem {
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final double subtotal;
  final String? imageUrl;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: asInt(j['product_id']),
        productName: (j['product_name'] ?? '').toString(),
        price: asDouble(j['price']),
        quantity: asInt(j['quantity']),
        subtotal: asDouble(j['subtotal']),
        imageUrl: asNullableString(j['image_url']),
      );
}

class OrderModel {
  final int id;
  final String orderNumber;
  final String customerName;
  final String recipientName;
  final String recipientPhone;
  final String deliveryType;
  final String? address;
  final String? greetingMessage;
  final String paymentMethod;
  final String paymentStatus;
  final double totalPrice;
  final String status;
  final DateTime? createdAt;
  final List<OrderItem> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.recipientName,
    required this.recipientPhone,
    required this.deliveryType,
    this.address,
    this.greetingMessage,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.totalPrice,
    required this.status,
    this.createdAt,
    required this.items,
  });

  String get statusText => statusLabel(status, deliveryType);
  bool get isPaid => paymentStatus == 'sudah_dibayar';

  factory OrderModel.fromJson(Map<String, dynamic> j) {
    final rawItems = j['items'];
    return OrderModel(
      id: asInt(j['id']),
      orderNumber: (j['order_number'] ?? '').toString(),
      customerName: (j['customer_name'] ?? '').toString(),
      recipientName: (j['recipient_name'] ?? '').toString(),
      recipientPhone: (j['recipient_phone'] ?? '').toString(),
      deliveryType: (j['delivery_type'] ?? 'delivery').toString(),
      address: asNullableString(j['address']),
      greetingMessage: asNullableString(j['greeting_message']),
      paymentMethod: (j['payment_method'] ?? '').toString(),
      paymentStatus: (j['payment_status'] ?? 'belum_dibayar').toString(),
      totalPrice: asDouble(j['total_price']),
      status: (j['status'] ?? 'menunggu').toString(),
      createdAt: asDate(j['created_at']),
      items: rawItems is List
          ? rawItems
              .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
          : <OrderItem>[],
    );
  }
}

class DashboardStats {
  final int totalOrders;
  final int pendingOrders;
  final int processingOrders;
  final double revenue;
  final int totalProducts;
  final int totalCustomers;

  const DashboardStats({
    this.totalOrders = 0,
    this.pendingOrders = 0,
    this.processingOrders = 0,
    this.revenue = 0,
    this.totalProducts = 0,
    this.totalCustomers = 0,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        totalOrders: asInt(j['total_orders']),
        pendingOrders: asInt(j['pending_orders']),
        processingOrders: asInt(j['processing_orders']),
        revenue: asDouble(j['revenue']),
        totalProducts: asInt(j['total_products']),
        totalCustomers: asInt(j['total_customers']),
      );
}
