import 'package:flutter_test/flutter_test.dart';

import 'package:flore/models/order_model.dart';
import 'package:flore/models/product_model.dart';
import 'package:flore/providers/cart_provider.dart';
import 'package:flore/utils/format.dart';
import 'package:flore/utils/labels.dart';

ProductModel _product(int id, double price) => ProductModel(
      id: id,
      categoryId: 1,
      categoryName: 'Fresh',
      name: 'Produk $id',
      description: '',
      price: price,
    );

void main() {
  group('CartProvider', () {
    test('menambah, menggabungkan item sama, dan menghitung total', () {
      final cart = CartProvider();
      cart.add(_product(1, 100000));
      cart.add(_product(1, 100000), quantity: 2);
      cart.add(_product(2, 50000));
      expect(cart.items.length, 2);
      expect(cart.totalQuantity, 4);
      expect(cart.totalPrice, 350000);
    });

    test('quantity 0 menghapus item, batas maksimum dijaga', () {
      final cart = CartProvider();
      cart.add(_product(1, 1000));
      cart.setQuantity(1, 500);
      expect(cart.items.first.quantity, CartProvider.maxQty);
      cart.setQuantity(1, 0);
      expect(cart.isEmpty, isTrue);
    });
  });

  group('Parsing & label', () {
    test('asDouble / asInt toleran terhadap string', () {
      expect(asDouble('285000.00'), 285000);
      expect(asInt('12'), 12);
      expect(asInt(null), 0);
    });

    test('status dikirim berlabel Siap Diambil untuk pickup', () {
      expect(statusLabel('dikirim', 'pickup'), 'Siap Diambil');
      expect(statusLabel('dikirim', 'delivery'), 'Dikirim');
    });

    test('alur status admin sesuai backend', () {
      expect(nextStatuses('menunggu'), ['diproses', 'dibatalkan']);
      expect(nextStatuses('selesai'), isEmpty);
    });

    test('OrderModel.fromJson membaca item', () {
      final o = OrderModel.fromJson({
        'id': 1,
        'order_number': 'FLR-20261120-0001',
        'delivery_type': 'pickup',
        'payment_method': 'qris',
        'total_price': '285000.00',
        'status': 'dikirim',
        'items': [
          {'product_id': 1, 'product_name': 'Rose', 'price': 285000, 'quantity': 1, 'subtotal': 285000}
        ],
      });
      expect(o.totalPrice, 285000);
      expect(o.items.single.productName, 'Rose');
      expect(o.statusText, 'Siap Diambil');
    });
  });
}
