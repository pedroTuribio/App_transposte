![CI Status](https://github.com/pedroTuribio/App_transposte/actions/workflows/ci.yml/badge.svg)
![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-22-339933?logo=node.js&logoColor=white)

# Meu Transporte

Aplicativo Flutter para consulta de saldo e movimentações do Cartão de Transporte Público Estudantil, com recarga simulada e suporte. O backend local em Node.js funciona como **MockServer** para testes.

**Versão pública:** `https://pedroturibio.github.io/App_transposte/` (modo local, sem servidor).

Repositórios: [app](https://github.com/pedroTuribio/App_transposte) · [Design System Yellow](https://github.com/pedroTuribio/App_transposte-design_system)

## 1. Design System

O Design System **Yellow** é um pacote separado, consumido pelo app via Git:

```yaml
design_system:
  git:
    url: https://github.com/pedroTuribio/App_transposte-design_system.git
    ref: main
```

- **Tokens:** `YellowColors`, `YellowTypography`, `YellowSpacing`, `YellowShadows`
- **Tema:** `YellowTheme.light` e `YellowTheme.dark`
- **Componentes reutilizáveis:** `YellowButton`, `YellowInput`, `BalanceCard`, `CategoryBadge`, `YellowNavigationBar`, `CpfInputFormatter`

Os tokens e componentes do pacote são usados diretamente nas telas do app; a antiga aba de showcase foi removida da navegação.

## 2. Arquitetura

- **MVVM por cena:** `View → Coordinator → ViewModel → Gateway → API / Storage`.
- **Estado e erros tipados:** `Result<T>`, `HomeStatus` e `LoginMode`.
- **Serviços simulados por trás de interfaces:** `ServerHome`, `ServerLogin`, `ServerProfile`, `ServerSupport` e `ServerSupportChat`.
- **Persistência local:** sessão, tema e chamados de suporte via `SharedPreferences`.
- **Injeção de dependências** em `AppDependencies`, com troca fácil entre API e mocks nos testes.

## 3. Funcionalidades

- **Login:** CPF mapeado internamente para e-mail, com token Bearer.
- **Home:** saldo, cartão, total gasto, última recarga e histórico; **Planejador de saldo** com estimativa de passagens/dias e **alerta de saldo baixo** com recarga sugerida; recargas clicáveis abrem detalhe com valor, método, data e ID, além do atalho para o extrato. Carregamento com **skeleton**, estado **offline** com “Tentar novamente” e feedback de atualização/recarga.
- **Extrato:** tela `/transactions` com filtros por tipo e período, agrupamento por mês, totais de entradas/saídas, estado vazio, detalhe das recargas e **exportação em CSV**.
- **Recarga:** Pix com QR Code simulado ou crédito/débito com máscara e bandeira; conclusão gera comprovante com ID copiável e **compartilhamento**.
- **Perfil:** dados do aluno, tema persistido, **fonte ampliada**, **alto contraste**, **Criar nova senha** (`POST /auth/set-password`) e atalho **Ajuda e suporte**.
- **Suporte:** FAQ, assuntos, abertura de chamado com protocolo, **Meus chamados** persistidos (Aberto → Em análise → Resolvido) e botão **Conversar com atendente** (`/support/chat`) para chat simulado com a atendente Marina. O comprovante e o detalhe de uma recarga têm o atalho **Preciso de ajuda com esta recarga**, que abre o chamado com assunto, mensagem e ID já preenchidos.

## 4. Contas configuradas

O aplicativo realiza login por **CPF**:

| Informação | Pedro | Brunna |
| --- | --- | --- |
| **Login (CPF)** | `390.533.447-05` | `482.915.730-50` |
| **E-mail** | `pedro@gmail.com` | `brunna@gmail.com` |
| **Senha inicial** | `123456` | `123456` |

*(Também há a conta extra de demonstração `123.456.789-09` / `ana@carteira.dev` / `123456`.)*

## 5. Como executar

### MockServer local (Node.js + SQLite — porta padrão `8080`)

Instale as dependências uma vez dentro de `server` (`node_modules` não é versionado).

```bash
cd server
npm install
cp .env.example .env   # opcional: ajuste JWT_SECRET e PORT
npm start
```

- **Documentação interativa (Swagger):** `http://localhost:8080/docs`
- **Banco SQLite:** `server/data/meu-transporte.db` (criado e populado no primeiro start).
- **Autenticação:** JWT curto (padrão `15m`) + **refresh token rotativo**
  (`/auth/refresh`), com revogação de sessão (`/auth/logout`).
- **Segurança:** Helmet, CORS restrito a origens locais (configurável via
  `CORS_ORIGIN`), rate limit, validação com Zod e refresh token salvo apenas
  como hash SHA-256. Em `NODE_ENV=production`, `JWT_SECRET` e `ADMIN_PASSWORD`
  são obrigatórios e não aceitam os padrões de desenvolvimento.
- **Camadas:** `src/routes` → `src/services` → `src/repositories` → `src/db`.

### Painel administrativo

O servidor expõe um painel web em `http://localhost:8080/admin` para ver
**quem entrou** no app. A conta de administrador é criada automaticamente no
seed:

| Informação | Admin |
| --- | --- |
| **E-mail** | `admin@transporte.dev` |
| **Senha** | `admin123` (defina `ADMIN_PASSWORD` para trocar) |

O painel lista usuários (com saldo e papel), estatísticas e o histórico de
logins (data/hora, usuário, CPF, perfil e status da sessão), lendo da tabela
`sessions` do SQLite. Endpoints protegidos (token de admin):
`GET /admin/api/users`, `GET /admin/api/sessions`, `GET /admin/api/stats` e
`POST /admin/api/sessions/:jti/revoke`.

> O painel só enxerga logins feitos **contra o servidor**. A versão pública em
> GitHub Pages roda em **modo local**, então cada navegador guarda os próprios
> dados e não existe registro central de logins.

### Aplicativo Flutter

Plataformas versionadas: `android`, `ios`, `linux` e `web` (`dev.meutransporte.meu_transporte_app`).

```bash
flutter pub get
flutter run
```

Para abrir no Chrome:

```bash
flutter run -d chrome
```

### Modo local (sem servidor)

Use o modo local para rodar o app com contas, saldo e recargas persistidos no
próprio dispositivo, sem API:

```bash
flutter run -d chrome --dart-define=LOCAL_MODE=true
```

No modo local, os dados ficam no `SharedPreferences` (web/desktop) e cada
navegador/dispositivo tem sua própria cópia. As contas demo continuam
disponíveis com a senha `123456`.

### Publicação no GitHub Pages

O workflow `.github/workflows/deploy-web.yml` publica a versão local em
`https://pedroturibio.github.io/App_transposte/` a cada push na `main`. Em
**Settings → Pages**, selecione **GitHub Actions** como origem.

> **Emulador Android:** aponte o endereço do host com:
> `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`

Os tokens da sessão (access e refresh) ficam no **armazenamento seguro** do
dispositivo (`flutter_secure_storage`), com migração automática de sessões
antigas. O app renova o access token automaticamente ao receber `401`. No
Chrome, use `localhost` (contexto seguro); no Linux, o plugin usa `libsecret`.

Os dados agora ficam no SQLite e **persistem** entre reinícios do MockServer. Para resetar, apague `server/data/meu-transporte.db`.

## 6. Desenvolvimento profissional

A fundação padroniza execução local, pré-commit e CI (GitHub Actions).

### Comandos rápidos com `just`

```bash
just setup     # dependências do app + MockServer
just server    # MockServer em modo watch
just app       # app Flutter
just test      # testes do app e da API
just lint      # flutter analyze + ESLint
just format    # Dart formatter + Prettier
just check     # roda exatamente o que o CI roda
just up        # API em container (Docker Compose)
just down      # derruba os containers
just logs      # logs da API
```

> `just`, Docker e mise/asdf são opcionais; sem eles, use os comandos diretos abaixo.

### Sem `just`

```bash
# MockServer
cd server
npm ci
npm run dev        # modo watch
npm run lint
npm test

# App
flutter pub get
flutter analyze
flutter test
dart format --output=none --set-exit-if-changed lib test packages/core/lib
```

### Docker

Defina `JWT_SECRET` e `ADMIN_PASSWORD` antes de subir (o servidor falha em
`NODE_ENV=production` se usar os valores padrão de desenvolvimento):

```bash
export JWT_SECRET="$(openssl rand -hex 32)"
export ADMIN_PASSWORD="$(openssl rand -hex 16)"
docker compose up --build   # API em http://localhost:8080
docker compose down
```

### Hook de pré-commit

```bash
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit
```

### Padrões e versões

- **CI:** `.github/workflows/ci.yml` com jobs separados para Flutter e MockServer,
  cobertura mínima de 75% (`tool/check_coverage.dart`) e upload do `lcov.info`.
- **Versões fixas:** Node 22 LTS e Flutter 3.50.1 em `.tool-versions` (mise/asdf).
- **Editor:** `.editorconfig`, `.vscode/settings.json`, `launch.json` e `tasks.json`.
- **Segurança do app:** access token, refresh token, e-mail e CPF no
  `flutter_secure_storage` (Keychain/Keystore/WebCrypto); preferências visuais
  seguem no `shared_preferences`.
- **Renovação de sessão:** `ApiClient` detecta `401`, renova uma única vez por
  vez, repete a requisição e persiste o par rotacionado.
- **UX de rede:** skeleton na Home, distinção entre erro genérico e sem
  conexão, aviso de dados anteriores ao falhar uma atualização e confirmação
  visual de atualização/recarga.
- **Decisões registradas:**
  - `docs/adr/0001-fundacao-profissional.md`
  - `docs/adr/0002-backend-persistente-e-seguro.md`
  - `docs/adr/0003-armazenamento-seguro-de-sessao.md`
  - `docs/adr/0004-refresh-token-rotativo.md`

## 7. Validação

```bash
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart coverage/lcov.info 75
cd server && npm test
```

Última execução: **29 testes do app** (83,9% de cobertura) e **16 testes da API**, incluindo fluxos de integração, armazenamento seguro, UX, modo local e painel admin, com `flutter analyze` sem erros nem warnings.
