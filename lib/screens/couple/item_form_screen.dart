import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../models/wishlist_item.dart';
import '../../signals/couple_signals.dart';
import '../../widgets/responsive_center.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.itemId});

  final String? itemId;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _title = TextEditingController();
  final _budget = TextEditingController();
  final _description = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  WishlistItem? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.itemId != null) {
      final match = coupleSignals.items.value
          .where((e) => e.id == widget.itemId)
          .toList();
      if (match.isNotEmpty) {
        _existing = match.first;
        _title.text = _existing!.title;
        _budget.text = _existing!.targetAmount.toStringAsFixed(0);
        _description.text = _existing!.description ?? '';
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _budget.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_budget.text.trim());
    try {
      if (_existing == null) {
        await coupleSignals.addItem(
          title: _title.text,
          targetAmount: amount,
          description: _description.text,
        );
      } else {
        await coupleSignals.updateItem(
          _existing!.copyWith(
            title: _title.text.trim(),
            targetAmount: amount,
            description: _description.text.trim().isEmpty
                ? null
                : _description.text.trim(),
          ),
        );
      }
      if (mounted) context.go('/app');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit item' : 'Add item')),
      body: ResponsiveCenter(
        maxWidth: 480,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Item name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budget,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Budget (₹)',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final n = double.tryParse(v?.trim() ?? '');
                  if (n == null || n <= 0) return 'Enter an amount > 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
              const SizedBox(height: 16),
              SignalBuilder(builder: (context) {
                final err = coupleSignals.error.value;
                if (err == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(err, style: const TextStyle(color: Colors.red)),
                );
              }),
              SignalBuilder(builder: (context) {
                final busy = coupleSignals.busy.value;
                return ElevatedButton(
                  onPressed: busy ? null : _submit,
                  child: busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEdit ? 'Save' : 'Add item'),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
