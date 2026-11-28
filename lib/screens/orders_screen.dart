import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final orders = state.orders;

    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: orders.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text('No orders yet'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, i) {
                final o = orders[i];
                return Card(
                  child: ListTile(
                    title: Text('${o.id}  •  ${money(o.total)}'),
                    subtitle: Text(
                        '${formatDate(o.placedAt)}\n${o.itemCount} item(s)  •  ${o.statusText}'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => OrderDetailScreen(order: o)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class OrderDetailScreen extends StatelessWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Order status', style: text.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < Order.statuses.length; i++)
            _TimelineRow(
              label: Order.statuses[i],
              done: i <= order.statusIndex,
              isLast: i == Order.statuses.length - 1,
              color: cs.primary,
            ),
          if (order.statusIndex < Order.statuses.length - 1)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: OutlinedButton.icon(
                onPressed: () => state.advanceStatus(order),
                icon: const Icon(Icons.fast_forward),
                label: const Text('Demo: move to next status'),
              ),
            ),
          const Divider(height: 32),
          Text('Items', style: text.titleMedium),
          const SizedBox(height: 6),
          ...order.lines.map(
            (l) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('${l.name} × ${l.qty}')),
                  Text(money(l.lineTotal)),
                ],
              ),
            ),
          ),
          const Divider(height: 32),
          BillSummary(
            subtotal: order.subtotal,
            deliveryFee: order.deliveryFee,
            total: order.total,
            savings: order.savings,
          ),
          const Divider(height: 32),
          Text('Delivery details', style: text.titleMedium),
          const SizedBox(height: 6),
          Text('${order.customerName}  •  +91 ${order.phone}'),
          Text(order.address),
          const SizedBox(height: 6),
          Text('Payment: ${order.paymentMethod}'),
          Text('Placed on: ${formatDate(order.placedAt)}'),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final String label;
  final bool done;
  final bool isLast;
  final Color color;
  const _TimelineRow({
    required this.label,
    required this.done,
    required this.isLast,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: done ? color : Colors.grey,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 26,
                color: done ? color : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: done ? FontWeight.w600 : FontWeight.normal,
              color: done ? null : Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }
}
