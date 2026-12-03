import 'package:flutter/material.dart';

const List<String> orderStatuses = [
  'menunggu',
  'diproses',
  'dikirim',
  'selesai',
  'dibatalkan',
];

/// 'dikirim' ditampilkan "Siap Diambil" untuk pesanan pickup.
String statusLabel(String status, String deliveryType) {
  switch (status) {
    case 'menunggu':
      return 'Menunggu';
    case 'diproses':
      return 'Diproses';
    case 'dikirim':
      return deliveryType == 'pickup' ? 'Siap Diambil' : 'Dikirim';
    case 'selesai':
      return 'Selesai';
    case 'dibatalkan':
      return 'Dibatalkan';
    default:
      return status;
  }
}

Color statusColor(String status) {
  switch (status) {
    case 'menunggu':
      return const Color(0xFFE09F3E);
    case 'diproses':
      return const Color(0xFF3E7CB1);
    case 'dikirim':
      return const Color(0xFF8E5BB5);
    case 'selesai':
      return const Color(0xFF3F8F5A);
    case 'dibatalkan':
      return const Color(0xFFB23A48);
    default:
      return Colors.grey;
  }
}

/// Status berikutnya yang boleh dipilih admin (sesuai aturan backend).
List<String> nextStatuses(String status) {
  switch (status) {
    case 'menunggu':
      return ['diproses', 'dibatalkan'];
    case 'diproses':
      return ['dikirim', 'dibatalkan'];
    case 'dikirim':
      return ['selesai'];
    default:
      return [];
  }
}

String paymentMethodLabel(String m) {
  switch (m) {
    case 'transfer_bank':
      return 'Transfer Bank';
    case 'e_wallet':
      return 'E-Wallet';
    case 'qris':
      return 'QRIS';
    default:
      return m;
  }
}

String paymentStatusLabel(String s) =>
    s == 'sudah_dibayar' ? 'Sudah Dibayar' : 'Belum Dibayar';

String deliveryTypeLabel(String t) => t == 'pickup' ? 'Ambil di Toko' : 'Diantar';
