import 'package:flutter/material.dart';

import 'detail_screen.dart';
import 'form_screen.dart';
import 'pantry.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  List<Item> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Read the saved items when the app opens.
  Future<void> _load() async {
    final items = await loadItems();
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  // Save the list on the phone and redraw the screen.
  Future<void> _save() async {
    await saveItems(_items);
    setState(() {});
  }

  Future<void> _add() async {
    final item = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => const FormScreen()),
    );
    if (item == null) return; // the user went back without saving
    _items.add(item);
    await _save();
  }

  Future<void> _openDetail(Item item) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(item: item, onSave: _save)),
    );
    if (deleted == true) {
      _items.remove(item);
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    sortItems(_items, today); // Rule B

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PocketPantry (${_items.length})',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const Text('Food at home', style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? _emptyView()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _summary(today),
                    const SizedBox(height: 12),
                    for (final item in _items) _row(item, today),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _emptyView() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFE3F0E3),
            child: Icon(Icons.kitchen_outlined, size: 52, color: Color(0xFF2E7D32)),
          ),
          SizedBox(height: 16),
          Text('Your pantry is empty',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Tap "Add item" to record your food.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  // Three small counters at the top: Expired, Soon, OK.
  Widget _summary(DateTime today) {
    int count(String status) =>
        _items.where((i) => statusFor(daysLeft(i.expiry, today)) == status).length;

    Widget box(String status) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: statusBackground(status),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text('${count(status)}',
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold, color: statusColor(status))),
              Text(status, style: TextStyle(color: statusColor(status))),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        box('Expired'),
        const SizedBox(width: 8),
        box('Soon'),
        const SizedBox(width: 8),
        box('OK'),
      ],
    );
  }

  // One row: name, status label, days text and the extra field (quantity + unit).
  Widget _row(Item item, DateTime today) {
    final days = daysLeft(item.expiry, today);
    final status = statusFor(days);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias, // keeps the stripe inside the rounded corners
      child: Container(
        // colored stripe on the left: red, orange or green
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: statusColor(status), width: 6)),
        ),
        child: ListTile(
          onTap: () => _openDetail(item),
          leading: CircleAvatar(
            backgroundColor: statusBackground(status),
            child: Text(item.name[0].toUpperCase(),
                style: TextStyle(color: statusColor(status), fontWeight: FontWeight.bold)),
          ),
          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${item.amount} · ${daysText(days)} · ${formatDate(item.expiry)}'),
          trailing: StatusLabel(status),
        ),
      ),
    );
  }
}
