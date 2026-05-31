// lib/providers/order_provider.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/app_models.dart';

class OrderProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<Order> _orders = [];
  List<Order> _ownerOrders = [];
  bool _loading = false;

  List<Order> get orders => _orders;
  List<Order> get ownerOrders => _ownerOrders;
  bool get loading => _loading;

  Future<String?> placeOrder({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required String paymentId,
    required String deliveryAddress,
    String? notes,
  }) async {
    try {
      final order = Order(
        id: const Uuid().v4(),
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        items: items,
        totalAmount: totalAmount,
        status: 'pending',
        paymentStatus: 'paid',
        paymentId: paymentId,
        deliveryAddress: deliveryAddress,
        notes: notes,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _supabase.from('orders').insert(order.toMap());
      _orders.insert(0, order);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> fetchMyOrders(String customerId) async {
    _loading = true;
    notifyListeners();
    try {
      final data = await _supabase
          .from('orders')
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);
      _orders = (data as List).map((e) => Order.fromMap(e)).toList();
    } catch (e) {
      debugPrint('Error fetching orders: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllOrders() async {
    _loading = true;
    notifyListeners();
    try {
      final data = await _supabase
          .from('orders')
          .select()
          .order('created_at', ascending: false);
      _ownerOrders = (data as List).map((e) => Order.fromMap(e)).toList();
    } catch (e) {
      debugPrint('Error fetching all orders: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> updateOrderStatus(String orderId, String status) async {
    try {
      await _supabase.from('orders').update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', orderId);

      final idx = _ownerOrders.indexWhere((o) => o.id == orderId);
      if (idx >= 0) {
        _ownerOrders[idx] = Order.fromMap({
          ..._ownerOrders[idx].toMap(),
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        });
        notifyListeners();
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
