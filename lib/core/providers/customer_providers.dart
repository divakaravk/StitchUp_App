import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/supabase_service.dart';
import '../../domain/models/customer.dart';
import '../../core/utils/logger.dart';
import 'supabase_provider.dart';

final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCustomers();
});

final customerProvider = FutureProvider.family<Customer?, String>((ref, id) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCustomer(id);
});

final customerListNotifierProvider =
    StateNotifierProvider<CustomerListNotifier, AsyncValue<List<Customer>>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return CustomerListNotifier(service, ref);
});

class CustomerListNotifier extends StateNotifier<AsyncValue<List<Customer>>> {
  final SupabaseService _service;
  final Ref _ref;

  CustomerListNotifier(this._service, this._ref) : super(const AsyncValue.loading()) {
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    state = const AsyncValue.loading();
    try {
      final customers = await _service.getCustomers();
      state = AsyncValue.data(customers);
    } catch (e, stack) {
      AppLogger.e('Failed to load customers', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createCustomer(Customer customer) async {
    try {
      await _service.createCustomer(customer);
      await loadCustomers();
      _ref.invalidate(customersProvider);
    } catch (e, stack) {
      AppLogger.e('Failed to create customer', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateCustomer(Customer customer) async {
    try {
      await _service.updateCustomer(customer);
      await loadCustomers();
      _ref.invalidate(customersProvider);
      _ref.invalidate(customerProvider(customer.id));
    } catch (e, stack) {
      AppLogger.e('Failed to update customer', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      await _service.deleteCustomer(id);
      await loadCustomers();
      _ref.invalidate(customersProvider);
      _ref.invalidate(customerProvider(id));
    } catch (e, stack) {
      AppLogger.e('Failed to delete customer', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }
}

