enum AuthRole { guest, admin, cashier, manager }

extension AuthRoleX on AuthRole {
  String get label {
    switch (this) {
      case AuthRole.guest:
        return 'Guest';
      case AuthRole.admin:
        return 'Admin';
      case AuthRole.cashier:
        return 'Cashier';
      case AuthRole.manager:
        return 'Manager';
    }
  }

  static AuthRole fromString(String value) {
    return AuthRole.values.firstWhere(
      (role) => role.name == value.toLowerCase(),
      orElse: () => AuthRole.guest,
    );
  }
}

class AuthUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String nationality;
  final AuthRole role;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.nationality,
    required this.role,
  });

  AuthUser copyWith({String? name, String? phone, String? nationality}) {
    return AuthUser(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      nationality: nationality ?? this.nationality,
      role: role,
    );
  }
}

class AuthSession {
  final String token;
  final String userId;
  final AuthRole role;

  const AuthSession({
    required this.token,
    required this.userId,
    required this.role,
  });
}
