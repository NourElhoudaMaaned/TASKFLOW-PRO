import '../../../../core/network/token_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
  });

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final result = await remoteDataSource.login(
      email: email,
      password: password,
    );

    await tokenStorage.saveSession(
      token: result.token,
      user: result.user,
    );

    return result.user;
  }

  @override
  Future<AuthUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    await remoteDataSource.register(
      username: username,
      email: email,
      password: password,
    );

    // Automatically log in with the same credentials after 201 registration
    // to obtain and persist the Java JWT.
    return login(email: email, password: password);
  }

  @override
  Future<void> logout() async {
    await tokenStorage.clearSession();
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    return tokenStorage.getValidSessionUser();
  }
}
