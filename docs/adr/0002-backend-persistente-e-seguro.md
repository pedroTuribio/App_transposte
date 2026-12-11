# ADR 0002 — Backend persistente e seguro

- **Status:** aceito
- **Data:** 2026-12-05

## Contexto

O MockServer era um único `server.js` com dados em memória, senha em SHA-256 e
tokens guardados em um `Map`. Isso funcionava para a demonstração, mas não
representava um backend próximo do mercado.

## Decisão

Reestruturar o MockServer em camadas e adicionar persistência e segurança:

1. **Camadas:** `routes → services → repositories → db`.
2. **Banco:** SQLite via `better-sqlite3`, com schema em `src/db/schema.sql` e
   seed idempotente em `src/db/seed.js`.
3. **Senhas:** hash com `bcryptjs` (substitui SHA-256).
4. **Autenticação:** JWT assinado (`jsonwebtoken`) com `jti` persistido na
   tabela `sessions`, permitindo revogar o token no logout.
5. **Validação:** schemas Zod por rota, retornando `400` com mensagem amigável.
6. **Segurança:** `helmet`, `cors` configurável e `express-rate-limit` em
   `/auth`.
7. **Configuração:** variáveis de ambiente via `dotenv` (`.env.example`).
8. **Documentação:** OpenAPI em `src/docs/openapi.yaml`, servida em `/docs`.
9. **Testes:** `node:test` + Supertest com banco em memória (`DB_PATH=:memory:`).

## Consequências

- Saldo, histórico e sessões **persistem** entre reinícios.
- O contrato com o app Flutter foi preservado (`/auth/*`, `/me`, `/summary`,
  `/transactions`, `/recharge`).
- A documentação interativa fica disponível em `http://localhost:8080/docs`.
- Para resetar os dados, apague `server/data/meu-transporte.db`.
- Próximos passos possíveis: migrações versionadas, PostgreSQL em produção,
  observabilidade (logs estruturados/métricas) e testes de contrato.
