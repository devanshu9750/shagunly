import 'dart:async';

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
  bool? _slugAvailable;
  bool _checkingSlug = false;
  Timer? _slugDebounce;

  @override
  void dispose() {
    _slugDebounce?.cancel();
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

  void _scheduleSlugCheck(String raw) {
    _slugDebounce?.cancel();
    final slug = _slugify(raw);
    if (slug.isEmpty) {
      setState(() {
        _slugAvailable = null;
        _checkingSlug = false;
      });
      return;
    }
    setState(() => _checkingSlug = true);
    _slugDebounce = Timer(const Duration(milliseconds: 350), () async {
      final available = await coupleSignals.isSlugAvailable(slug);
      if (!mounted) return;
      setState(() {
        _slugAvailable = available;
        _checkingSlug = false;
      });
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final slug = _slugify(_slug.text);
    final available = await coupleSignals.isSlugAvailable(slug);
    if (!available) {
      setState(() => _slugAvailable = false);
      return;
    }
    try {
      await coupleSignals.createWishlist(
        coupleDisplayName: _coupleName.text,
        slug: slug,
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
                    final suggested = _slugify(value);
                    _slug.text = suggested;
                    _slug.selection = TextSelection.collapsed(
                      offset: _slug.text.length,
                    );
                    _scheduleSlugCheck(suggested);
                  }
                },
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _slug,
                decoration: InputDecoration(
                  labelText: 'Public link slug',
                  hintText: 'priya-arjun',
                  prefixText: '/w/',
                  suffixIcon: _checkingSlug
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _slugAvailable == null
                          ? null
                          : Icon(
                              _slugAvailable!
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: _slugAvailable!
                                  ? Colors.green
                                  : Colors.red,
                            ),
                ),
                onChanged: (value) {
                  _slugManuallyEdited = true;
                  _scheduleSlugCheck(value);
                },
                validator: (v) {
                  final s = _slugify(v ?? '');
                  if (s.isEmpty) return 'Required';
                  if (s.length < 3) return 'Use at least 3 characters';
                  if (_slugAvailable == false) return 'This link is taken';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                _slugAvailable == false
                    ? 'Try another slug — this one is already in use.'
                    : 'Guests will open /w/${_slugify(_slug.text).isEmpty ? 'your-slug' : _slugify(_slug.text)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _slugAvailable == false ? Colors.red : null,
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
