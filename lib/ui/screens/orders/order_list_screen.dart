import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../core/providers/order_providers.dart';
import '../../../core/providers/payment_providers.dart';
import '../../../core/providers/customer_providers.dart';
import '../../../core/utils/error_messages.dart';
import '../../../domain/models/order.dart';
import '../../../domain/models/payment.dart';
import 'add_order_screen.dart';

class OrderListScreen extends ConsumerWidget {
  final String? customerId;

  const OrderListScreen({super.key, this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const _OrdersAppBar(),
      body: _OrderListBody(
        customerId: customerId,
        onUpdateOrder: (order) => _showUpdateOrderDialog(context, ref, order),
      ),
      floatingActionButton: customerId != null
          ? _AddOrderFAB(customerId: customerId!)
          : null,
    );
  }

  void _showUpdateOrderDialog(BuildContext context, WidgetRef ref, Order order) {
    showDialog(
      context: context,
      builder: (context) => _UpdateOrderDialog(
        order: order,
        onUpdate: (updatedOrder) async {
          try {
            await ref.read(orderListNotifierProvider.notifier).updateOrder(updatedOrder);
            // Invalidate providers to refresh the UI
            ref.invalidate(ordersProvider);
            ref.invalidate(orderProvider(order.id));
            ref.invalidate(orderPaymentsProvider(order.id));
            ref.invalidate(customerOrdersProvider(order.customerId));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Order updated successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } catch (e, stackTrace) {
            final message = ErrorMessages.handleAndLog(
              e,
              stackTrace: stackTrace,
              context: 'Update order',
            );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: Colors.red,
                ),
              );
            }
            rethrow; // Re-throw to let the dialog handle it
          }
        },
      ),
    );
  }
}

class _AnimatedOrderCard extends StatefulWidget {
  final int index;
  final Order order;
  final VoidCallback onUpdate;

  const _AnimatedOrderCard({
    super.key,
    required this.index,
    required this.order,
    required this.onUpdate,
  });

  @override
  State<_AnimatedOrderCard> createState() => _AnimatedOrderCardState();
}

