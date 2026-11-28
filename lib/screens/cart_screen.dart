import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.cartItems;

    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('My cart')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_cart_outlined,
                  size: 72, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              const Text('Your cart is empty'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => state.setTab(0),
                child: const Text('Browse medicines'),
              ),
            ],
          ),
        ),
      );
    }

    final needRx = state.needsPrescription;
    final canProceed = !needRx || state.prescriptionAttached;
    final remainingForFree = AppState.freeDeliveryAbove - state.subtotal;

    return Scaffold(
      appBar: AppBar(title: const Text('My cart')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                ...items.map((i) => _CartTile(item: i)),
                if (needRx) const _PrescriptionCard(),
                if (remainingForFree > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Add ${money(remainingForFree)} more to get free delivery',
                      style: TextStyle(color: Colors.green.shade700),
                    ),
                  ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bill details',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        BillSummary(
                          subtotal: state.subtotal,
                          deliveryFee: state.deliveryFee,
                          total: state.total,
                          savings: state.savings,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Material(
            elevation: 8,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(money(state.total),
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          if (!canProceed)
                            Text('Upload prescription to continue',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.orange.shade900)),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: canProceed
                          ? () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const CheckoutScreen()),
                              )
                          : null,
                      child: const Text('Proceed to checkout'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = item.product;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ProductIconBox(product: p, size: 48),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${money(p.price)} each  •  ${p.packSize}',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  if (p.needsPrescription) ...[
                    const SizedBox(height: 4),
                    const RxBadge(),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                QtyStepper(
                  qty: item.qty,
                  onMinus: () => state.decrement(p),
                  onPlus: () => state.add(p),
                ),
                Text(money(item.lineTotal),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  const _PrescriptionCard();

  void _pick(BuildContext context, BuildContext sheetContext, AppState state,
      String source) {
    Navigator.of(sheetContext).pop();
    state.setPrescription(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Prototype: prescription added from $source'),
      ),
    );
  }

  void _showOptions(BuildContext context, AppState state) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => _pick(context, sheetContext, state, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => _pick(context, sheetContext, state, 'gallery'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final attached = state.prescriptionAttached;
    return Card(
      color: attached ? Colors.green.shade50 : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: attached
            ? Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700),
                  const SizedBox(width: 8),
                  const Expanded(
                      child: Text('Prescription added (pending pharmacist check)')),
                  TextButton(
                    onPressed: () => state.setPrescription(false),
                    child: const Text('Remove'),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Prescription needed',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text(
                      'Your cart has a prescription medicine. Please upload a clear photo of a valid doctor\'s prescription.',
                      style: TextStyle(fontSize: 13)),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => _showOptions(context, state),
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload prescription'),
                  ),
                ],
              ),
      ),
    );
  }
}
