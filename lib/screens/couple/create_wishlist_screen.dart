import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:signals/signals_flutter.dart';

import '../../signals/couple_signals.dart';
import '../../theme/app_theme.dart';
import '../../widgets/atmosphere_background.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/page_intro.dart';
import '../../widgets/responsive_center.dart';
import '../../widgets/shagun_app_bar.dart';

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
      appBar: ShagunAppBar(
        title: 'Create wishlist',
        leading: ShagunBackButton(onPressed: () => context.go('/app')),
      ),
      body: AtmosphereBackground(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const PageIntro(
              eyebrow: 'New wishlist',
              title: 'Name your celebration',
              body: 'Pick a public link guests will open from QR or invite.',
            ),
            ResponsiveCenter(
              maxWidth: 480,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
              child: FadeSlideIn(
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
                      const SizedBox(height: 14),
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
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : _slugAvailable == null
                                  ? null
                                  : Icon(
                                      _slugAvailable!
                                          ? Icons.check_circle
                                          : Icons.cancel,
                                      color: _slugAvailable!
                                          ? AppTheme.funded
                                          : Theme.of(context).colorScheme.error,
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
                          if (_slugAvailable == false) {
                            return 'This link is taken';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _slugAvailable == false
                            ? 'Try another slug — this one is already in use.'
                            : 'Guests will open /w/${_slugify(_slug.text).isEmpty ? 'your-slug' : _slugify(_slug.text)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _slugAvailable == false
                                  ? Theme.of(context).colorScheme.error
                                  : null,
                            ),
                      ),
                      const SizedBox(height: 20),
                      SignalBuilder(builder: (context) {
                        final err = coupleSignals.error.value;
                        if (err == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            err,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        );
                      }),
                      SignalBuilder(builder: (context) {
                        final busy = coupleSignals.busy.value;
                        return ElevatedButton(
                          onPressed: busy ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.yellow,
                            foregroundColor: AppTheme.black,
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: busy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Create wishlist'),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
