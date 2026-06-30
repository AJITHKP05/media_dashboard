import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteSource remoteSource;

  AuthRepositoryImpl({required this.remoteSource});

  @override
  Future<UserEntity> login(String email, String password) {
    return remoteSource.login(email, password);
  }

  @override
  Future<UserEntity?> getCurrentUser() {
    return remoteSource.getCurrentUser();
  }

  @override
  Future<void> logout() {
    return remoteSource.logout();
  }
}
