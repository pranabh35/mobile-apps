import 'package:flutter/material.dart';
import 'models.dart';

/// Keeps the cart, orders and selected tab. Screens rebuild when it changes.
class AppState extends ChangeNotifier {
  static const double freeDeliveryAbove = 499;
  static const double deliveryCharge = 40;
  static const int maxQtyPerItem = 10;

  final Map<String, CartItem> _cart = {};
  final List<Order> _orders = [];
  int _tab = 0;
  bool _prescriptionAttached = false;

  // ---------- tabs ----------
  int get tab => _tab;
  void setTab(int index) {
    _tab = index;
    notifyListeners();
  }

  // ---------- cart ----------
  List<CartItem> get cartItems => _cart.values.toList();
  int qtyOf(String productId) => _cart[productId]?.qty ?? 0;
  int get totalQty => _cart.values.fold<int>(0, (s, i) => s + i.qty);
  double get subtotal => _cart.values.fold<double>(0, (s, i) => s + i.lineTotal);
  double get mrpTotal =>
      _cart.values.fold<double>(0, (s, i) => s + i.product.mrp * i.qty);
  double get savings => mrpTotal - subtotal;
  double get deliveryFee =>
      (subtotal == 0 || subtotal >= freeDeliveryAbove) ? 0 : deliveryCharge;
  double get total => subtotal + deliveryFee;
  bool get needsPrescription =>
      _cart.values.any((i) => i.product.needsPrescription);

  void add(Product p) {
    final item = _cart[p.id];
    if (item == null) {
      _cart[p.id] = CartItem(p, 1);
    } else if (item.qty < maxQtyPerItem) {
      item.qty++;
    }
    notifyListeners();
  }

  void decrement(Product p) {
    final item = _cart[p.id];
    if (item == null) return;
    if (item.qty <= 1) {
      _cart.remove(p.id);
    } else {
      item.qty--;
    }
    notifyListeners();
  }

  void remove(Product p) {
    _cart.remove(p.id);
    notifyListeners();
  }

  // ---------- prescription (simulated in this prototype) ----------
  bool get prescriptionAttached => _prescriptionAttached;
  void setPrescription(bool value) {
    _prescriptionAttached = value;
    notifyListeners();
  }

  // ---------- orders ----------
  List<Order> get orders => List.unmodifiable(_orders);

  Order placeOrder({
    required String name,
    required String phone,
    required String address,
    required String payment,
  }) {
    final order = Order(
      id: 'MS${1001 + _orders.length}',
      lines: _cart.values
          .map((i) => OrderLine(
              name: i.product.name, qty: i.qty, price: i.product.price))
          .toList(),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      savings: savings,
      total: total,
      customerName: name,
      phone: phone,
      address: address,
      paymentMethod: payment,
      placedAt: DateTime.now(),
      prescriptionRequired: needsPrescription,
    );
    _orders.insert(0, order);
    _cart.clear();
    _prescriptionAttached = false;
    notifyListeners();
    return order;
  }

  /// Demo helper: moves an order to its next status.
  void advanceStatus(Order order) {
    if (order.statusIndex < Order.statuses.length - 1) {
      order.statusIndex++;
      notifyListeners();
    }
  }
}

/// Gives every screen access to [AppState]: `AppScope.of(context)`.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in the widget tree');
    return scope!.notifier!;
  }
}
