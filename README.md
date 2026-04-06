# GoJio

A community activity discovery platform for Singapore. GoJio lets residents browse local activities, connect with neighbours who share the same interests, and chat in real-time group conversations tied to each activity.

---

## Table of Contents

- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Running the App](#running-the-app)
- [Environment Variables](#environment-variables)
- [Deployment Targets](#deployment-targets)
- [Database](#database)
- [API Overview](#api-overview)
- [Test Accounts](#test-accounts)
- [Features](#features)

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | React 18, TypeScript, Vite, Tailwind CSS, shadcn/ui |
| Backend | Node.js, Express, TypeScript |
| ORM | Prisma 5 |
| Database | PostgreSQL 15 + PostGIS |
| Cache | Redis 7 |
| Real-time | Socket.io |
| Auth | JWT (bcrypt, 10 rounds) |
| Monorepo | npm workspaces |

---

## Project Structure

```
SWEDraft/
├── backend/                  # Express API + Prisma
│   ├── prisma/
│   │   ├── schema.prisma     # 15 models, PostGIS extensions
│   │   └── seed.ts           # Dev seed data
│   └── src/
│       ├── controllers/      # Request handlers
│       ├── services/         # Business logic
│       ├── routes/           # REST routes
│       ├── middleware/        # Auth, validation, error handling
│       ├── websocket/        # Socket.io event handlers
│       └── types/            # Shared enum definitions
│
├── frontend/                 # React SPA
│   └── src/
│       ├── components/       # Reusable UI components
│       ├── contexts/         # AuthContext, SocketContext
│       ├── pages/            # Page-level components
│       ├── services/         # API client modules
│       └── types/            # Frontend type definitions
│
├── shared/                   # Shared types between frontend and backend
├── docker-compose.yml        # PostgreSQL + Redis
└── package.json              # Workspace root
```

---

## Prerequisites

- [Node.js 18+](https://nodejs.org/)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- npm 9+ (included with Node.js)

---

## Setup

### 1. Clone the repository

```bash
git clone <repo-url>
cd SWEDraft
```

### 2. Install dependencies

Run this once from the repo root. It installs all workspace packages and automatically generates the Prisma client.

```bash
npm install
```

### 3. Configure environment variables

```bash
cp backend/.env.example backend/.env
cp frontend/.env.example frontend/.env
```

> **Note:** `.env` files are excluded from version control. They are never committed to the repository. See [Environment Variables](#environment-variables) for a full description of every variable.

### 4. Start infra (Postgres + Redis)

```bash
npm run infra:up
```

Wait a few seconds for PostgreSQL to finish initialising before the next step.

### 5. Run database migrations

```bash
npm run db:push
```

### 6. Seed test data

```bash
npm run db:seed
```

---

## Running the App

### Fastest start (recommended)

```bash
npm run dev:quick
```

This will:
- create missing `.env` files from examples
- start Docker infra (Postgres + Redis)
- push Prisma schema
- seed test data
- start backend + frontend

### Normal start

```bash
npm run dev
```

This starts both the backend and frontend concurrently.

| Service | URL |
|---|---|
| Frontend | http://localhost:5173 |
| Backend API | http://localhost:3001 |
| Health check | http://localhost:3001/health |

### Start services individually

```bash
npm run dev:backend    # backend only → http://localhost:3001
npm run dev:frontend   # frontend only → http://localhost:5173
npm run dev:docker-backend  # backend in docker + frontend local
```

### SG Culture Pass scraper (Playwright)

```bash
cd backend
npm install
npm run playwright:install
npm run scrape:culturepass
```

For server-side automated sync, keep `CULTUREPASS_USE_PLAYWRIGHT=true` in `backend/.env` and trigger sync from Admin UI (`/admin/events`) or scheduled sync.

### Eventbrite scraper (Playwright)

```bash
cd backend
npm install
npm run playwright:install
npm run scrape:eventbrite
```

For server-side automated sync, keep `EVENTBRITE_USE_PLAYWRIGHT=true` in `backend/.env` and trigger sync from Admin UI (`/admin/events`) or scheduled sync.

### VisitSingapore scraper

```bash
cd backend
npm install
npm run scrape:visitsingapore
```

### The Kallang scraper

```bash
cd backend
npm install
npm run scrape:kallang
```

### Esplanade scraper

```bash
cd backend
npm install
npm run scrape:esplanade
```

If you run backend in Docker (`npm run dev:docker-backend`), Playwright browser binaries are already included in the backend image (`backend/Dockerfile.dev`), so no manual browser install is needed.

---

## Environment Variables

`.env` files are **not committed to the repository**. Create them by copying the provided examples:

```bash
cp backend/.env.example backend/.env
cp frontend/.env.example frontend/.env
```

---

### `backend/.env`

```env
# PostgreSQL connection string
# Format: postgresql://<user>:<password>@<host>:<port>/<database>?schema=public
DATABASE_URL="postgresql://gojio:gojio_password@localhost:5432/gojio_db?schema=public"

# JWT — use a long random string in production (min. 32 characters)
# Generate one with: node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
JWT_SECRET="change-this-to-a-random-secret-in-production"
JWT_EXPIRES_IN="30m"

# Server
PORT=3001
NODE_ENV=development

# Allowed CORS origin (set to your frontend URL)
FRONTEND_URL="http://localhost:5173"

# File uploads
UPLOAD_DIR="./uploads"
MAX_FILE_SIZE=5242880

# Redis (optional for local dev — required in production for session management)
# REDIS_URL="redis://localhost:6379"
```

| Variable | Required | Description |
|---|---|---|
| `DATABASE_URL` | Yes | PostgreSQL connection string |
| `JWT_SECRET` | Yes | Secret used to sign JWTs — **must be changed in production** |
| `JWT_EXPIRES_IN` | No | Token expiry (default `30m`) |
| `PORT` | No | API port (default `3001`) |
| `NODE_ENV` | No | `development` or `production` |
| `FRONTEND_URL` | Yes | CORS allowed origin |
| `UPLOAD_DIR` | No | Path for uploaded files (default `./uploads`) |
| `MAX_FILE_SIZE` | No | Max upload size in bytes (default `5242880` = 5 MB) |
| `REDIS_URL` | No | Redis connection string — required in production |
| `RESEND_API_KEY` | No | Enables OTP email delivery via Resend (falls back to console if missing) |
| `RESEND_FROM_EMAIL` | No | Sender email for Resend (must be verified sender/domain for production) |
| `RESEND_FROM_NAME` | No | Sender display name (default `GoJio`) |
| `RESEND_TIMEOUT_MS` | No | Resend request timeout in milliseconds (default `8000`) |
| `RESEND_MAX_RETRIES` | No | Retry count for Resend send failures (default `2`) |
| `OTP_IP_WINDOW_SECONDS` | No | IP rate-limit window for OTP endpoints (default `300`) |
| `OTP_IP_MAX_LOGIN_ATTEMPTS` | No | Max `/auth/login` attempts per IP per window (default `10`) |
| `OTP_IP_MAX_VERIFY_ATTEMPTS` | No | Max `/auth/login/verify-otp` attempts per IP per window (default `20`) |
| `OTP_IP_MAX_RESEND_ATTEMPTS` | No | Max `/auth/login/resend-otp` attempts per IP per window (default `8`) |
| `CULTUREPASS_USE_PLAYWRIGHT` | No | Use browser-based scraping for SG Culture Pass during sync (default `true`) |
| `CULTUREPASS_MAX_EVENTS` | No | Maximum events captured per scrape run (default `300`) |
| `CULTUREPASS_HEADLESS` | No | Run Playwright in headless mode (default `true`) |
| `EVENTBRITE_USE_PLAYWRIGHT` | No | Use browser-based scraping for Eventbrite during sync (default `true`) |
| `EVENTBRITE_MAX_EVENTS` | No | Maximum events captured per scrape run (default `300`) |
| `EVENTBRITE_HEADLESS` | No | Run Playwright in headless mode (default `true`) |
| `VISITSINGAPORE_MAX_EVENTS` | No | Maximum events captured from VisitSingapore per scrape run (default `200`) |
| `KALLANG_MAX_EVENTS` | No | Maximum events captured from The Kallang per scrape run (default `120`) |
| `ESPLANADE_MAX_EVENTS` | No | Maximum events captured from Esplanade per scrape run (default `120`) |

---

### `backend/.env.docker`

Use this file for Docker-only overrides. This avoids duplicating all env vars in `docker-compose.yml` while still letting container networking work.

```env
DATABASE_URL="postgresql://gojio:gojio_password@postgres:5432/gojio_db?schema=public"
REDIS_URL="redis://redis:6379"
PORT=3001
NODE_ENV=development
FRONTEND_URL="http://localhost:5173"
UPLOAD_DIR="/app/uploads"
```

The backend service loads envs in this order:
1. `backend/.env`
2. `backend/.env.docker` (overrides only Docker-specific values)

This means secrets like `RESEND_API_KEY` stay in `backend/.env`, while Docker hostnames (`postgres`, `redis`) live in `backend/.env.docker`.

---

### `frontend/.env`

```env
# Base URL of the backend API (no trailing slash)
VITE_API_URL="http://localhost:3001/api"
```

| Variable | Required | Description |
|---|---|---|
| `VITE_API_URL` | Yes | Backend API base URL |

---

### Generating a secure `JWT_SECRET`

```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

Paste the output as the value of `JWT_SECRET` in `backend/.env`.

---

### What is and isn't committed

| File | Committed | Reason |
|---|---|---|
| `backend/.env.example` | Yes | Safe template — no real credentials |
| `backend/.env.docker.example` | Yes | Docker-specific safe overrides |
| `frontend/.env.example` | Yes | Safe template — no real credentials |
| `backend/.env` | **No** | Contains `JWT_SECRET`, DB password |
| `backend/.env.docker` | **No** | Local Docker override values |
| `frontend/.env` | **No** | May contain environment-specific URLs |
| `docker-compose.yml` | Yes | Service topology and local overrides |
| `backend/uploads/` | **No** | User-uploaded content |

---

## Deployment Targets

Production deployment files are under `deploy/`.

```bash
# First-time setup: create env files from examples
npm run deploy:env:setup
```

### Target 1 — Cloudflare Pages frontend + backend through Tailscale Funnel

1. Build/deploy frontend in Cloudflare Pages from `frontend/`.
2. Set Pages env variable `VITE_API_URL` to your Funnel URL, e.g. `https://<funnel-domain>/api`.
3. On backend host, configure `deploy/env/backend.common.env` and `deploy/env/backend.funnel.env`.
4. Start stack:

```bash
npm run deploy:funnel:up
```

Expose backend via Tailscale Funnel to the backend host/port from `backend.funnel.env`.

### Target 2 — Intranet-only VPS full Docker stack (backup)

1. Configure `deploy/env/backend.common.env` and `deploy/env/backend.vps.env`.
2. Bind frontend on all VPS interfaces in `backend.vps.env` (`VPS_FRONTEND_BIND_IP=0.0.0.0`) unless you intentionally restrict it.
3. Start stack:

```bash
npm run deploy:vps:up
```

This target serves frontend from Docker Nginx and proxies `/api`, `/socket.io`, and `/uploads` to the backend container.

### Deployment env files

- `deploy/env/backend.common.env`: shared backend + DB/Redis env values.
- `deploy/env/backend.funnel.env`: Funnel-only overrides (`FRONTEND_URL`, backend bind/port).
- `deploy/env/backend.vps.env`: VPS-only overrides (`FRONTEND_URL`, backend/frontend bind/port, `VPS_VITE_API_URL`).

### Stop stacks

```bash
npm run deploy:funnel:down
npm run deploy:vps:down
```

## Database

### Available scripts

```bash
npm run db:push       # Push schema changes to the database
npm run db:migrate    # Create a new migration
npm run db:generate   # Regenerate the Prisma client
npm run db:seed       # Seed development data
```

### Schema overview

15 models across three domains:

- **Users & Auth** — `User`, `UserSession`
- **Activities** — `Activity`, `ActivityImage`, `Interest`
- **Social** — `ConnectionRequest`, `Connection`, `ConnectionMember`
- **Messaging** — `Message`, `MessageReceipt`, `Notification`
- **Data Sync** — `DataSource`, `ActivityImportRecord`, `SyncLog`, `AnalyticsSnapshot`

---

## API Overview

All endpoints are prefixed with `/api`.

| Resource | Base path |
|---|---|
| Auth | `/api/auth` |
| Users | `/api/users` |
| Activities | `/api/activities` |
| Connections & Interests | `/api/connections` |
| Messages | `/api/messages` |
| Notifications | `/api/notifications` |
| Analytics | `/api/analytics` |
| Data Sync | `/api/datasync` |

### WebSocket events (Socket.io)

| Event | Direction | Description |
|---|---|---|
| `join:conversation` | Client → Server | Join a chat room |
| `message:send` | Client → Server | Send a message |
| `message:new` | Server → Client | New message received |
| `message:read` | Client → Server | Mark messages as read |
| `notification:new` | Server → Client | New notification |
| `badge:update` | Server → Client | Unread badge counts |
| `typing:start/stop` | Client → Server | Typing indicator |

---

## Test Accounts

All accounts use the password **`Password1`**.

| Email | Role | Planning Area |
|---|---|---|
| `organiser@gojio.sg` | Admin | Toa Payoh |
| `alice@example.com` | User | Toa Payoh |
| `bob@example.com` | User | Bishan |
| `carol@example.com` | User | Hougang |

---

## Features

- **Activity discovery** — browse and filter community activities by category, location, and date
- **Interest & matching** — express interest in activities; get matched with neighbours in the same planning area
- **Group chats** — a group conversation is automatically created for each activity when the first user registers interest; the organiser and all interested participants are added automatically
- **Private messaging** — send and accept connection requests for 1-on-1 chats
- **Real-time updates** — messages and notifications delivered via WebSocket
- **Organiser tools** — create, edit, and delete activities; view attendance analytics
- **Government data sync** — daily background job pulls activity data from data.gov.sg APIs
- **Location privacy** — only planning area is shared, never exact coordinates
