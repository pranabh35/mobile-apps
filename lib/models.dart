import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String packSize;
  final String description;
  final double mrp;
  final double price;
  final bool needsPrescription;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.packSize,
    required this.description,
    required this.mrp,
    required this.price,
    required this.icon,
    this.needsPrescription = false,
  });

  int get discountPercent =>
      mrp <= 0 ? 0 : (((mrp - price) / mrp) * 100).round();
}

class CartItem {
  final Product product;
  int qty;
  CartItem(this.product, this.qty);

  double get lineTotal => product.price * qty;
}

class OrderLine {
  final String name;
  final int qty;
  final double price;
  const OrderLine({required this.name, required this.qty, required this.price});

  double get lineTotal => price * qty;
}

class Order {
  static const List<String> statuses = [
    'Order placed',
    'Packed',
    'Out for delivery',
    'Delivered',
  ];

  final String id;
  final List<OrderLine> lines;
  final double subtotal;
  final double deliveryFee;
  final double savings;
  final double total;
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  final DateTime placedAt;
  final bool prescriptionRequired;
  int statusIndex;

  Order({
    required this.id,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.savings,
    required this.total,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.placedAt,
    required this.prescriptionRequired,
    this.statusIndex = 0,
  });

  String get statusText => statuses[statusIndex];
  int get itemCount => lines.fold<int>(0, (s, l) => s + l.qty);
}
