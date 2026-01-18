import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/report_filter_provider.dart';
import '../../../domain/models/report_filter.dart';

class ReportsFilterSection extends ConsumerWidget {
  const ReportsFilterSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(reportFilterProvider);
    final filterNotifier = ref.read(reportFilterProvider.notifier);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter Period',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          
          // Quick filters
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ReportQuickFilter.currentMonth,
              ReportQuickFilter.previousMonth,
              ReportQuickFilter.currentYear,
              ReportQuickFilter.previousYear,
              ReportQuickFilter.custom,
            ].map((quickFilter) {
              final isSelected = filter.quickFilter == quickFilter;
              return FilterChip(
                label: Text(quickFilter.label),
                selected: isSelected,
                onSelected: (_) {
                  if (quickFilter == ReportQuickFilter.custom) {
                    _showDateRangePicker(context, ref);
                  } else {
                    filterNotifier.setQuickFilter(quickFilter);
                  }
                },
                selectedColor: theme.colorScheme.primaryContainer,
                checkmarkColor: theme.colorScheme.onPrimaryContainer,
              );
            }).toList(),
          ),
          
          // Show selected date range
          if (filter.startDate != null && filter.endDate != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.date_range,
                    size: 16,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${DateFormat('MMM d, yyyy').format(filter.startDate!)} - ${DateFormat('MMM d, yyyy').format(filter.endDate!)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (filter.quickFilter == ReportQuickFilter.custom) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => filterNotifier.reset(),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showDateRangePicker(BuildContext context, WidgetRef ref) async {
    final filter = ref.read(reportFilterProvider);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: filter.startDate != null && filter.endDate != null
          ? DateTimeRange(start: filter.startDate!, end: filter.endDate!)
          : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );

    if (picked != null) {
      ref.read(reportFilterProvider.notifier).setCustomDateRange(
            picked.start,
            picked.end,
          );
    }
  }
}
