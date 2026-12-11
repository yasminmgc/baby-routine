# Baby Routine

Aplicativo para pais e cuidadores acompanharem a rotina de bebês — alimentação, sono, fraldas, banhos, consultas, vacinas e medicamentos. Suporta múltiplos cuidadores por bebê e notificações push.

## Arquitetura

| Camada | Tecnologia | Diretório |
|--------|-----------|-----------|
| Backend API | Node.js + Express + TypeScript + Prisma | `baby-routine-api/` |
| Mobile App | Flutter + Riverpod + GoRouter | `baby-routine-app/` |
| Banco de dados | PostgreSQL 17 | Container Docker |
| Notificações | Firebase Cloud Messaging (FCM) | — |

## Pré-requisitos

- [Docker](https://www.docker.com/products/docker-desktop/)
- [Node.js](https://nodejs.org/) (ES2020+)
- [Flutter SDK](https://flutter.dev/docs/get-started/install) >= 3.22.0 (Dart >= 3.4.0)
- [Xcode](https://developer.apple.com/xcode/) (para simulador iOS)
- [CocoaPods](https://cocoapods.org/) (`sudo gem install cocoapods` ou `brew install cocoapods`)

## 1. Banco de dados (PostgreSQL via Docker)

```bash
docker run -d \
  --name baby-routine-db \
  -e POSTGRES_PASSWORD=baby123 \
  -e POSTGRES_DB=baby_routine \
  -p 5433:5432 \
  -v baby-routine-pgdata:/var/lib/postgresql/data \
  postgres:17-alpine
```

> **Nota:** usamos a porta **5433** no host para evitar conflito caso já exista um PostgreSQL local na porta 5432.

Comandos úteis:

```bash
docker stop baby-routine-db   # parar
docker start baby-routine-db  # reiniciar
```

## 2. Backend (`baby-routine-api/`)

### 2.1 Variáveis de ambiente

Crie o arquivo `baby-routine-api/.env`:

```env
DATABASE_URL=postgresql://postgres:baby123@localhost:5433/baby_routine
JWT_SECRET=qualquer-string-secreta-aqui
PORT=3000
NODE_ENV=development

# Firebase (obrigatório — use valores do seu projeto Firebase)
FIREBASE_PROJECT_ID=seu-project-id
FIREBASE_CLIENT_EMAIL=seu-client-email
FIREBASE_PRIVATE_KEY="sua-private-key"
```

> **Nota:** sem um projeto Firebase real, o cron job de notificações vai falhar, mas o resto da API funciona normalmente.

### 2.2 Instalar dependências e rodar migrations

```bash
cd baby-routine-api
npm install
npx prisma generate
npx prisma migrate deploy
```

### 2.3 Iniciar o servidor

```bash
npm run dev
```

O backend sobe em `http://localhost:3000` com hot reload. A documentação Swagger fica disponível em `http://localhost:3000/api/v1/docs`.

### 2.4 Verificar

```bash
curl http://localhost:3000/api/v1/health
```

## 3. Frontend Flutter (`baby-routine-app/`)

### 3.1 Verificar ambiente

```bash
flutter doctor
```

Garanta que **Xcode** e **iOS toolchain** estejam com check verde.

### 3.2 Variável de ambiente

Crie o arquivo `baby-routine-app/.env`:

```env
API_BASE_URL=http://localhost:3000/api/v1
```

> **Nota:** `localhost` funciona no simulador iOS. Para Android emulator, use `10.0.2.2` no lugar.

### 3.3 Firebase

Os arquivos `google-services.json` (Android) e `GoogleService-Info.plist` (iOS) já estão no projeto. Se quiser testar sem Firebase, as notificações não funcionam mas o app roda normalmente.

### 3.4 Instalar dependências e gerar código

```bash
cd baby-routine-app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### 3.5 Instalar pods do iOS

```bash
cd ios
pod install
cd ..
```

### 3.6 Rodar no simulador iOS

```bash
open -a Simulator
flutter run
```

Ou para listar e escolher um dispositivo:

```bash
flutter devices
flutter run -d <device-id>
```

## Resumo rápido

```bash
# Terminal 1 — Banco de dados
docker start baby-routine-db

# Terminal 2 — Backend
cd baby-routine-api && npm run dev

# Terminal 3 — App Flutter
cd baby-routine-app && flutter run
```

## Scripts disponíveis

### Backend

| Comando | Descrição |
|---------|-----------|
| `npm run dev` | Servidor com hot reload |
| `npm run build` | Compilar TypeScript |
| `npm start` | Rodar build compilado |
| `npm test` | Rodar todos os testes |
| `npm run test:unit` | Apenas testes unitários |
| `npm run test:integration` | Apenas testes de integração |
| `npm run test:coverage` | Testes com relatório de cobertura |

### Frontend

| Comando | Descrição |
|---------|-----------|
| `flutter run` | Rodar no dispositivo/simulador |
| `flutter test` | Rodar todos os testes |
| `flutter build ios` | Build para iOS |
| `flutter build apk` | Build para Android |

## Estrutura de rotas da API

Todas as rotas ficam sob `/api/v1/`:

| Rota | Descrição |
|------|-----------|
| `GET /health` | Health check |
| `/auth` | Registro e login |
| `/users` | Perfil do usuário |
| `/babies` | CRUD de bebês + gestão de cuidadores |
| `/babies/:babyId/events` | Eventos de rotina |
| `/babies/:babyId/routines` | Configuração de rotinas |
| `/babies/:babyId/reminders` | Lembretes |
| `/babies/:babyId/health` | Registros de saúde |
| `/babies/:babyId/measurements` | Medidas de crescimento |
| `/babies/:babyId/notes` | Anotações |
| `/babies/:babyId/reports` | Relatórios e analytics |
