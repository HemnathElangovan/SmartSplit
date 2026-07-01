# SmartSplit

AI-Powered Shared Expense & UPI Management System.

## Prerequisites

- Java 21+
- Docker & Docker Compose
- Flutter 3.32+ (Dart 3.8+)
- Maven (or use `./mvnw` in `backend/`)

## Quick Start

### 1. Backend

```bash
cp .env.example .env
docker compose up --build
```

API Gateway: `http://localhost:8080`  
Auth Service: `http://localhost:8081`  
MySQL (host): `localhost:3307` (mapped from container 3306)  
Swagger UI: `http://localhost:8080/swagger-ui.html`

### 2. Mobile

```bash
cd mobile/smartsplit_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

Use `http://localhost:8080` for iOS simulator or physical device (same network).

### 3. Test Auth Flow

```bash
curl -X POST http://localhost:8080/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"Password123!","displayName":"Test User"}'
```

## Project Structure

```
SmartSplit/
├── backend/          # Spring Boot microservices
├── mobile/           # Flutter app
├── database/         # Reference SQL migrations
├── docker-compose.yml
└── docs/             # Documentation (future)
```

## Git Branch Strategy

- `main` — production
- `develop` — integration
- `feature/*` — feature branches (`feature/auth`, `feature/groups`, etc.)

## Phase 1 Scope

- User registration, login, logout
- JWT access + refresh tokens
- Forgot/change password
- API Gateway with JWT validation
- Flutter auth screens

## Phase 2 Scope

### Backend Services

| Service | Port | Base Path |
|---------|------|-----------|
| Friend Service | 8086 | `/api/v1/friends` |
| Group Service | 8087 | `/api/v1/groups` |
| Shop Service | 8088 | `/api/v1/shops` |
| Expense Service | 8082 | `/api/v1/expenses` |

All Phase 2 services trust the gateway `X-User-Id` header (`smartsplit.security.mode: gateway-user`).

### Features

- **Friends**: requests, accept/reject, search, list, remove, mutual friends
- **Groups**: CRUD, join/leave, invite, members, roles (OWNER/ADMIN/MEMBER)
- **Shops**: CRUD, search, GPS, UPI/QR, menu categories/items, frequent orders
- **Expenses**: CRUD, duplicate, history, filters, split types (equal, custom, percentage, weighted, item-wise), tax/discount, attachments

### Flutter Modules

- Friends, Groups, Shops, Expenses screens with Riverpod state management
- Material 3 light/dark themes
- GoRouter navigation from home dashboard

### Run Tests

```bash
# Backend (Phase 2 services)
mvn -f backend/pom.xml -pl friend-service,group-service,shop-service,expense-service,common-lib -am test

# Flutter
cd mobile/smartsplit_app && flutter analyze && flutter test
```

### Example Phase 2 API (via gateway)

```bash
# Register and obtain token first, then:
curl http://localhost:8080/api/v1/friends \
  -H "Authorization: Bearer <access_token>"
```

## Phase 3 Scope

### Smart Expense Workflow

Every expense represents a restaurant visit (`shopId` required).

### Backend (expense-service + shop-service extensions)

| Feature | Endpoints |
|---------|-----------|
| Bill preview | `POST /api/v1/expenses/calculate` |
| Recent / timeline | `GET /api/v1/expenses/recent`, `/timeline` |
| Personal balance | `GET /api/v1/balances/personal` |
| Friend balances | `GET /api/v1/balances/friends`, `/friends/{id}` |
| Group balance | `GET /api/v1/balances/groups/{groupId}` |
| Menu CRUD | Category update/delete, `GET /shops/{id}/menu`, `isPopular` flag |

**Bill formula:** `grandTotal = subtotal + tax + serviceCharge + tip - discount`

**Balance engine:** Auto-updates friend, group, and personal balances on expense save/update/delete (no settlement yet).

### Flutter

- Multi-step **Expense Builder** wizard (`/expenses/builder`)
- Live **bill calculator** with split preview
- **Balances** module (`/balances`)
- **Expense timeline** with filters
- Interactive **menu cart** with popular/frequent items

### Run Phase 3 Tests

```bash
mvn -f backend/pom.xml -pl shop-service,expense-service,common-lib -am test
cd mobile/smartsplit_app && flutter analyze && flutter test
```

## License

MIT — see [LICENSE](LICENSE)
