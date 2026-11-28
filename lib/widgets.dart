import 'package:flutter/material.dart';
import 'app_state.dart';
import 'models.dart';
import 'screens/product_detail_screen.dart';

String money(double v) {
  final whole = v == v.roundToDouble();
  return '₹${v.toStringAsFixed(whole ? 0 : 2)}';
}

String formatDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final ampm = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute $ampm';
}

class ProductIconBox extends StatelessWidget {
  final Product product;
  final double size;
  const ProductIconBox({super.key, required this.product, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(product.icon, size: size * 0.5, color: cs.onPrimaryContainer),
    );
  }
}

class RxBadge extends StatelessWidget {
  const RxBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Text(
        'Rx  •  Prescription needed',
        style: TextStyle(fontSize: 11, color: Colors.orange.shade900),
      ),
    );
  }
}

class QtyStepper extends StatelessWidget {
  final int qty;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: onMinus,
        ),
        Text('$qty',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onPlus,
        ),
      ],
    );
  }
}

class PriceRow extends StatelessWidget {
  final Product product;
  const PriceRow({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(money(product.price),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(
          money(product.mrp),
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            decoration: TextDecoration.lineThrough,
          ),
        ),
        if (product.discountPercent > 0)
          Text('${product.discountPercent}% off',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final qty = state.qtyOf(product.id);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProductIconBox(product: product),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('${product.brand}  •  ${product.packSize}',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade700)),
                    const SizedBox(height: 6),
                    PriceRow(product: product),
                    if (product.needsPrescription) ...[
                      const SizedBox(height: 6),
                      const RxBadge(),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              qty == 0
                  ? FilledButton.tonal(
                      onPressed: () => state.add(product),
                      child: const Text('Add'),
                    )
                  : QtyStepper(
                      qty: qty,
                      onMinus: () => state.decrement(product),
                      onPlus: () => state.add(product),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class BillSummary extends StatelessWidget {
  final double subtotal;
  final double deliveryFee;
  final double total;
  final double savings;
  const BillSummary({
    super.key,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    this.savings = 0,
  });

  Widget _row(String left, String right,
      {bool bold = false, Color? color}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 16 : 14,
      color: color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(left, style: style), Text(right, style: style)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row('Item total', money(subtotal)),
        _row('Delivery fee', deliveryFee == 0 ? 'FREE' : money(deliveryFee),
            color: deliveryFee == 0 ? Colors.green.shade700 : null),
        if (savings > 0)
          _row('You saved on MRP', money(savings),
              color: Colors.green.shade700),
        const Divider(),
        _row('Total to pay', money(total), bold: true),
      ],
    );
  }
}
