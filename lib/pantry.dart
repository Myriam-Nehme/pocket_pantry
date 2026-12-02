import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// My rules (student ID 202303601)
// Rule A: last digit 1            -> Soon threshold = 3 days
// Rule B: second-to-last digit 0  -> even -> sort by expiry date
// Rule C: 2+0+2+3+0+3+6+0+1 = 17, 17 % 3 = 2 -> Quantity and unit
// ---------------------------------------------------------------------------
const int soonThreshold = 3;
const List<String> units = ['pcs', 'kg', 'L'];

// ---------------------------------------------------------------------------
// The data: one food item
// ---------------------------------------------------------------------------
class Item {
  String name;
  DateTime expiry;
  int quantity; // Rule C: whole number > 0
  String unit; // Rule C: pcs, kg or L
  String barcode; // optional

  Item({
    required this.name,
    required this.expiry,
    required this.quantity,
    required this.unit,
    this.barcode = '',
  });

  String get amount => '$quantity $unit'; // shown as e.g. "2 kg"

  // To save on the phone, an item becomes a Map (then JSON text) and back.
  Map<String, dynamic> toJson() => {
        'name': name,
        'expiry': expiry.toIso8601String(),
        'quantity': quantity,
        'unit': unit,
        'barcode': barcode,
      };

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        name: json['name'],
        expiry: DateTime.parse(json['expiry']),
        quantity: json['quantity'],
        unit: json['unit'],
        barcode: json['barcode'] ?? '',
      );
}

// ---------------------------------------------------------------------------
// Status rule (feature 1)
// ---------------------------------------------------------------------------

/// Calendar days between today and the expiry date (hours are ignored).
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

/// < 0 -> Expired, 0..threshold -> Soon, above threshold -> OK
String statusFor(int days) {
  if (days < 0) return 'Expired';
  if (days <= soonThreshold) return 'Soon';
  return 'OK';
}

/// "in 3 days", "in 1 day", "today", "1 day ago", "2 days ago"
String daysText(int days) {
  if (days == 0) return 'today';
  if (days == 1) return 'in 1 day';
  if (days > 1) return 'in $days days';
  if (days == -1) return '1 day ago';
  return '${-days} days ago';
}

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

// ---------------------------------------------------------------------------
// Sort rule (Rule B): fewest days left first, same days -> A-Z by name
// ---------------------------------------------------------------------------
void sortItems(List<Item> items, DateTime today) {
  items.sort((a, b) {
    final byDays = daysLeft(a.expiry, today).compareTo(daysLeft(b.expiry, today));
    if (byDays != 0) return byDays;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
}

// ---------------------------------------------------------------------------
// Persistence (feature 6): the whole list is saved as JSON text
// in shared_preferences under the key 'items'.
// ---------------------------------------------------------------------------
Future<List<Item>> loadItems() async {
  final prefs = await SharedPreferences.getInstance();
  final text = prefs.getString('items');
  if (text == null) return [];
  final list = jsonDecode(text) as List;
  return list.map((e) => Item.fromJson(e)).toList();
}

Future<void> saveItems(List<Item> items) async {
  final prefs = await SharedPreferences.getInstance();
  final text = jsonEncode(items.map((i) => i.toJson()).toList());
  await prefs.setString('items', text);
}

// ---------------------------------------------------------------------------
// Barcode lookup (feature 4): Open Food Facts web service
// Returns the product name, or null when the product is not found.
// Throws an error when there is no internet or the request fails.
// ---------------------------------------------------------------------------
Future<String?> lookUpBarcode(String barcode) async {
  final url = Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name');
  final response = await http.get(url).timeout(const Duration(seconds: 10));

  // 404 is how the service answers "product not found"; other codes are failures.
  if (response.statusCode != 200 && response.statusCode != 404) {
    throw Exception('Request failed: ${response.statusCode}');
  }
  final data = jsonDecode(response.body);
  final name = data['product']?['product_name'];
  if (data['status'] == 0 || name == null || name.toString().trim().isEmpty) {
    return null;
  }
  return name.toString().trim();
}

// ---------------------------------------------------------------------------
// Colors and the small status label used on the list and detail screens
// ---------------------------------------------------------------------------
Color statusColor(String status) {
  if (status == 'Expired') return Colors.red.shade700;
  if (status == 'Soon') return Colors.orange.shade800;
  return Colors.green.shade700;
}

Color statusBackground(String status) {
  if (status == 'Expired') return Colors.red.shade50;
  if (status == 'Soon') return Colors.orange.shade50;
  return Colors.green.shade50;
}

class StatusLabel extends StatelessWidget {
  final String status;
  const StatusLabel(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusBackground(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(color: statusColor(status), fontWeight: FontWeight.bold),
      ),
    );
  }
}
