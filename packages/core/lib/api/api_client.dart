import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/result.dart';
import '../storage/session_storage.dart';

/// "Interceptor": injeta `Authorization: Bearer <token>` em toda requisição.
class BearerTokenClient extends http.BaseClient {
  BearerTokenClient({
    required http.Client inner,
    required Future<String?> Function() tokenProvider,
  })  : _inner = inner,
        _tokenProvider = tokenProvider;

  final http.Client _inner;
  final Future<String?> Function() _tokenProvider;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final token = await _tokenProvider();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers.putIfAbsent('Accept', () => 'application/json');
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

class ApiClient {
  ApiClient({
    required this.baseUrl,
    required SessionStorage storage,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  })  : _storage = storage,
        _client = BearerTokenClient(
          inner: httpClient ?? http.Client(),
          tokenProvider: storage.readToken,
        );

  final String baseUrl;
  final Duration timeout;
  final SessionStorage _storage;
  final BearerTokenClient _client;
  Future<bool>? _refreshing;
  int _tokenVersion = 0;

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  Future<Result<dynamic>> get(String path, {Map<String, String>? query}) =>
      _execute(path, () => _client.get(_uri(path, query)));

  Future<Result<dynamic>> post(String path, {Map<String, dynamic>? body}) =>
      _execute(
        path,
        () => _client.post(
          _uri(path),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(body ?? <String, dynamic>{}),
        ),
      );

  Future<Result<dynamic>> _execute(
    String path,
    Future<http.Response> Function() request, {
    bool canRefresh = true,
  }) async {
    try {
      final tokenVersion = _tokenVersion;
      final response = await request().timeout(timeout);

      if (response.statusCode == 401 && canRefresh && _allowsRefresh(path)) {
        // Outra requisição pode já ter renovado o token enquanto esta
        // aguardava resposta; nesse caso basta repetir a requisição.
        final refreshed =
            _tokenVersion != tokenVersion || await _refreshSession();
        if (refreshed) {
          return await _execute(path, request, canRefresh: false);
        }
      }

      final decoded = _decode(response);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Success<dynamic>(decoded);
      }
      return Failure<dynamic>(AppException(
        _messageFor(response.statusCode, decoded),
        statusCode: response.statusCode,
      ));
    } on TimeoutException {
      return const Failure<dynamic>(AppException(
        'Tempo esgotado. Verifique sua conexão.',
        isNetwork: true,
      ));
    } on http.ClientException {
      return Failure<dynamic>(AppException(
        'Não foi possível conectar ao servidor ($baseUrl).',
        isNetwork: true,
      ));
    } catch (_) {
      return const Failure<dynamic>(
          AppException('Ocorreu um erro inesperado.'));
    }
  }

  bool _allowsRefresh(String path) =>
      !path.startsWith('/auth/login') &&
      !path.startsWith('/auth/register') &&
      !path.startsWith('/auth/refresh');

  /// Garante uma única renovação simultânea para várias requisições 401.
  Future<bool> _refreshSession() {
    final pending = _refreshing;
    if (pending != null) return pending;

    final future = _performRefresh();
    _refreshing = future;
    return future.whenComplete(() => _refreshing = null);
  }

  Future<bool> _performRefresh() async {
    final session = await _storage.readSession();
    final refreshToken = session?.refreshToken ?? '';
    if (session == null || refreshToken.isEmpty) return false;

    try {
      final response = await _client
          .post(
            _uri('/auth/refresh'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(timeout);
      if (response.statusCode != 200) return false;

      final data = _decode(response);
      if (data is! Map<String, dynamic>) return false;

      final token = '${data['token'] ?? data['access_token'] ?? ''}';
      final nextRefresh =
          '${data['refreshToken'] ?? data['refresh_token'] ?? ''}';
      if (token.isEmpty || nextRefresh.isEmpty) return false;

      await _storage.saveSession(
        session.copyWith(token: token, refreshToken: nextRefresh),
      );
      _tokenVersion++;
      return true;
    } catch (_) {
      return false;
    }
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  String _messageFor(int status, dynamic body) {
    if (body is Map<String, dynamic>) {
      final msg = body['message'] ?? body['error'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return switch (status) {
      401 => 'Credenciais inválidas ou sessão expirada.',
      404 => 'Recurso não encontrado.',
      409 => 'Cadastro já existente.',
      >= 500 => 'Servidor indisponível. Tente novamente.',
      _ => 'Falha na requisição ($status).',
    };
  }

  void close() => _client.close();
}
