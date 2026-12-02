import 'package:flutter/material.dart';

import 'form_screen.dart';
import 'pantry.dart';

/// Shows every field of one item, with Edit and Delete.
/// Closes with `true` when the user deletes the item.
class DetailScreen extends StatefulWidget {
  final Item item;
  final Future<void> Function() onSave; // saves the whole list (from ListScreen)
  const DetailScreen({super.key, required this.item, required this.onSave});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Future<void> _edit() async {
    final edited = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(item: widget.item)),
    );
    if (edited == null) return;
    // Copy the new values into the same item, then save the list.
    final item = widget.item;
    item.name = edited.name;
    item.expiry = edited.expiry;
    item.quantity = edited.quantity;
    item.unit = edited.unit;
    item.barcode = edited.barcode;
    await widget.onSave();
    setState(() {});
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${widget.item.name}?'),
        content: const Text('This item will be removed from your pantry.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // Only "Delete" removes the item; Cancel or tapping outside does nothing.
    if (confirmed == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final days = daysLeft(item.expiry, DateTime.now());
    final status = statusFor(days);

    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Colored header with the name and status
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: statusBackground(status),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    StatusLabel(status),
                    const SizedBox(width: 10),
                    Text(daysText(days),
                        style: TextStyle(color: statusColor(status), fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            child: Column(
              children: [
                _field(Icons.event, 'Expiry date', formatDate(item.expiry)),
                _field(Icons.scale_outlined, 'Quantity', item.amount),
                _field(Icons.qr_code, 'Barcode', item.barcode.isEmpty ? '—' : item.barcode),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      subtitle: Text(value, style: const TextStyle(fontSize: 17, color: Colors.black87)),
    );
  }
}
