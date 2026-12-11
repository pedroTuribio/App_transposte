import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meu_transporte_app/app/secure_session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/in_memory_secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('salva a sessão no cofre seguro e limpa ao sair', () async {
    final secure = InMemorySecureKeyValueStore();
    final storage = SecureSessionStorage(secureStore: secure);

    await storage.saveSession(
      const AuthSession(
        token: 'jwt-token',
        email: 'pedro@gmail.com',
        cpf: '123',
        refreshToken: 'refresh-token',
      ),
    );

    expect(secure.values['session.token'], 'jwt-token');
    expect(secure.values['session.refresh_token'], 'refresh-token');
    expect(secure.values['session.email'], 'pedro@gmail.com');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('session.token'), isFalse);

    final session = await storage.readSession();
    expect(session?.token, 'jwt-token');
    expect(session?.refreshToken, 'refresh-token');
    expect(await storage.readToken(), 'jwt-token');

    await storage.clearSession();
    expect(secure.values.containsKey('session.token'), isFalse);
    expect(secure.values.containsKey('session.refresh_token'), isFalse);
    expect(await storage.readSession(), isNull);
  });

  test('migra token legado do shared_preferences para o cofre seguro',
      () async {
    SharedPreferences.setMockInitialValues({
      'session.token': 'token-legado',
      'session.email': 'pedro@gmail.com',
      'session.cpf': '39053344705',
    });
    final secure = InMemorySecureKeyValueStore();
    final storage = SecureSessionStorage(secureStore: secure);

    expect(await storage.readToken(), 'token-legado');
    expect(secure.values['session.token'], 'token-legado');
    expect(secure.values['session.email'], 'pedro@gmail.com');
    expect(secure.values['session.cpf'], '39053344705');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('session.token'), isFalse);
    expect(prefs.containsKey('session.email'), isFalse);
    expect(prefs.containsKey('session.cpf'), isFalse);
  });

  test('preferências visuais continuam no shared_preferences', () async {
    final storage = SecureSessionStorage(
      secureStore: InMemorySecureKeyValueStore(),
    );

    await storage.saveThemeMode('dark');
    await storage.saveLargeText(true);
    await storage.saveHighContrast(true);

    expect(await storage.readThemeMode(), 'dark');
    expect(await storage.readLargeText(), isTrue);
    expect(await storage.readHighContrast(), isTrue);
  });
}
