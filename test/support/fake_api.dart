import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Servidor HTTP falso e com estado, usado para testar o fluxo completo do app
/// sem depender do MockServer real.
class FakeApiServer {
  FakeApiServer({this.balance = 65});

  static const token = 'jwt-test-token';
  static const refreshToken = 'refresh-test-token';
  static const userEmail = 'pedro@gmail.com';
  static const userPassword = '123456';

  double balance;
  String accessToken = token;
  String currentRefreshToken = refreshToken;
  int refreshCount = 0;
  int _nextId = 100;
  bool _revoked = false;
  int loginAttempts = 0;

  /// Simula a expiração do access token sem invalidar o refresh token.
  void expireAccessToken() {
    accessToken = 'expired-access-token';
  }

  final List<Map<String, dynamic>> transactions = [
    {
      'id': '1',
      'description': 'Passagem - Linha 101',
      'amount': 5.0,
      'type': 'trip',
      'date': '2026-11-20T07:25:00.000Z',
    },
  ];

  http.Client get client => MockClient(_handle);

  Future<http.Response> _handle(http.Request request) async {
    final path = request.url.path;
    final method = request.method;

    if (method == 'POST' && path == '/auth/login') {
      return _login(request);
    }
    if (method == 'POST' && path == '/auth/register') {
      return _json({'id': '1'}, 201);
    }
    if (method == 'POST' && path == '/auth/refresh') {
      return _refresh(request);
    }
    if (!_isAuthorized(request)) {
      return _json({'message': 'Não autorizado'}, 401);
    }

    if (method == 'GET' && path == '/summary') {
      return _json(_summaryJson());
    }
    if (method == 'GET' && path == '/transactions') {
      return _json(transactions);
    }
    if (method == 'GET' && path == '/me') {
      return _json(_userJson());
    }
    if (method == 'POST' && path == '/recharge') {
      return _recharge(request);
    }
    if (method == 'POST' && path == '/auth/set-password') {
      final body = _body(request);
      final password = '${body['password'] ?? ''}';
      if (password.length < 6) {
        return _json(
          {'message': 'A senha deve ter ao menos 6 caracteres.'},
          400,
        );
      }
      return _json({});
    }
    if (method == 'POST' && path == '/auth/logout') {
      _revoked = true;
      return _json({});
    }

    return _json({'message': 'Rota não encontrada'}, 404);
  }

  http.Response _login(http.Request request) {
    loginAttempts++;
    final body = _body(request);
    final email = '${body['email'] ?? ''}';
    final password = '${body['password'] ?? ''}';
    if (email != userEmail || password != userPassword) {
      return _json({'message': 'E-mail ou senha inválidos'}, 401);
    }
    return _json({
      'token': accessToken,
      'refreshToken': currentRefreshToken,
      'user': _userJson(),
    });
  }

  http.Response _refresh(http.Request request) {
    final body = _body(request);
    final sent = '${body['refreshToken'] ?? ''}';
    if (_revoked || sent != currentRefreshToken) {
      return _json({'message': 'Sessão expirada'}, 401);
    }

    refreshCount++;
    accessToken = 'jwt-test-token-$refreshCount';
    currentRefreshToken = 'refresh-test-token-$refreshCount';
    return _json({
      'token': accessToken,
      'refreshToken': currentRefreshToken,
      'user': _userJson(),
    });
  }

  http.Response _recharge(http.Request request) {
    final rawAmount = _body(request)['amount'];
    final amount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse('$rawAmount') ?? 0;
    if (amount < 1 || amount > 1000) {
      return _json(
        {'message': 'Informe um valor entre R\$ 1,00 e R\$ 1.000,00.'},
        400,
      );
    }

    balance += amount;
    final transaction = {
      'id': '${_nextId++}',
      'description': 'Recarga Pix',
      'amount': amount,
      'type': 'recharge',
      'date': DateTime.now().toUtc().toIso8601String(),
    };
    transactions.insert(0, transaction);
    return _json({
      'balance': _balanceJson(),
      'transaction': transaction,
    }, 201);
  }

  Map<String, dynamic> _summaryJson() => {
        'balance': _balanceJson(),
        'card_status': 'Ativo',
        'card_type': 'Estudantil',
        'holder_name': 'Pedro',
        'card_number': '2026 0010 1001 4821',
      };

  Map<String, dynamic> _balanceJson() => {
        'amount': balance,
        'currency': 'BRL',
      };

  Map<String, dynamic> _userJson() => {
        'id': '1',
        'name': 'Pedro',
        'email': userEmail,
        'cpf': '39053344705',
        'registration': '202600101',
      };

  bool _isAuthorized(http.Request request) {
    if (_revoked) return false;
    for (final entry in request.headers.entries) {
      if (entry.key.toLowerCase() == 'authorization') {
        return entry.value == 'Bearer $accessToken';
      }
    }
    return false;
  }

  Map<String, dynamic> _body(http.Request request) {
    if (request.body.isEmpty) return {};
    final decoded = jsonDecode(request.body);
    return decoded is Map<String, dynamic> ? decoded : {};
  }

  http.Response _json(Object body, [int status = 200]) => http.Response(
        jsonEncode(body),
        status,
        headers: const {'content-type': 'application/json; charset=utf-8'},
      );
}
