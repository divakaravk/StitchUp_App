import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/supabase_service.dart';
import '../../domain/models/order.dart';
import '../../core/utils/logger.dart';
import 'supabase_provider.dart';

final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getOrders();
});

final customerOrdersProvider =
    FutureProvider.family<List<Order>, String>((ref, customerId) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getOrders(customerId: customerId);
});

final orderProvider = FutureProvider.family<Order?, String>((ref, id) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getOrder(id);
});

final orderListNotifierProvider =
    StateNotifierProvider<OrderListNotifier, AsyncValue<List<Order>>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return OrderListNotifier(service, ref);
});

class OrderListNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  final SupabaseService _service;
  final Ref _ref;

  OrderListNotifier(this._service, this._ref) : super(const AsyncValue.loading()) {
    loadOrders();
  }

  Future<void> loadOrders({String? customerId}) async {
    state = const AsyncValue.loading();
    try {
      final orders = await _service.getOrders(customerId: customerId);
      state = AsyncValue.data(orders);
    } catch (e, stack) {
      AppLogger.e('Failed to load orders', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createOrder(Order order) async {
    try {
      await _service.createOrder(order);
      await loadOrders();
      _ref.invalidate(ordersProvider);
      if (order.customerId != null) {
        _ref.invalidate(customerOrdersProvider(order.customerId));
      }
    } catch (e, stack) {
      AppLogger.e('Failed to create order', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateOrder(Order order) async {
    try {
      await _service.updateOrder(order);
      await loadOrders();
      _ref.invalidate(ordersProvider);
      _ref.invalidate(orderProvider(order.id));
      if (order.customerId != null) {
        _ref.invalidate(customerOrdersProvider(order.customerId));
      }
    } catch (e, stack) {
      AppLogger.e('Failed to update order', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteOrder(String id) async {
    try {
      await _service.deleteOrder(id);
      await loadOrders();
      _ref.invalidate(ordersProvider);
      _ref.invalidate(orderProvider(id));
    } catch (e, stack) {
      AppLogger.e('Failed to delete order', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }
}