class _AnimatedOrderCardState extends State<_AnimatedOrderCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 600 + (widget.index * 100)),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: _OrderCard(
          order: widget.order,
          onUpdate: widget.onUpdate,
        ),
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final Order order;
  final VoidCallback onUpdate;

  const _OrderCard({
    required this.order,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerProvider(order.customerId));
    final paymentsAsync = ref.watch(orderPaymentsProvider(order.id));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF667eea).withOpacity(0.9),
            const Color(0xFF764ba2).withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Slidable(
          endActionPane: ActionPane(
            motion: const StretchMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => onUpdate(),
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                icon: Icons.edit,
                label: 'Update',
                borderRadius: BorderRadius.circular(16),
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shopping_bag,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              title: customerAsync.when(
                data: (customer) => Text(
                  customer?.name ?? 'Customer #${order.customerId.substring(0, 8)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF2D3748),
                  ),
                ),
                loading: () => const Text('Loading...'),
                error: (_, __) => Text('Customer #${order.customerId.substring(0, 8)}'),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  if (order.orderDate != null)
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          order.orderDate!.toLocal().toString().split(' ')[0],
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: order.status == OrderStatus.completed
                                ? [const Color(0xFF4CAF50), const Color(0xFF45a049)]
                                : [const Color(0xFFFF9800), const Color(0xFFfb8c00)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          order.status.value,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      paymentsAsync.when(
                        data: (payments) {
                          if (payments.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'No Payment',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }
                          final totalAmount = payments.fold<double>(
                            0,
                            (sum, payment) => sum + payment.amount,
                          );
                          final receivedAmount = payments
                              .where((p) => p.isReceived)
                              .fold<double>(0, (sum, payment) => sum + payment.amount);
                          final isFullyPaid = receivedAmount >= totalAmount;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isFullyPaid
                                        ? [const Color(0xFF4CAF50), const Color(0xFF45a049)]
                                        : [const Color(0xFFFF9800), const Color(0xFFfb8c00)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '₹${totalAmount.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 3),
                              Icon(
                                isFullyPaid ? Icons.check_circle : Icons.pending,
                                size: 14,
                                color: isFullyPaid
                                    ? const Color(0xFF4CAF50)
                                    : const Color(0xFFFF9800),
                              ),
                            ],
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF667eea).withOpacity(0.2),
                      const Color(0xFF764ba2).withOpacity(0.2),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF667eea),
                ),
              ),
              onTap: () {
                // Navigate to order details
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdateOrderDialog extends ConsumerStatefulWidget {
  final Order order;
  final Function(Order) onUpdate;

  const _UpdateOrderDialog({
    required this.order,
    required this.onUpdate,
  });

  @override
  ConsumerState<_UpdateOrderDialog> createState() => _UpdateOrderDialogState();
}

class _UpdateOrderDialogState extends ConsumerState<_UpdateOrderDialog> {
  late OrderStatus _status;
  DateTime? _deliveryDate;
  bool _isLoading = false;
  Map<String, bool> _paymentReceivedStatus = {};

  @override
  void initState() {
    super.initState();
    _status = widget.order.status;
    _deliveryDate = widget.order.deliveryDate;
  }

  Future<void> _selectDeliveryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _deliveryDate = picked);
    }
  }

  Future<void> _update() async {
    setState(() => _isLoading = true);

    try {
      // Create updated order with new status and delivery date
      final updatedOrder = widget.order.copyWith(
        status: _status,
        deliveryDate: _deliveryDate,
      );
      
      // Verify the status was set correctly
      assert(updatedOrder.status == _status, 'Status mismatch in updated order');
      
      // Update payments if any were changed
      final paymentsAsync = ref.read(orderPaymentsProvider(widget.order.id));
      final payments = await paymentsAsync.when(
        data: (data) => Future.value(data),
        loading: () => Future.value(<Payment>[]),
        error: (_, __) => Future.value(<Payment>[]),
      );
      
      for (final payment in payments) {
        final newReceivedStatus = _paymentReceivedStatus[payment.id];
        if (newReceivedStatus != null && newReceivedStatus != payment.isReceived) {
          final updatedPayment = payment.copyWith(isReceived: newReceivedStatus);
          await ref.read(paymentListNotifierProvider.notifier).updatePayment(updatedPayment);
        }
      }
      
      // Update the order - this should update the status in the database
      await widget.onUpdate(updatedOrder);
      
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e, stackTrace) {
      final message = ErrorMessages.handleAndLog(
        e,
        stackTrace: stackTrace,
        context: 'Update order dialog',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentsAsync = ref.watch(orderPaymentsProvider(widget.order.id));

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with gradient
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.edit_note,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'Update Order',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Dropdown
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DropdownButtonFormField<OrderStatus>(
                        value: _status,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          labelStyle: const TextStyle(
                            color: Color(0xFF11998e),
                            fontWeight: FontWeight.w600,
                          ),
                          prefixIcon: const Icon(
                            Icons.assignment,
                            color: Color(0xFF11998e),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: OrderStatus.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(
                              status.value,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          );
                        }).toList(),
                        onChanged: _isLoading
                            ? null
                            : (value) {
                                if (value != null) {
                                  setState(() => _status = value);
                                }
                              },
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Delivery Date
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: _isLoading ? null : _selectDeliveryDate,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Delivery Date',
                            labelStyle: const TextStyle(
                              color: Color(0xFF11998e),
                              fontWeight: FontWeight.w600,
                            ),
                            prefixIcon: const Icon(
                              Icons.event,
                              color: Color(0xFF11998e),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          child: Text(
                            _deliveryDate != null
                                ? '${_deliveryDate!.day}/${_deliveryDate!.month}/${_deliveryDate!.year}'
                                : 'Select date (optional)',
                            style: TextStyle(
                              color: _deliveryDate != null ? Colors.black87 : Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Payments Section
                    paymentsAsync.when(
                      data: (payments) {
                        if (payments.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        
                        // Initialize payment received status map if not already done
                        if (_paymentReceivedStatus.isEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            setState(() {
                              for (final payment in payments) {
                                _paymentReceivedStatus[payment.id] = payment.isReceived;
                              }
                            });
                          });
                        }
                        
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.payment,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Payments',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2D3748),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...payments.map((payment) {
                              final isReceived = _paymentReceivedStatus[payment.id] ?? payment.isReceived;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isReceived
                                        ? [
                                            const Color(0xFF4CAF50).withOpacity(0.1),
                                            const Color(0xFF45a049).withOpacity(0.05),
                                          ]
                                        : [
                                            const Color(0xFFFF9800).withOpacity(0.1),
                                            const Color(0xFFfb8c00).withOpacity(0.05),
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isReceived
                                        ? const Color(0xFF4CAF50).withOpacity(0.3)
                                        : const Color(0xFFFF9800).withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  leading: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isReceived
                                            ? [const Color(0xFF4CAF50), const Color(0xFF45a049)]
                                            : [const Color(0xFFFF9800), const Color(0xFFfb8c00)],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      isReceived ? Icons.check_circle : Icons.pending,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  title: Text(
                                    '₹${payment.amount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${payment.paymentMode.value} - ${payment.paymentDate != null ? payment.paymentDate!.toLocal().toString().split(' ')[0] : 'No date'}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  trailing: Switch(
                                    value: isReceived,
                                    activeColor: const Color(0xFF4CAF50),
                                    onChanged: _isLoading
                                        ? null
                                        : (value) {
                                            setState(() {
                                              _paymentReceivedStatus[payment.id] = value;
                                            });
                                          },
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
            // Footer with Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF11998e).withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _update,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Update Order',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Optimized extracted widgets to prevent unnecessary rebuilds

class _OrdersAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _OrdersAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Orders'),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _OrderListBody extends ConsumerWidget {
  final String? customerId;
  final Function(Order) onUpdateOrder;

  const _OrderListBody({
    required this.customerId,
    required this.onUpdateOrder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = customerId != null
        ? ref.watch(customerOrdersProvider(customerId!))
        : ref.watch(ordersProvider);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF667eea).withValues(alpha: 0.05),
            const Color(0xFF764ba2).withValues(alpha: 0.05),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const _EmptyOrdersState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(customerId != null
                  ? customerOrdersProvider(customerId!)
                  : ordersProvider);
            },
            child: ListView.builder(
              itemCount: orders.length,
              padding: const EdgeInsets.all(12),
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final order = orders[index];
                return _AnimatedOrderCard(
                  key: ValueKey(order.id),
                  index: index,
                  order: order,
                  onUpdate: () => onUpdateOrder(order),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _OrderErrorState(error: error.toString()),
      ),
    );
  }
}

class _EmptyOrdersState extends StatelessWidget {
  const _EmptyOrdersState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF667eea).withValues(alpha: 0.2),
                  const Color(0xFF764ba2).withValues(alpha: 0.2),
                ],
              ),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: Color(0xFF667eea),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No orders yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF667eea),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first order to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }
}

class _OrderErrorState extends StatelessWidget {
  final String error;

  const _OrderErrorState({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error: $error',
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AddOrderFAB extends StatelessWidget {
  final String customerId;

  const _AddOrderFAB({required this.customerId});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withValues(alpha: 0.5),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddOrderScreen(customerId: customerId),
            ),
          );
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

