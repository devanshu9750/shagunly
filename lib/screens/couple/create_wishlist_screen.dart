import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/couple_signals.dart';
import '../../widgets/responsive_center.dart';

class CreateWishlistScreen extends StatefulWidget {
  const CreateWishlistScreen({super.key});

  @override
  State<CreateWishlistScreen> createState() => _CreateWishlistScreenState();
}

class _CreateWishlistScreenState extends State<CreateWishlistScreen> {
  final _coupleName = TextEditingController();
  final _slug = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _slugManuallyEdited = false;

  @override
  void dispose() {
    _coupleName.dispose();
    _slug.dispose();
    super.dispose();
  }

  String _slugify(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await coupleSignals.createWishlist(
        coupleDisplayName: _coupleName.text,
        slug: _slug.text,
      );
      if (mounted) context.go('/app');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create wishlist')),
      body: ResponsiveCenter(
        maxWidth: 480,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _coupleName,
                decoration: const InputDecoration(
                  labelText: 'Couple display name',
                  hintText: 'Priya & Arjun',
                ),
                onChanged: (value) {
                  if (!_slugManuallyEdited) {
                    _slug.text = _slugify(value);
                    _slug.selection = TextSelection.collapsed(
                      offset: _slug.text.length,
                    );
                  }
                },
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _slug,
                decoration: const InputDecoration(
                  labelText: 'Public link slug',
                  hintText: 'priya-arjun',
                  prefixText: '/w/',
                ),
                onChanged: (_) => _slugManuallyEdited = true,
                validator: (v) {
                  final s = _slugify(v ?? '');
                  if (s.isEmpty) return 'Required';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'Guests will open /w/your-slug',
                style: Theme.of(context).textTheme.bodySmall,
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
                      : const Text('Create wishlist'),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
