import 'dart:async';

import '../../models/user_profile.dart';
import '../auth_service.dart';
import 'local_store.dart';

class LocalAuthService implements AuthService {
  LocalAuthService(this._store);

  final LocalStore _store;
  final _controller = StreamController<UserProfile?>.broadcast();
  UserProfile? _current;

  void bootstrap() {
    final sessionId = _store.sessionUserId;
    if (sessionId != null && _store.users.containsKey(sessionId)) {
      _current = _store.users[sessionId]!.profile;
    }
    _controller.add(_current);
  }

  @override
  Stream<UserProfile?> get authStateChanges => _controller.stream;

  @override
  UserProfile? get currentUser => _current;

  void _setSession(UserProfile? user) {
    _current = user;
    _store.sessionUserId = user?.id;
    _controller.add(user);
  }

  @override
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_store.users.values.any((u) => u.profile.email == normalized)) {
      throw Exception('Email already in use');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    final id = _store.newId();
    final profile = UserProfile(
      id: id,
      email: normalized,
      displayName: displayName.trim(),
    );
    _store.users[id] = StoredUser(profile: profile, password: password);
    await _store.save();
    _setSession(profile);
    await _store.save();
    return profile;
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    StoredUser? match;
    for (final user in _store.users.values) {
      if (user.profile.email == normalized) {
        match = user;
        break;
      }
    }
    if (match == null) {
      throw Exception('No user found for that email');
    }
    if (match.password != password) {
      throw Exception('Wrong password');
    }
    _setSession(match.profile);
    await _store.save();
    return match.profile;
  }

  @override
  Future<void> signOut() async {
    _setSession(null);
    await _store.save();
  }
}
