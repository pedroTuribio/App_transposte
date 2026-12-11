# ADR 0001 — Fundação profissional do projeto

- **Status:** aceito
- **Data:** 2026-12-05

## Contexto

O projeto nasceu como entrega acadêmica: app Flutter + MockServer Node/Express,
dados em memória e validação manual. Após a apresentação, surgiu a meta de
elevar o projeto a um padrão de engenharia mais próximo do mercado, com
automação, padronização e qualidade verificável.

## Decisão

Adotar uma fundação mínima e sustentável antes de evoluir o backend:

1. **CI no GitHub Actions** com dois jobs independentes:
   - Flutter: `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test --coverage`.
   - MockServer: `prettier --check`, `eslint`, `node --test`.
2. **Padronização do MockServer** com ESLint 9 (flat config), Prettier e
   testes de API com o test runner nativo do Node + Supertest.
3. **Dockerização** do MockServer via `Dockerfile` multi-stage e
   `docker-compose.yml`, para subir a API com um comando.
4. **Padronização de editor** com `.editorconfig`, configurações e tarefas do
   VS Code.
5. **Task runner** (`justfile`) com atalhos para setup, testes, lint, check e
   containers.
6. **Versões fixas** em `.tool-versions` (compatível com mise/asdf).
7. **Hook de pré-commit** nativo em `.githooks/pre-commit`, sem dependências
   externas, formatando Dart e rodando lint do servidor.

## Consequências

- O mesmo conjunto de verificações roda localmente (`just check`) e no CI.
- O servidor passa a exportar o app Express, permitindo testes sem abrir porta.
- Docker e `just` são opcionais para contribuir; quando ausentes, os comandos
  equivalentes (`flutter test`, `npm test`, `node server.js`) continuam válidos.
- Próximos passos naturais (fora desta ADR): banco persistente, JWT/bcrypt,
  Swagger, testes de integração do app e build de release.
