import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';

part 'report_filter.freezed.dart';
part 'report_filter.g.dart';

@freezed
class ReportFilter with _$ReportFilter {
  const factory ReportFilter({
    DateTime? startDate,
    DateTime? endDate,
    @Default(ReportQuickFilter.currentMonth) ReportQuickFilter quickFilter,
    String? customerId,
    String? paymentMode,
    String? orderStatus,
  }) = _ReportFilter;

  factory ReportFilter.fromJson(Map<String, dynamic> json) =>
      _$ReportFilterFromJson(json);
}

enum ReportQuickFilter {
  all,
  today,
  yesterday,
  last7Days,
  currentMonth,
  previousMonth,
  currentYear,
  previousYear,
  custom;
  
  String get label {
    switch (this) {
      case ReportQuickFilter.all:
        return 'All Time';
      case ReportQuickFilter.today:
        return 'Today';
      case ReportQuickFilter.yesterday:
        return 'Yesterday';
      case ReportQuickFilter.last7Days:
        return 'Last 7 Days';
      case ReportQuickFilter.currentMonth:
        return 'Current Month';
      case ReportQuickFilter.previousMonth:
        return 'Previous Month';
      case ReportQuickFilter.currentYear:
        return 'Current Year';
      case ReportQuickFilter.previousYear:
        return 'Previous Year';
      case ReportQuickFilter.custom:
        return 'Custom Range';
    }
  }
  
  DateTimeRange? getDateRange() {
    final now = DateTime.now();
    switch (this) {
      case ReportQuickFilter.all:
        return null;
      case ReportQuickFilter.today:
        return DateTimeRange(
          start: DateTime(now.year, now.month, now.day),
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
      case ReportQuickFilter.yesterday:
        final yesterday = now.subtract(const Duration(days: 1));
        return DateTimeRange(
          start: DateTime(yesterday.year, yesterday.month, yesterday.day),
          end: DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59),
        );
      case ReportQuickFilter.last7Days:
        return DateTimeRange(
          start: now.subtract(const Duration(days: 7)),
          end: now,
        );
      case ReportQuickFilter.currentMonth:
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
        );
      case ReportQuickFilter.previousMonth:
        final lastMonth = now.month == 1 
            ? DateTime(now.year - 1, 12) 
            : DateTime(now.year, now.month - 1);
        return DateTimeRange(
          start: DateTime(lastMonth.year, lastMonth.month, 1),
          end: DateTime(lastMonth.year, lastMonth.month + 1, 0, 23, 59, 59),
        );
      case ReportQuickFilter.currentYear:
        return DateTimeRange(
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, 12, 31, 23, 59, 59),
        );
      case ReportQuickFilter.previousYear:
        return DateTimeRange(
          start: DateTime(now.year - 1, 1, 1),
          end: DateTime(now.year - 1, 12, 31, 23, 59, 59),
        );
      case ReportQuickFilter.custom:
        return null;
    }
  }
}
