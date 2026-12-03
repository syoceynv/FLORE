import '../utils/format.dart';

class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? photoUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: asInt(j['id']),
        name: (j['name'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        role: (j['role'] ?? 'customer').toString(),
        photoUrl: asNullableString(j['photo_url']),
      );
}

/// Pelanggan pada daftar admin (GET /api/users).
class CustomerSummary {
  final int id;
  final String name;
  final String email;
  final int totalOrders;

  const CustomerSummary({
    required this.id,
    required this.name,
    required this.email,
    required this.totalOrders,
  });

  factory CustomerSummary.fromJson(Map<String, dynamic> j) => CustomerSummary(
        id: asInt(j['id']),
        name: (j['name'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        totalOrders: asInt(j['total_orders']),
      );
}
