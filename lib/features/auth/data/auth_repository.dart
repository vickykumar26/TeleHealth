class AuthRepository {
  static const _validEmail = 'doctor@telehealth.com';
  static const _validPassword = '123456';

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 900));

    if (email.trim().toLowerCase() != _validEmail ||
        password != _validPassword) {
      throw AuthException('Invalid email or password');
    }

    return true;
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}
