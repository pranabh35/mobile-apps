import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final qty = state.qtyOf(product.id);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Medicine details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: ProductIconBox(product: product, size: 120)),
          const SizedBox(height: 16),
          Text(product.name,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${product.brand}  •  ${product.packSize}',
              style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 12),
          PriceRow(product: product),
          const SizedBox(height: 2),
          const Text('Inclusive of all taxes',
              style: TextStyle(fontSize: 11, color: Colors.grey)),
          if (product.needsPrescription) ...[
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerLeft, child: RxBadge()),
          ],
          const Divider(height: 32),
          Text('About this product', style: text.titleMedium),
          const SizedBox(height: 6),
          Text(product.description),
          const SizedBox(height: 16),
          Card(
            color: Colors.amber.shade50,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sample information for this prototype. Always read the label and ask a doctor or pharmacist before using any medicine.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: qty == 0
              ? FilledButton.icon(
                  onPressed: () => state.add(product),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add to cart'),
                )
              : Row(
                  children: [
                    QtyStepper(
                      qty: qty,
                      onMinus: () => state.decrement(product),
                      onPlus: () => state.add(product),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          state.setTab(1);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Go to cart'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
