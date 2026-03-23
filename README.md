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

### 4. Start the database

```bash
docker compose up postgres redis -d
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

### Start everything (recommended)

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
```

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
| `frontend/.env.example` | Yes | Safe template — no real credentials |
| `backend/.env` | **No** | Contains `JWT_SECRET`, DB password |
| `frontend/.env` | **No** | May contain environment-specific URLs |
| `docker-compose.yml` | Yes | Dev-only credentials, not used in production |
| `backend/uploads/` | **No** | User-uploaded content |

---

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
| `organiser@gojio.sg` | Organiser | Toa Payoh |
| `alice@example.com` | Participant | Toa Payoh |
| `bob@example.com` | Participant | Bishan |
| `carol@example.com` | Participant | Hougang |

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
