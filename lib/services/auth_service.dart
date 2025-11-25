import 'package:lablink/models/app_user.dart';

abstract class AuthService {
  Future<AppUser?> getCurrentUser();
  Future<void> login(String email, String password);
  Future<void> register(String email, String password, String displayName);
  Future<void> logout();
  Future<void> resetPassword(String email);
  Stream<AppUser?> authStateChanges();
}

class AuthServiceImpl implements AuthService {
  @override
  Future<AppUser?> getCurrentUser() async {
    // TODO: Implement with Supabase
    return null;
  }

  @override
  Future<void> login(String email, String password) async {
    // TODO: Implement with Supabase
  }

  @override
  Future<void> register(
    String email,
    String password,
    String displayName,
  ) async {
    // TODO: Implement with Supabase
  }

  @override
  Future<void> logout() async {
    // TODO: Implement with Supabase
  }

  @override
  Future<void> resetPassword(String email) async {
    // TODO: Implement with Supabase
  }

  @override
  Stream<AppUser?> authStateChanges() {
    // TODO: Implement with Supabase
    return const Stream.empty();
  }
}
