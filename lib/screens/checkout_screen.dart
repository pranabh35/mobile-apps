import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0;
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _pincode = TextEditingController();
  String _payment = 'UPI';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _pincode.dispose();
    super.dispose();
  }

  void _next(AppState state) {
    if (_step == 0) {
      if (_formKey.currentState!.validate()) {
        setState(() => _step = 1);
      }
    } else if (_step == 1) {
      setState(() => _step = 2);
    } else {
      final order = state.placeOrder(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        address: '${_address.text.trim()}, PIN ${_pincode.text.trim()}',
        payment: _payment,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
      );
    }
  }

  Widget _payTile(String title, String subtitle, IconData icon) {
    final cs = Theme.of(context).colorScheme;
    final selected = _payment == title;
    return Card(
      color: selected ? cs.primaryContainer : null,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.circle_outlined,
          color: selected ? cs.primary : null,
        ),
        onTap: () => setState(() => _payment = title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Stepper(
        currentStep: _step,
        onStepTapped: (i) {
          if (i < _step) setState(() => _step = i);
        },
        onStepContinue: () => _next(state),
        onStepCancel: () {
          if (_step > 0) setState(() => _step--);
        },
        controlsBuilder: (context, details) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: [
              FilledButton(
                onPressed: details.onStepContinue,
                child: Text(_step == 2 ? 'Place order' : 'Continue'),
              ),
              if (_step > 0) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: details.onStepCancel,
                  child: const Text('Back'),
                ),
              ],
            ],
          ),
        ),
        steps: [
          // ---------- Step 1: address ----------
          Step(
            title: const Text('Delivery address'),
            isActive: _step >= 0,
            state: _step > 0 ? StepState.complete : StepState.indexed,
            content: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your name'
                        : null,
                  ),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Mobile number', prefixText: '+91 '),
                    validator: (v) =>
                        RegExp(r'^[6-9]\d{9}$').hasMatch((v ?? '').trim())
                            ? null
                            : 'Enter a valid 10-digit mobile number',
                  ),
                  TextFormField(
                    controller: _address,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'House no, street, area'),
                    validator: (v) => (v == null || v.trim().length < 6)
                        ? 'Please enter your full address'
                        : null,
                  ),
                  TextFormField(
                    controller: _pincode,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'PIN code'),
                    validator: (v) =>
                        RegExp(r'^\d{6}$').hasMatch((v ?? '').trim())
                            ? null
                            : 'Enter a valid 6-digit PIN code',
                  ),
                ],
              ),
            ),
          ),
          // ---------- Step 2: payment ----------
          Step(
            title: const Text('Payment method'),
            isActive: _step >= 1,
            state: _step > 1 ? StepState.complete : StepState.indexed,
            content: Column(
              children: [
                _payTile('UPI', 'Pay with any UPI app (demo)',
                    Icons.account_balance_wallet_outlined),
                _payTile('Card', 'Credit or debit card (demo)',
                    Icons.credit_card),
                _payTile('Cash on delivery', 'Pay when your order arrives',
                    Icons.payments_outlined),
              ],
            ),
          ),
          // ---------- Step 3: review ----------
          Step(
            title: const Text('Review and place order'),
            isActive: _step >= 2,
            state: StepState.indexed,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Deliver to',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${_name.text.trim()}  •  +91 ${_phone.text.trim()}'),
                Text('${_address.text.trim()}, PIN ${_pincode.text.trim()}'),
                const SizedBox(height: 12),
                const Text('Payment',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_payment),
                const SizedBox(height: 12),
                const Text('Items',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ...state.cartItems.map(
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text('${i.product.name} × ${i.qty}')),
                        Text(money(i.lineTotal)),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                BillSummary(
                  subtotal: state.subtotal,
                  deliveryFee: state.deliveryFee,
                  total: state.total,
                  savings: state.savings,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
