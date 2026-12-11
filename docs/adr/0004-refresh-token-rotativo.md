# ADR 0004 — Refresh token rotativo

- **Status:** aceito
- **Data:** 2026-12-05

## Contexto

O app usava um único JWT de longa duração (7 dias). Se vazasse, continuaria
válido até expirar, sem forma de renovação segura.

## Decisão

1. O **access token** passa a ter vida curta (padrão `15m`).
2. O login/registro devolve também um **refresh token opaco** aleatório
   (48 bytes, base64url), salvo apenas como hash SHA-256 no SQLite.
3. `POST /auth/refresh` valida o refresh token, **rotaciona** (o anterior deixa
   de funcionar) e devolve um novo par de tokens.
4. A sessão é identificada por `sid` no access token; o `logout` revoga a
   sessão inteira, invalidando access e refresh tokens.
5. O app renova automaticamente ao receber `401`, com deduplicação de
   renovações concorrentes, e persiste o novo par no armazenamento seguro.

## Consequências

- Janela de uso de um access token vazado cai de dias para minutos.
- Refresh token reutilizado é rejeitado após a rotação.
- Bancos existentes recebem as colunas via migração leve em `database.js`.
- Tokens antigos sem `sid` continuam válidos até expirar (compatibilidade).
