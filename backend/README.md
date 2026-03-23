# GoJio Backend API

Node.js + Express + TypeScript backend for the GoJio community activity platform.

## Quick Start

### Prerequisites
- Node.js 18+
- Docker & Docker Compose (for PostgreSQL)
- npm

### 1. Start the Database
```bash
# From the project root
docker compose up postgres redis -d
```

### 2. Install Dependencies
```bash
cd backend
npm install
```

### 3. Set Up Environment
```bash
# .env is pre-configured for local Docker setup
# Edit if needed:
cat .env
```

### 4. Set Up Database
```bash
# Run migrations (creates all tables)
npm run db:migrate

# Or push schema directly (faster for dev)
npm run db:push

# Seed with test data
npm run db:seed
```

### 5. Start the Server
```bash
npm run dev
```

Server runs at **http://localhost:3001**

---

## API Endpoints

### Auth (UC01, UC02)
| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/auth/register` | Register new user |
| POST | `/api/auth/login` | Login |
| POST | `/api/auth/logout` | Logout (requires auth) |

### Users (UC03)
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/users/me` | Get current user |
| PATCH | `/api/users/me/profile` | Update profile |
| PATCH | `/api/users/me/privacy` | Update privacy settings |

### Activities (UC04–06, UC14–16)
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/activities` | Browse/filter activities |
| GET | `/api/activities/:id` | View activity details |
| POST | `/api/activities` | Create activity (Organiser) |
| GET | `/api/activities/organiser/mine` | My activities (Organiser) |
| PATCH | `/api/activities/:id` | Update activity (Organiser) |
| DELETE | `/api/activities/:id` | Delete activity (Organiser) |

**Query params for GET /api/activities:**
- `category` — e.g. SPORTS, CULTURE, ARTS, WELLNESS
- `planningArea` — e.g. "Toa Payoh"
- `radiusKm` — 1, 2, 5 (requires lat/lng)
- `latitude`, `longitude` — user location
- `hasInterestedNeighbours` — true/false
- `sortBy` — popular, upcoming, recent
- `page`, `limit` — pagination

### Connections (UC07–10)
| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/connections/interests/:activityId` | Express interest |
| DELETE | `/api/connections/interests/:activityId` | Withdraw interest |
| GET | `/api/connections/interests/:activityId/status` | Check interest |
| GET | `/api/connections/neighbours/:activityId` | Find neighbours |
| POST | `/api/connections/requests` | Send connection request |
| POST | `/api/connections/requests/broadcast` | Broadcast to all |
| GET | `/api/connections/requests/pending` | Pending requests |
| POST | `/api/connections/requests/:id/accept` | Accept request |
| POST | `/api/connections/requests/:id/decline` | Decline request |
| GET | `/api/connections` | My connections |

### Messages (UC11–12)
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/messages/conversations` | List conversations |
| GET | `/api/messages/unread` | Unread count |
| GET | `/api/messages/:connectionId` | Get messages |
| POST | `/api/messages/:connectionId` | Send message |
| POST | `/api/messages/:connectionId/read` | Mark as read |

### Notifications (UC13)
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/notifications` | Get notifications |
| GET | `/api/notifications/badges` | Badge counts |
| POST | `/api/notifications/:id/read` | Mark as read |
| POST | `/api/notifications/read-all` | Mark all as read |

### Analytics (UC17)
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/analytics/summary` | All activities summary |
| GET | `/api/analytics/:activityId` | Activity analytics |

---

## WebSocket Events

Connect with: `io('http://localhost:3001', { auth: { token: 'Bearer <jwt>' } })`

### Client → Server
| Event | Payload | Description |
|-------|---------|-------------|
| `join:conversation` | `connectionId` | Join a chat room |
| `leave:conversation` | `connectionId` | Leave a chat room |
| `message:send` | `{ connectionId, content }` | Send a message |
| `message:read` | `{ connectionId }` | Mark messages read |
| `typing:start` | `connectionId` | Typing indicator on |
| `typing:stop` | `connectionId` | Typing indicator off |
| `badges:get` | — | Request current badge counts |

### Server → Client
| Event | Payload | Description |
|-------|---------|-------------|
| `message:new` | message object | New message received |
| `message:read` | `{ connectionId, readBy }` | Message read receipt |
| `message:sent` | `{ messageId }` | Delivery confirmation |
| `notification:new` | notification object | New notification |
| `connection:request` | request object | Incoming connection request |
| `connection:response` | `{ requestId, status }` | Request accepted/declined |
| `badge:update` | `{ messages, requests, notifications }` | Badge counts updated |
| `typing:start` | `{ userId, connectionId }` | Someone is typing |
| `typing:stop` | `{ userId, connectionId }` | Stopped typing |

---

## Test Accounts (after seed)

| Email | Password | Role |
|-------|----------|------|
| organiser@gojio.sg | Password1 | Organiser |
| alice@example.com | Password1 | Participant (Toa Payoh) |
| bob@example.com | Password1 | Participant (Bishan) |
| carol@example.com | Password1 | Participant (Hougang) |

---

## Architecture

```
src/
├── config/         # Environment configuration
├── controllers/    # Request handlers (Control Layer)
├── middleware/     # Auth, validation, error handling, upload
├── routes/         # Express route definitions
├── services/       # Business logic (one per domain)
├── utils/          # Prisma client singleton
└── websocket/      # Socket.io event handlers
prisma/
├── schema.prisma   # Database schema (BCE Entity Layer)
└── seed.ts         # Development seed data
```

## BCE Pattern

| Layer | Files | Description |
|-------|-------|-------------|
| **Boundary** | `routes/` | HTTP/WS interfaces |
| **Control** | `controllers/`, `services/`, `middleware/` | Business logic |
| **Entity** | `prisma/schema.prisma`, `utils/prisma.ts` | Data persistence |
