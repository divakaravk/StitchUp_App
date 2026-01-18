import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/report_filter.dart';

/// Centralized filter state shared across all report tabs
final reportFilterProvider = StateNotifierProvider<ReportFilterNotifier, ReportFilter>((ref) {
  return ReportFilterNotifier();
});

class ReportFilterNotifier extends StateNotifier<ReportFilter> {
  ReportFilterNotifier() : super(const ReportFilter()) {
    // Initialize with current month by default
    setQuickFilter(ReportQuickFilter.currentMonth);
  }

  void setQuickFilter(ReportQuickFilter quickFilter) {
    final dateRange = quickFilter.getDateRange();
    state = state.copyWith(
      quickFilter: quickFilter,
      startDate: dateRange?.start,
      endDate: dateRange?.end,
    );
  }

  void setCustomDateRange(DateTime? start, DateTime? end) {
    state = state.copyWith(
      quickFilter: ReportQuickFilter.custom,
      startDate: start,
      endDate: end,
    );
  }

  void setCustomerId(String? customerId) {
    state = state.copyWith(customerId: customerId);
  }

  void setPaymentMode(String? paymentMode) {
    state = state.copyWith(paymentMode: paymentMode);
  }

  void setOrderStatus(String? orderStatus) {
    state = state.copyWith(orderStatus: orderStatus);
  }

  void reset() {
    state = const ReportFilter();
    setQuickFilter(ReportQuickFilter.currentMonth);
  }
}
