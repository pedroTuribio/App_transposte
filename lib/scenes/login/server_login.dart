import 'package:core/core.dart';

/// Mapeia o CPF do aluno para o e-mail aceito pelo `carteira_server`.
/// - CPF 390.533.447-05 => pedro@gmail.com
/// - CPF 482.915.730-50 => brunna@gmail.com
/// - CPF 123.456.789-09 => ana@carteira.dev
/// - Demais CPFs => <cpf apenas dígitos>@transporte.dev
String emailFromCpf(String cpf) {
  const demoUsers = {
    '39053344705': 'pedro@gmail.com',
    '48291573050': 'brunna@gmail.com',
    '12345678909': 'ana@carteira.dev',
  };
  final digits = CpfUtils.digitsOnly(cpf);
  return demoUsers[digits] ?? '$digits@transporte.dev';
}

abstract class ServerLogin {
  Future<Result<void>> login({required String cpf, required String password});

  Future<Result<void>> register({
    required String name,
    required String cpf,
    required String password,
    required String cardType,
  });
}

class ServerLoginImpl implements ServerLogin {
  const ServerLoginImpl({
    required AuthRepository authRepository,
    required SessionStorage sessionStorage,
  })  : _auth = authRepository,
        _storage = sessionStorage;

  final AuthRepository _auth;
  final SessionStorage _storage;

  @override
  Future<Result<void>> login({
    required String cpf,
    required String password,
  }) async {
    final digits = CpfUtils.digitsOnly(cpf);
    final result =
        await _auth.login(email: emailFromCpf(digits), password: password);
    if (result is Success<AuthSession>) {
      // Persiste token JWT + sessão no shared_preferences.
      await _storage.saveSession(result.data.copyWith(cpf: digits));
      return const Success<void>(null);
    }
    final error = result.errorOrNull!;
    return Failure<void>(
      error.isUnauthorized
          ? const AppException('CPF ou senha inválidos.', statusCode: 401)
          : error,
    );
  }

  @override
  Future<Result<void>> register({
    required String name,
    required String cpf,
    required String password,
    required String cardType,
  }) async {
    final registered = await _auth.register(
      name: name,
      email: emailFromCpf(cpf),
      password: password,
      cardType: cardType,
    );
    if (registered is Failure<void>) return registered;
    return login(cpf: cpf, password: password);
  }
}
