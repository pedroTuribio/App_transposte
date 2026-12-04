# Meu Transporte

Aplicativo Flutter para consulta de saldo e movimentações do Cartão de Transporte Público Estudantil, com recarga simulada e suporte. O backend local em Node.js funciona como **MockServer** para testes.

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

A aba **Design System** (*showcase*) fica na navegação inferior e apresenta tokens, tipografia, sombras, botões, inputs, badges e o `BalanceCard`.

## 2. Arquitetura

- **MVVM por cena:** `View → Coordinator → ViewModel → Gateway → API / Storage`.
- **Estado e erros tipados:** `Result<T>`, `HomeStatus` e `LoginMode`.
- **Serviços simulados por trás de interfaces:** `ServerHome`, `ServerLogin`, `ServerProfile`, `ServerSupport` e `ServerSupportChat`.
- **Persistência local:** sessão, tema e chamados de suporte via `SharedPreferences`.
- **Injeção de dependências** em `AppDependencies`, com troca fácil entre API e mocks nos testes.

## 3. Funcionalidades

- **Login:** CPF mapeado internamente para e-mail, com token Bearer.
- **Home:** saldo, cartão, total gasto, última recarga e histórico; recargas clicáveis abrem detalhe com valor, método, data e ID, além do atalho para o extrato.
- **Extrato:** tela `/transactions` com filtros por tipo e período, agrupamento por mês, totais de entradas/saídas, estado vazio e detalhe das recargas.
- **Recarga:** Pix com QR Code simulado ou crédito/débito com máscara e bandeira; conclusão gera comprovante com ID copiável.
- **Perfil:** dados do aluno, tema persistido, **Criar nova senha** (`POST /auth/set-password`) e atalho **Ajuda e suporte**.
- **Suporte:** FAQ, assuntos, abertura de chamado com protocolo, **Meus chamados** persistidos (Aberto → Em análise → Resolvido) e botão **Conversar com atendente** (`/support/chat`) para chat simulado com a atendente Marina. O comprovante e o detalhe de uma recarga têm o atalho **Preciso de ajuda com esta recarga**, que abre o chamado com assunto, mensagem e ID já preenchidos.
- **Showcase:** vitrine do Design System na aba **Design System**.

## 4. Contas configuradas

O aplicativo realiza login por **CPF**:

| Informação | Pedro | Brunna |
| --- | --- | --- |
| **Login (CPF)** | `390.533.447-05` | `482.915.730-50` |
| **E-mail** | `pedro@gmail.com` | `brunna@gmail.com` |
| **Senha inicial** | `123456` | `123456` |

*(Também há a conta extra de demonstração `123.456.789-09` / `ana@carteira.dev` / `123456`.)*

## 5. Como executar

### MockServer local (Node.js — porta padrão `8080`)

Instale as dependências uma vez dentro de `server` (`node_modules` não é versionado).

```bash
cd server
npm install
node server.js
```

### Aplicativo Flutter

```bash
flutter pub get
flutter run
```

Para abrir no Chrome:

```bash
flutter run -d chrome
```

> **Emulador Android:** aponte o endereço do host com:
> `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`

O MockServer mantém os dados em memória; ao reiniciar o processo, saldo e histórico voltam ao estado inicial.

## 6. Validação

```bash
flutter analyze
flutter test
```

Última execução: **13 testes aprovados** e `flutter analyze` sem erros nem warnings.
