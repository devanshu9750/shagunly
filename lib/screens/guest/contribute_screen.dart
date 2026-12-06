import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/guest_signals.dart';
import '../../widgets/responsive_center.dart';

class ContributeScreen extends StatefulWidget {
  const ContributeScreen({
    super.key,
    required this.slug,
    required this.itemId,
  });

  final String slug;
  final String itemId;

  @override
  State<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends State<ContributeScreen> {
  final _amount = TextEditingController();
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncSelectedItem();
  }

  @override
  void didUpdateWidget(covariant ContributeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemId != widget.itemId) {
      _syncSelectedItem();
    }
  }

  void _syncSelectedItem() {
    final items = guestSignals.items.value;
    final match = items.where((e) => e.id == widget.itemId).toList();
    if (match.isNotEmpty) {
      guestSignals.selectItem(match.first);
    } else if (guestSignals.wishlist.value == null) {
      guestSignals.openSlug(widget.slug).then((_) {
        final again =
            guestSignals.items.value.where((e) => e.id == widget.itemId);
        if (again.isNotEmpty) {
          guestSignals.selectItem(again.first);
        }
      });
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    guestSignals.amountText.value = _amount.text;
    guestSignals.guestName.value = _name.text;
    try {
      await guestSignals.submitContribution();
      if (mounted) {
        context.go('/w/${widget.slug}/success');
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contribute'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/w/${widget.slug}'),
        ),
      ),
      body: SignalBuilder(builder: (context) {
        final item = guestSignals.selectedItem.value ??
            guestSignals.items.value
                .where((e) => e.id == widget.itemId)
                .firstOrNull;

        if (item == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final anonymous = guestSignals.isAnonymous.value;

        return ResponsiveCenter(
          maxWidth: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '₹${item.fundedAmount.toStringAsFixed(0)} of '
                '₹${item.targetAmount.toStringAsFixed(0)} funded',
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                  prefixText: '₹ ',
                ),
                onChanged: (v) => guestSignals.amountText.value = v,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Contribute anonymously'),
                value: anonymous,
                onChanged: (v) => guestSignals.isAnonymous.value = v,
              ),
              if (!anonymous) ...[
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Your name',
                    hintText: 'Optional if anonymous',
                  ),
                  onChanged: (v) => guestSignals.guestName.value = v,
                ),
              ],
              const SizedBox(height: 16),
              SignalBuilder(builder: (context) {
                final err = guestSignals.error.value;
                if (err == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(err, style: const TextStyle(color: Colors.red)),
                );
              }),
              SignalBuilder(builder: (context) {
                final busy = guestSignals.busy.value;
                return ElevatedButton(
                  onPressed: busy ? null : _pay,
                  child: busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Pay (mock)'),
                );
              }),
              const SizedBox(height: 8),
              Text(
                'Payment is simulated. No real money is transferred.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }),
    );
  }
}
