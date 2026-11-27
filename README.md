# Meu Transporte

Aplicativo Flutter para consulta de saldo e movimentações do Cartão de Transporte Público Estudantil, acompanhado de um servidor Node.js local para testes.

## 1. Design System

O Design System (**Yellow**) está implementado em [`packages/design_system/`](packages/design_system/lib/design_system.dart) e é utilizado diretamente nas telas de Login, Cartão (Home), Perfil e no showcase do Design System:

- **Tokens:** `YellowColors`, `YellowTypography`, `YellowSpacing`, `YellowShadows`
- **Tema:** `YellowTheme.light` e `YellowTheme.dark`
- **Componentes reutilizáveis:** `YellowButton`, `YellowInput`, `BalanceCard`, `CategoryBadge`, `YellowNavigationBar`, `CpfInputFormatter`

A aba **Design System** (*showcase*) está disponível na navegação inferior e apresenta tokens, tipografia, sombras, botões, inputs, badges e o `BalanceCard`.

## 2. Contas configuradas

O aplicativo realiza login por **CPF** (mapeado automaticamente para o e-mail no backend local):

| Informação | Pedro | Brunna |
| --- | --- | --- |
| **Login (CPF)** | `390.533.447-05` | `482.915.730-50` |
| **E-mail** | `pedro@gmail.com` | `brunna@gmail.com` |
| **Senha inicial** | `123456` | `123456` |

*(Também há a conta extra de demonstração `123.456.789-09` / `ana@carteira.dev` / `123456`.)*

## 3. Como executar

### Backend local (Node.js — porta padrão `8080`)

```bash
cd server
node server.js
```

### Aplicativo Flutter

```bash
flutter pub get
flutter run
```

> **Emulador Android:** aponte o endereço do host com:
> `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`
