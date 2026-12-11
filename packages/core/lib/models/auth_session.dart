class AuthSession {
  const AuthSession({
    required this.token,
    required this.email,
    this.cpf = '',
    this.refreshToken = '',
  });

  final String token;
  final String email;
  final String cpf;
  final String refreshToken;

  AuthSession copyWith({
    String? token,
    String? email,
    String? cpf,
    String? refreshToken,
  }) =>
      AuthSession(
        token: token ?? this.token,
        email: email ?? this.email,
        cpf: cpf ?? this.cpf,
        refreshToken: refreshToken ?? this.refreshToken,
      );
}
