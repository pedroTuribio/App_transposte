import 'package:meu_transporte_app/app/secure_key_value_store.dart';

/// Cofre seguro em memória para testes, sem depender de plugin nativo.
class InMemorySecureKeyValueStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}
