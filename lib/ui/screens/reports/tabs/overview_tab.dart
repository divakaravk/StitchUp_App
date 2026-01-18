import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/report_providers.dart';

class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderSummaryAsync = ref.watch(orderSummaryProvider);
    final paymentSummaryAsync = ref.watch(paymentSummaryProvider);
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(orderSummaryProvider);
        ref.invalidate(paymentSummaryProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Key Metrics',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Order Summary Cards
          orderSummaryAsync.when(
            data: (orderData) => paymentSummaryAsync.when(
              data: (paymentData) => Column(
                children: [
                  _buildMetricsGrid(context, orderData, paymentData),
                  const SizedBox(height: 24),
                  _buildOrdersBreakdown(context, orderData),
                  const SizedBox(height: 24),
                  _buildPaymentsBreakdown(context, paymentData),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorWidget(context, error),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => _buildErrorWidget(context, error),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, Map<String, dynamic> orderData, Map<String, dynamic> paymentData) {
    final totalOrders = orderData['total_orders'] ?? 0;
    final deliveredOrders = orderData['delivered_orders'] ?? 0;
    final inProgressOrders = orderData['in_progress_orders'] ?? 0;
    final totalReceived = _toDouble(paymentData['total_received']);
    final totalPending = _toDouble(paymentData['total_pending']);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _MetricCard(
          title: 'Total Orders',
          value: totalOrders.toString(),
          icon: Icons.shopping_bag,
          color: Colors.blue,
        ),
        _MetricCard(
          title: 'Delivered',
          value: deliveredOrders.toString(),
          icon: Icons.check_circle,
          color: Colors.green,
        ),
        _MetricCard(
          title: 'In Progress',
          value: inProgressOrders.toString(),
          icon: Icons.pending,
          color: Colors.orange,
        ),
        _MetricCard(
          title: 'Total Received',
          value: '₹${NumberFormat('#,##0').format(totalReceived)}',
          icon: Icons.currency_rupee,
          color: Colors.green.shade700,
        ),
        _MetricCard(
          title: 'Pending',
          value: '₹${NumberFormat('#,##0').format(totalPending)}',
          icon: Icons.pending_actions,
          color: Colors.red,
        ),
        _MetricCard(
          title: 'Collection Rate',
          value: '${_calculateCollectionRate(totalReceived, totalPending)}%',
          icon: Icons.analytics,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildOrdersBreakdown(BuildContext context, Map<String, dynamic> data) {
    final delivered = data['delivered_orders'] ?? 0;
    final inProgress = data['in_progress_orders'] ?? 0;
    final total = data['total_orders'] ?? 1;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Orders Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _ProgressBar(
              label: 'Delivered',
              value: delivered,
              total: total,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            _ProgressBar(
              label: 'In Progress',
              value: inProgress,
              total: total,
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentsBreakdown(BuildContext context, Map<String, dynamic> data) {
    final received = _toDouble(data['total_received']);
    final pending = _toDouble(data['total_pending']);
    final total = received + pending;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payments Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _ProgressBar(
              label: 'Received',
              value: received.toInt(),
              total: total.toInt(),
              color: Colors.green.shade700,
              isCurrency: true,
            ),
            const SizedBox(height: 12),
            _ProgressBar(
              label: 'Pending',
              value: pending.toInt(),
              total: total.toInt(),
              color: Colors.red,
              isCurrency: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error loading data: $error'),
        ],
      ),
    );
  }

  double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String _calculateCollectionRate(double received, double pending) {
    final total = received + pending;
    if (total == 0) return '0';
    return ((received / total) * 100).toStringAsFixed(1);
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final String label;
  final int value;
  final int total;
  final Color color;
  final bool isCurrency;

  const _ProgressBar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
    this.isCurrency = false,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (value / total) : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            Text(
              isCurrency 
                ? '₹${NumberFormat('#,##0').format(value)}' 
                : value.toString(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
