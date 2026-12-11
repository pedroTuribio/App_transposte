# ADR 0003 — Armazenamento seguro da sessão

- **Status:** aceito
- **Data:** 2026-12-05

## Contexto

O token JWT era salvo no `shared_preferences`, que não é um armazenamento
protegido. Qualquer processo com acesso ao sandbox do app poderia ler o token.

## Decisão

Separar os dados por sensibilidade:

1. **Token, e-mail e CPF** passam a usar `flutter_secure_storage`
   (Keychain no iOS/macOS, Keystore no Android, WebCrypto na web e
   `libsecret` no Linux).
2. **Preferências visuais** (tema, fonte ampliada, alto contraste) continuam no
   `shared_preferences`, pois não são dados sensíveis.
3. **Migração transparente:** ao ler a sessão, um token antigo encontrado no
   `shared_preferences` é movido para o cofre seguro e removido da origem.
4. O plugin é acessado por trás de `SecureKeyValueStore`, permitindo testes
   com um cofre em memória, sem depender de canais nativos.

## Consequências

- O token deixa de ficar em texto claro no armazenamento comum.
- Sessões existentes continuam válidas após a atualização (migração automática).
- Testes de armazenamento seguros são determinísticos e não exigem plugin.
- Requisitos de plataforma: HTTPS/localhost na web e `libsecret` no Linux.
