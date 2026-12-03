import 'package:intl/intl.dart';

final NumberFormat _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String formatRupiah(num value) => _rupiah.format(value);

String formatDateTime(DateTime? d) {
  if (d == null) return '-';
  return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(d.toLocal());
}

/// Parser JSON yang toleran terhadap tipe (num / String / null).
int asInt(dynamic v) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt() ?? 0;
  return 0;
}

double asDouble(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

String? asNullableString(dynamic v) {
  if (v == null) return null;
  final s = v.toString();
  return s.isEmpty ? null : s;
}

DateTime? asDate(dynamic v) {
  if (v is String) return DateTime.tryParse(v);
  return null;
}
