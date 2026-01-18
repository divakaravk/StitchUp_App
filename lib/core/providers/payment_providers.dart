import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/supabase_service.dart';
import '../../domain/models/payment.dart';
import '../../core/utils/logger.dart';
import 'supabase_provider.dart';

final paymentsProvider = FutureProvider<List<Payment>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getPayments();
});

final orderPaymentsProvider =
    FutureProvider.family<List<Payment>, String>((ref, orderId) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getPayments(orderId: orderId);
});

final customerPaymentsProvider =
    FutureProvider.family<List<Payment>, String>((ref, customerId) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getPayments(customerId: customerId);
});

final paymentListNotifierProvider =
    StateNotifierProvider<PaymentListNotifier, AsyncValue<List<Payment>>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return PaymentListNotifier(service, ref);
});

class PaymentListNotifier extends StateNotifier<AsyncValue<List<Payment>>> {
  final SupabaseService _service;
  final Ref _ref;

  PaymentListNotifier(this._service, this._ref) : super(const AsyncValue.loading()) {
    loadPayments();
  }

  Future<void> loadPayments({String? orderId, String? customerId}) async {
    state = const AsyncValue.loading();
    try {
      final payments = await _service.getPayments(
        orderId: orderId,
        customerId: customerId,
      );
      state = AsyncValue.data(payments);
    } catch (e, stack) {
      AppLogger.e('Failed to load payments', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createPayment(Payment payment) async {
    try {
      await _service.createPayment(payment);
      await loadPayments();
      _ref.invalidate(paymentsProvider);
      if (payment.orderId != null) {
        _ref.invalidate(orderPaymentsProvider(payment.orderId!));
      }
      if (payment.customerId != null) {
        _ref.invalidate(customerPaymentsProvider(payment.customerId));
      }
    } catch (e, stack) {
      AppLogger.e('Failed to create payment', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updatePayment(Payment payment) async {
    try {
      await _service.updatePayment(payment);
      await loadPayments();
      _ref.invalidate(paymentsProvider);
      if (payment.orderId != null) {
        _ref.invalidate(orderPaymentsProvider(payment.orderId!));
      }
      if (payment.customerId != null) {
        _ref.invalidate(customerPaymentsProvider(payment.customerId));
      }
    } catch (e, stack) {
      AppLogger.e('Failed to update payment', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deletePayment(String id) async {
    try {
      await _service.deletePayment(id);
      await loadPayments();
      _ref.invalidate(paymentsProvider);
    } catch (e, stack) {
      AppLogger.e('Failed to delete payment', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }
}

