import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase({required this.repository});

  Future<UserEntity> execute(String email, String password) {
    if (email.isEmpty || !email.contains('@')) {
      return Future.error('Invalid email address');
    }
    if (password.isEmpty || password.length < 6) {
      return Future.error('Password must be at least 6 characters long');
    }
    return repository.login(email, password);
  }
}
