import '../models/app_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}

/// Screens only talk to this interface. When the backend is ready,
/// write a new implementation (Firebase, REST...) and swap it in
/// services.dart. No screen needs to change.
abstract class AuthRepository {
  Future<AppUser> signIn({
    required String email,
    required String password,
    required UserRole expectedRole,
  });

  Future<void> signOut();

  /// Sets the user's own password and clears the "must change password"
  /// flag. Returns the updated user.
  Future<AppUser> changePassword({
    required String userId,
    required String newPassword,
  });
}

/// Fake backend for the prototype. Remove once the real one is connected.
class MockAuthRepository implements AuthRepository {
  final List<_MockAccount> _accounts = [
    _MockAccount(
      password: 'volunteer123',
      user: const AppUser(
        id: 'v1',
        name: 'Gift',
        email: 'gift@pacemaker.org',
        role: UserRole.volunteer,
      ),
    ),
    _MockAccount(
      password: 'coordinator123',
      user: const AppUser(
        id: 'c1',
        name: 'Judy',
        email: 'judy@pacemaker.org',
        role: UserRole.coordinator,
      ),
    ),
    _MockAccount(
      password: 'super123',
      user: const AppUser(
        id: 's1',
        name: 'Admin',
        email: 'admin@pacemaker.org',
        role: UserRole.superCoordinator,
      ),
    ),
  ];

  /// Mock only: lets the fake volunteer directory create a login for a new
  /// volunteer. The real backend does this when a coordinator creates the
  /// account, with the role set on the server.
  void registerAccount({
    required String id,
    required String name,
    required String email,
    required String password,
  }) {
    final taken = _accounts.any(
          (a) => a.user.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (taken) {
      throw const AuthException('An account with this email already exists.');
    }
    _accounts.add(_MockAccount(
      password: password,
      user: AppUser(
        id: id,
        name: name,
        email: email.trim(),
        role: UserRole.volunteer,
        mustChangePassword: true,
      ),
    ));
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final match = _accounts.where(
          (a) =>
      a.user.email.toLowerCase() == email.trim().toLowerCase() &&
          a.password == password,
    );
    if (match.isEmpty) {
      throw const AuthException('Wrong email or password. Try again.');
    }

    final user = match.first.user;
    if (user.role != expectedRole) {
      throw AuthException(
        'This account is not registered as a ${expectedRole.label}.',
      );
    }
    return user;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> changePassword({
    required String userId,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final account = _accounts.firstWhere(
          (a) => a.user.id == userId,
      orElse: () => throw const AuthException('Account not found.'),
    );
    account.password = newPassword;
    account.user = account.user.copyWith(mustChangePassword: false);
    return account.user;
  }
}

class _MockAccount {
  _MockAccount({required this.password, required this.user});

  String password;
  AppUser user;
}