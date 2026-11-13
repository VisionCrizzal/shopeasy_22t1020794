import 'package:flutter/foundation.dart';

class MockAccount {
  final String fullName;
  final String email;
  final String password;
  final bool isAdmin;

  const MockAccount({
    required this.fullName,
    required this.email,
    required this.password,
    this.isAdmin = false,
  });
}

class MockAuthStore {
  static const String adminEmail = 'admin@shopeasy.vn';
  static const String adminPassword = '12345678';
  static final ValueNotifier<MockAccount?> currentAccount =
      ValueNotifier<MockAccount?>(null);

  static final List<MockAccount> _accounts = [
    const MockAccount(
      fullName: 'Nguyễn Ngọc Vĩ (Admin)',
      email: adminEmail,
      password: adminPassword,
      isAdmin: true,
    ),
    const MockAccount(
      fullName: 'Nguyễn Ngọc Vĩ (Admin)',
      email: 'admin',
      password: 'admin',
      isAdmin: true,
    ),
    const MockAccount(
      fullName: 'Nguyễn Ngọc Vĩ (Admin)',
      email: adminEmail,
      password: 'admin',
      isAdmin: true,
    ),
  ];

  static MockAccount? authenticate(String emailOrUsername, String password) {
    final normalizedInput = emailOrUsername.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.email.toLowerCase() == normalizedInput &&
          account.password == password) {
        currentAccount.value = account;
        return account;
      }
    }
    return null;
  }

  /// Đăng xuất tài khoản hiện tại về trạng thái khách.
  static void logout() {
    currentAccount.value = null;
  }

  static void registerAccount({
    required String fullName,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    _accounts.removeWhere((acc) => acc.email.toLowerCase() == normalizedEmail);
    _accounts.add(
      MockAccount(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
      ),
    );
  }

  MockAuthStore._();
}
