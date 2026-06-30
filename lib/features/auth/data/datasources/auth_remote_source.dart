import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthRemoteSource {
  Future<UserEntity> login(String email, String password);
  Future<UserEntity?> getCurrentUser();
  Future<void> logout();
}

class AuthRemoteSourceImpl implements AuthRemoteSource {
  final FirebaseAuth? _firebaseAuth;

  AuthRemoteSourceImpl({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  FirebaseAuth get auth {
    if (_firebaseAuth != null) return _firebaseAuth;
    return FirebaseAuth.instance;
  }

  bool get _isFirebaseConfigured {
    try {
      // Check if Firebase is initialized and has options
      final app = FirebaseAuth.instance.app;
      return app.options.apiKey.isNotEmpty && app.options.apiKey != 'mock-api-key';
    } catch (e) {
      return false;
    }
  }

  @override
  Future<UserEntity> login(String email, String password) async {
    if (_isFirebaseConfigured) {
      try {
        final credential = await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        final user = credential.user;
        if (user != null) {
          return UserEntity(
            id: user.uid,
            email: user.email ?? email,
            displayName: user.displayName ?? 'Firebase User',
          );
        } else {
          throw Exception('Auth failed: User is null');
        }
      } catch (e) {
        throw Exception(e.toString());
      }
    } else {
      // Mock Fallback implementation for easy testing
      await Future.delayed(const Duration(milliseconds: 1500)); // Simulate network latency
      if (email == 'admin@example.com' && password == 'password123') {
        return const UserEntity(
          id: 'mock-admin-id',
          email: 'admin@example.com',
          displayName: 'Administrator (Mock)',
        );
      } else if (email == 'user@example.com' && password == 'password123') {
        return const UserEntity(
          id: 'mock-user-id',
          email: 'user@example.com',
          displayName: 'Standard User (Mock)',
        );
      } else {
        throw Exception('Invalid username or password. (For testing, use admin@example.com / password123)');
      }
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    if (_isFirebaseConfigured) {
      try {
        final firebaseUser = auth.currentUser;
        if (firebaseUser != null) {
          return UserEntity(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            displayName: firebaseUser.displayName,
          );
        }
      } catch (_) {}
    }
    return null;
  }

  @override
  Future<void> logout() async {
    if (_isFirebaseConfigured) {
      await auth.signOut();
    }
  }
}
