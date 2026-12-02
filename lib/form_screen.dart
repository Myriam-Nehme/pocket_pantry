import 'package:flutter/material.dart';

import 'pantry.dart';

/// Add a new item (item == null) or edit an existing one.
/// When the form is valid, the screen closes and returns the new Item.
class FormScreen extends StatefulWidget {
  final Item? item;
  const FormScreen({super.key, this.item});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _quantity = TextEditingController(text: widget.item?.quantity.toString() ?? '');
  late final _barcode = TextEditingController(text: widget.item?.barcode ?? '');
  late final _date = TextEditingController(
      text: widget.item == null ? '' : formatDate(widget.item!.expiry));
  late DateTime? _expiry = widget.item?.expiry;
  late String _unit = widget.item?.unit ?? 'pcs';

  bool _looking = false; // true while waiting for the barcode web service
  String? _lookupMessage;
  bool _lookupFound = false;

  bool get _isEdit => widget.item != null;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _barcode.dispose();
    _date.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- date picker
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      // When adding, past dates cannot be chosen at all.
      firstDate: _isEdit ? DateTime(2000) : today,
      lastDate: DateTime(today.year + 10),
      initialDate: _expiry ?? today,
    );
    if (picked != null) {
      setState(() {
        _expiry = picked;
        _date.text = formatDate(picked);
      });
    }
  }

  // ---------------------------------------------------------------- barcode lookup
  Future<void> _lookUp() async {
    final code = _barcode.text.trim();
    if (code.isEmpty) {
      setState(() {
        _lookupMessage = 'Enter a barcode first';
        _lookupFound = false;
      });
      return;
    }
    setState(() {
      _looking = true; // shows the progress indicator and disables the button
      _lookupMessage = null;
    });
    try {
      final name = await lookUpBarcode(code);
      if (name == null) {
        _lookupMessage = 'Product not found';
        _lookupFound = false;
      } else {
        _name.text = name.length > 40 ? name.substring(0, 40) : name;
        _lookupMessage = 'Found: $name';
        _lookupFound = true;
      }
    } catch (e) {
      _lookupMessage = 'No connection, try again';
      _lookupFound = false;
    }
    if (mounted) setState(() => _looking = false);
  }

  // ---------------------------------------------------------------- save
  void _save() {
    // validate() runs every validator; each wrong field shows its message.
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Item(
        name: _name.text.trim(),
        expiry: _expiry!,
        quantity: int.parse(_quantity.text.trim()),
        unit: _unit,
        barcode: _barcode.text.trim(),
      ),
    );
  }

  // ---------------------------------------------------------------- validators
  String? _checkName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Name is required';
    if (v.length > 40) return 'At most 40 characters';
    return null;
  }

  String? _checkDate(String? value) {
    if (_expiry == null) return 'Choose an expiry date';
    if (!_isEdit && daysLeft(_expiry!, DateTime.now()) < 0) {
      return 'The expiry date cannot be in the past';
    }
    return null;
  }

  String? _checkQuantity(String? value) {
    final n = int.tryParse((value ?? '').trim());
    if (n == null) return 'Enter a whole number';
    if (n <= 0) return 'Quantity must be greater than 0';
    return null;
  }

  // ---------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit item' : 'Add item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Barcode + Look up (optional)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcode,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Barcode (optional)',
                      prefixIcon: Icon(Icons.qr_code),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: FilledButton.tonal(
                    onPressed: _looking ? null : _lookUp,
                    child: _looking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Look up'),
                  ),
                ),
              ],
            ),
            if (_lookupMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  _lookupMessage!,
                  style: TextStyle(
                      color: _lookupFound ? Colors.green.shade700 : Colors.red.shade700),
                ),
              ),
            const SizedBox(height: 16),

            // Name (required, max 40)
            TextFormField(
              controller: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.fastfood_outlined),
              ),
              validator: _checkName,
            ),
            const SizedBox(height: 8),

            // Expiry date (date picker)
            TextFormField(
              controller: _date,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Expiry date',
                prefixIcon: Icon(Icons.event),
              ),
              validator: _checkDate,
            ),
            const SizedBox(height: 16),

            // Rule C: Quantity (whole number > 0) and unit (pcs, kg, L)
            TextFormField(
              controller: _quantity,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: _checkQuantity,
            ),
            const SizedBox(height: 12),
            const Text('Unit', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              segments: [
                for (final u in units) ButtonSegment(value: u, label: Text(u)),
              ],
              selected: {_unit},
              onSelectionChanged: (s) => setState(() => _unit = s.first),
            ),
            const SizedBox(height: 28),

            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(_isEdit ? 'Save changes' : 'Add to pantry'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ],
        ),
      ),
    );
  }
}
