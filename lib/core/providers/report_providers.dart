import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/supabase_service.dart';
import 'supabase_provider.dart';

final orderSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getOrderSummary();
});

final paymentSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getPaymentSummary();
});

final customerReportProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCustomerReport();
});

final datePaymentReportProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getDatePaymentReport();
});

final customerDeliverySummaryProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCustomerDeliverySummary();
});

