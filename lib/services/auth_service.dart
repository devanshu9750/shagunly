import '../models/user_profile.dart';

abstract class AuthService {
  Stream<UserProfile?> get authStateChanges;

  UserProfile? get currentUser;

  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
  });

  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();
}
