import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/report_providers.dart';

class TrendsTab extends ConsumerStatefulWidget {
  const TrendsTab({super.key});

  @override
  ConsumerState<TrendsTab> createState() => _TrendsTabState();
}

class _TrendsTabState extends ConsumerState<TrendsTab> {
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final customerDeliverySummaryAsync = ref.watch(customerDeliverySummaryProvider);
    final theme = Theme.of(context);

    return Column(
      children: [
        // Year Selector
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Year',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                        value: DateTime.now().year - 1,
                        label: Text('${DateTime.now().year - 1}'),
                      ),
                      ButtonSegment(
                        value: DateTime.now().year,
                        label: Text('${DateTime.now().year}'),
                      ),
                    ],
                    selected: {_selectedYear},
                    onSelectionChanged: (Set<int> newSelection) {
                      setState(() {
                        _selectedYear = newSelection.first;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        
        // Content
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(customerDeliverySummaryProvider);
            },
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // Info Card
                Card(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Showing delivery trends for $_selectedYear',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Delivery Summary
                Text(
                  'Upcoming Deliveries',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                customerDeliverySummaryAsync.when(
                  data: (deliveries) {
                    if (deliveries.isEmpty) {
                      return _buildEmptyState(context);
                    }
                    
                    // Filter by selected year
                    final filteredDeliveries = deliveries.where((delivery) {
                      final deliveryDate = delivery['delivery_date'];
                      if (deliveryDate == null) return false;
                      try {
                        final date = DateTime.parse(deliveryDate.toString());
                        return date.year == _selectedYear;
                      } catch (e) {
                        return false;
                      }
                    }).toList();
                    
                    if (filteredDeliveries.isEmpty) {
                      return _buildEmptyState(context, year: _selectedYear);
                    }
                    
                    return Column(
                      children: filteredDeliveries.map((delivery) {
                        return _DeliveryCard(delivery: delivery);
                      }).toList(),
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: $error'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, {int? year}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.trending_up,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              year != null 
                  ? 'No deliveries in $year'
                  : 'No delivery trends',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              year != null
                  ? 'Try selecting a different year'
                  : 'Delivery trends will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  final Map<String, dynamic> delivery;

  const _DeliveryCard({required this.delivery});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customerName = delivery['name'] ?? 'Unknown';
    final deliveryDate = delivery['delivery_date'];
    final ordersCount = delivery['orders_count'] ?? 0;
    final deliveredCount = delivery['delivered_count'] ?? 0;

    // Parse date
    DateTime? date;
    try {
      date = DateTime.parse(deliveryDate.toString());
    } catch (e) {
      date = null;
    }

    // Determine if date is past, today, or future
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final deliveryDay = date != null 
        ? DateTime(date.year, date.month, date.day)
        : null;
    
    Color statusColor = Colors.blue;
    String statusText = 'Upcoming';
    IconData statusIcon = Icons.schedule;
    
    if (deliveryDay != null) {
      if (deliveryDay.isBefore(today)) {
        statusColor = Colors.grey;
        statusText = 'Past';
        statusIcon = Icons.history;
      } else if (deliveryDay.isAtSameMomentAs(today)) {
        statusColor = Colors.orange;
        statusText = 'Today';
        statusIcon = Icons.today;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    customerName[0].toUpperCase(),
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (date != null)
                        Text(
                          DateFormat('EEEE, MMM dd, yyyy').format(date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 16, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Stats
            Row(
              children: [
                Expanded(
                  child: _buildStatChip(
                    context,
                    'Total Orders',
                    ordersCount.toString(),
                    Colors.blue,
                    Icons.shopping_bag,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatChip(
                    context,
                    'Delivered',
                    deliveredCount.toString(),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(BuildContext context, String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
