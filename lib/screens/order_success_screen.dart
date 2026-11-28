import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Order order;
  const OrderSuccessScreen({super.key, required this.order});

  void _goTo(BuildContext context, int tab) {
    AppScope.of(context).setTab(tab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order confirmed'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          Icon(Icons.check_circle, size: 88, color: Colors.green.shade600),
          const SizedBox(height: 12),
          Text('Order placed successfully!',
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Order ID: ${order.id}', textAlign: TextAlign.center),
          const SizedBox(height: 4),
          const Text(
            'Estimated delivery: within 2 to 3 hours (demo)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          if (order.prescriptionRequired) ...[
            const SizedBox(height: 12),
            Card(
              color: Colors.orange.shade50,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Your prescription will be checked by our pharmacist before the order is packed.',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Summary', style: text.titleMedium),
                  const SizedBox(height: 8),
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
                  const Divider(),
                  BillSummary(
                    subtotal: order.subtotal,
                    deliveryFee: order.deliveryFee,
                    total: order.total,
                    savings: order.savings,
                  ),
                  const SizedBox(height: 8),
                  Text('Paid via: ${order.paymentMethod}'),
                  Text('Deliver to: ${order.address}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _goTo(context, 2),
            child: const Text('Track my order'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _goTo(context, 0),
            child: const Text('Continue shopping'),
          ),
        ],
      ),
    );
  }
}
