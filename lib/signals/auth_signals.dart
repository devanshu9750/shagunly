import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:signals/signals_flutter.dart';

import '../models/user_profile.dart';
import '../services/service_locator.dart';

class AuthSignals {
  AuthSignals() {
    _sub = ServiceLocator.instance.auth.authStateChanges.listen((user) {
      currentUser.value = user;
      loading.value = false;
      _authListenable.value++;
    });
    currentUser.value = ServiceLocator.instance.auth.currentUser;
    loading.value = false;
  }

  late final StreamSubscription<UserProfile?> _sub;

  final currentUser = signal<UserProfile?>(null);
  final loading = signal(true);
  final error = signal<String?>(null);
  final busy = signal(false);

  /// Bumps when auth changes so go_router can refresh.
  final _authListenable = ValueNotifier<int>(0);
  ValueListenable<int> get refreshListenable => _authListenable;

  bool get isSignedIn => currentUser.value != null;

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    busy.value = true;
    error.value = null;
    try {
      await ServiceLocator.instance.auth.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      busy.value = false;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    busy.value = true;
    error.value = null;
    try {
      await ServiceLocator.instance.auth.signIn(
        email: email,
        password: password,
      );
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      busy.value = false;
    }
  }

  Future<void> signOut() async {
    await ServiceLocator.instance.auth.signOut();
  }

  void dispose() {
    _sub.cancel();
    _authListenable.dispose();
  }
}

AuthSignals? _authSignals;

AuthSignals get authSignals => _authSignals ??= AuthSignals();

@visibleForTesting
void resetAuthSignalsForTest() {
  _authSignals?.dispose();
  _authSignals = null;
}
