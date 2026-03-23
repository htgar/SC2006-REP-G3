# GoJio Frontend

React + TypeScript + Vite frontend for the GoJio community activity platform.

## Quick Start

```bash
# 1. Install dependencies
npm install

# 2. Start the backend first (see /backend/README.md)

# 3. Start the dev server
npm run dev
# → http://localhost:5173
```

## Project Structure

```
src/
├── components/
│   ├── activities/          # ActivityCard, ActivityMap (Leaflet), FilterPanel
│   ├── common/              # MainLayout, AuthLayout, ProtectedRoute, OrganiserRoute
│   └── ui/                  # shadcn/ui components (Button, Card, Dialog, etc.)
├── contexts/
│   ├── AuthContext.tsx      # JWT session management (login/register/logout)
│   └── SocketContext.tsx    # Socket.io connection + real-time badges
├── pages/
│   ├── LoginPage.tsx        # UC02
│   ├── RegisterPage.tsx     # UC01
│   ├── HomePage.tsx         # Booked / Popular / Upcoming sections
│   ├── ExplorePage.tsx      # UC04/05 — Leaflet map + list + filters
│   ├── ActivityDetailPage.tsx  # UC06/07/08/09 — detail, interest, neighbours
│   ├── MessagesPage.tsx     # UC11/12 — real-time chat via WebSocket
│   ├── NotificationsPage.tsx   # UC13
│   ├── SettingsPage.tsx     # UC03
│   ├── CreateActivityPage.tsx  # UC14 — map coordinate picker
│   ├── EditActivityPage.tsx    # UC15
│   ├── MyActivitiesPage.tsx    # UC15/16 — participant + organiser views
│   └── AnalyticsDashboardPage.tsx  # UC17 — Recharts
├── services/                # All API calls (one file per domain)
├── types/                   # TypeScript types + mapBackendActivity() adapters
└── App.tsx                  # Routes
```

## Design System

Lifted directly from the Figma prototype:
- **Primary colour:** `#5661F6`
- **Background:** `#f5f5f7`
- **Border radius:** `0.625rem`
- **Typography:** System font stack
- All CSS custom properties defined in `src/index.css`

## Routes

| Path | Component | Auth |
|------|-----------|------|
| `/login` | LoginPage | Public |
| `/register` | RegisterPage | Public |
| `/home` | HomePage | Public |
| `/explore` | ExplorePage | Public |
| `/activities/:id` | ActivityDetailPage | Public |
| `/messages` | MessagesPage | 🔒 Login |
| `/notifications` | NotificationsPage | 🔒 Login |
| `/settings` | SettingsPage | 🔒 Login |
| `/activity` | MyActivitiesPage | 🔒 Login |
| `/activity/create` | CreateActivityPage | 🔒 Organiser |
| `/activities/:id/edit` | EditActivityPage | 🔒 Organiser |
| `/analytics` | AnalyticsDashboardPage | 🔒 Organiser |

## Real-time Features

Socket.io events handled in `SocketContext`:
- Badge counts updated on every notification/message/request
- New messages delivered to open chat in `MessagesPage`
- Notification toast via `sonner` when new events arrive

## Test Accounts

After running `npm run db:seed` in the backend:

| Email | Password | Role |
|-------|----------|------|
| organiser@gojio.sg | Password1 | Organiser |
| alice@example.com | Password1 | Participant |
| bob@example.com | Password1 | Participant |
