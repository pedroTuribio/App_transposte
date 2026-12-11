default:
    @just --list

# Instala dependências do app, do core e do MockServer
setup:
    flutter pub get
    cd server && npm ci

# Roda o app Flutter
app:
    flutter run

# Roda o app no Chrome em uma porta fixa
app-web:
    flutter run -d chrome --web-port=5000

# Sobe o MockServer em modo watch
server:
    cd server && npm run dev

# Remove o banco SQLite local (recria no próximo start)
reset-db:
    rm -f server/data/meu-transporte.db*

# Roda todos os testes
test:
    flutter test
    cd server && npm test

# Roda todos os linters
lint:
    flutter analyze
    cd server && npm run lint

# Formata o código
format:
    dart format lib test packages/core/lib
    cd server && npm run format

# Verifica formatação, lint e testes (mesmo que o CI)
check:
    dart format --output=none --set-exit-if-changed lib test packages/core/lib
    flutter analyze
    flutter test
    cd server && npm run format:check
    cd server && npm run lint
    cd server && npm test

# Ativa o hook de pré-commit do repositório
hooks:
    chmod +x .githooks/pre-commit
    git config core.hooksPath .githooks
    @echo "Hook ativado: .githooks/pre-commit"

# Sobe API + container
up:
    docker compose up --build

# Derruba os containers
down:
    docker compose down

# Acompanha os logs da API
logs:
    docker compose logs -f api
