# Lost and Found — Architecture Document

> **Last Updated:** 22 February 2026
> **Status:** Active — MVP Development Phase

---

## 1. Project Overview

**Lost and Found** is a privacy-first, AI-powered campus Lost & Found system that replaces delayed WhatsApp-based announcements with private, automated item matching. Students report lost items via text descriptions and optional photos; finders upload found item photos and hand items to campus security. Once security confirms physical custody, the AI matching engine activates — using CLIP multimodal embeddings and a Logistic Regression re-ranker to compute match probability. Only high-confidence owners receive private notifications, eliminating false claims and public exposure.

**Target Audience:** Students, campus security officers, and system administrators at SLIIT campus.

**Core Problem:** The legacy process depends on a single person (Mr. Vindana) sending WhatsApp broadcasts. Items go unclaimed for days or weeks, and public announcements invite false claimants.

**Deployment Model:** Cloud-hosted on free tiers — Vercel (frontend), Railway (backend), Render (AI service), Supabase (PostgreSQL). Accessible as a mobile-responsive web application (no app store install required).

---

## 2. Core Technology Stack

| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| Frontend | React + Vite | React 18.3 / Vite 5.4 | Mobile-responsive SPA |
| Styling | Vanilla CSS | — | Mobile-first responsive design with design tokens |
| Backend API | Spring Boot (Java) | 3.x / Java 17 | REST API, RBAC, business logic orchestration |
| AI Service | Python FastAPI | 0.111 | CLIP embeddings, vector retrieval, re-ranking |
| Database | PostgreSQL + pgvector | PG 16 / pgvector 0.2 | Relational data + vector similarity search (HNSW) |
| ML Model | scikit-learn | 1.5 | Logistic Regression re-ranker |
| AI Embeddings | CLIP (HuggingFace) | ViT-B/32 | Multimodal image + text embeddings |
| Image Storage | Cloudinary | Free tier | CDN-delivered image hosting |
| Charts | Chart.js + react-chartjs-2 | 4.4 / 5.2 | Analytics dashboard visualizations |
| HTTP Client | Axios | 1.7 | Frontend → Backend API calls |
| Auth | JWT (JSON Web Tokens) | — | Stateless authentication |
| DevOps | Docker Compose | 3.8 | Local multi-service orchestration |
| Font | Inter (Google Fonts) | — | UI typography |

---

## 3. Directory Structure

```
Lost_and_Found/
├── .github/
│   └── CODEOWNERS                    🔗 PR review rules for shared files
├── .gitignore                        🔗 Root-level ignores (all tiers)
├── README.md                         🔗 Project overview + quick start
├── docker-compose.yml                🔗 Local dev orchestration (Postgres, all services)
├── api-contract.md                   🔗 Cross-tier API endpoint specification
├── architecture.md                   🔗 This file — system architecture reference
├── AGENTS.md                         🔗 AI agent coding rules and conventions
│
├── frontend/                         ── React + Vite (Frontend Dev) ──
│   ├── .env.example                  🔗 Environment template
│   ├── package.json                  🔗 Dependencies + scripts
│   ├── vite.config.js                   Vite config + backend proxy
│   ├── index.html                       SPA entry point (Inter font, meta tags)
│   ├── public/                          Static assets (favicon, manifest)
│   └── src/
│       ├── main.jsx                  🔗 App bootstrap (providers + router)
│       ├── App.jsx                   🔗 Top-level layout wrapper
│       ├── assets/
│       │   ├── design-system.css     🔗 Color tokens, typography, spacing
│       │   ├── global.css               Base resets + body styles
│       │   └── images/                  Logo, hero illustrations
│       ├── components/                  Reusable UI atoms (24 components)
│       ├── pages/
│       │   ├── auth/                    Login, Register
│       │   ├── student/                 Student dashboard + forms
│       │   ├── security/                Security officer queues
│       │   ├── admin/                   Admin panels
│       │   ├── analytics/               Charts + KPI dashboard
│       │   └── notifications/           Notification center
│       ├── router/
│       │   ├── AppRouter.jsx         🔗 Top-level router (imports sub-routers)
│       │   ├── authRoutes.jsx           Auth routes
│       │   ├── studentRoutes.jsx        Student routes
│       │   ├── securityRoutes.jsx       Security routes
│       │   ├── adminRoutes.jsx          Admin routes
│       │   ├── analyticsRoutes.jsx      Analytics routes
│       │   └── notificationRoutes.jsx   Notification routes
│       ├── services/                    API call layer (Axios) — 11 service files
│       ├── context/
│       │   ├── AuthContext.jsx       🔗 JWT + user state (used everywhere)
│       │   └── NotificationContext.jsx  Notification state
│       ├── hooks/                       Custom hooks (useAuth, useDebounce, etc.)
│       └── utils/
│           ├── constants.js          🔗 Shared enums (roles, statuses, categories)
│           ├── formatters.js            Date/time formatting
│           └── validators.js            Form input validation
│
├── backend/                          ── Spring Boot (Backend Dev) ──
│   ├── .env.example                  🔗 Environment template
│   ├── pom.xml                       🔗 Maven dependencies
│   ├── Dockerfile                       Railway container build
│   └── src/main/
│       ├── resources/
│       │   ├── application.yml       🔗 Central Spring config
│       │   ├── application-dev.yml      Dev profile overrides
│       │   └── application-prod.yml     Prod profile overrides
│       └── java/com/campusfind/
│           ├── CampusfindApplication.java  Spring Boot main entry
│           ├── config/                  SecurityConfig, CorsConfig, CloudinaryConfig, WebConfig
│           ├── model/                   8 JPA entities + 6 enums
│           ├── dto/
│           │   ├── request/             7 request DTOs
│           │   └── response/            10 response DTOs
│           ├── repository/              8 Spring Data JPA repositories
│           ├── service/                 13 business logic services
│           ├── controller/              11 REST controllers
│           ├── security/                JWT provider, filter, UserDetailsService
│           ├── exception/               GlobalExceptionHandler + custom exceptions
│           └── util/
│               ├── AppConstants.java 🔗 Shared constants
│               └── DateTimeUtils.java   IST timezone helpers
│
└── ai-service/                       ── Python FastAPI (AI Engineer) ──
    ├── .env.example                  🔗 Environment template
    ├── requirements.txt              🔗 Python dependencies
    ├── Dockerfile                       Render container build
    └── app/
        ├── main.py                   🔗 FastAPI app entry + route registration
        ├── config.py                 🔗 Pydantic BaseSettings
        ├── routers/                     3 route modules (embed, match, health)
        ├── services/                    6 AI services (1 per team member)
        │   ├── image_embedding_service.py    Member 1: CLIP image encoder
        │   ├── text_embedding_service.py     Member 2: CLIP text encoder
        │   ├── vector_retrieval_service.py   Member 3: pgvector Top-K
        │   ├── reranker_service.py           Member 4: Logistic Regression
        │   ├── threshold_service.py          Member 5: Confidence bands
        │   └── matching_orchestrator.py   🔗 End-to-end pipeline
        ├── models/                      Pre-trained model weights (.pt, .pkl)
        ├── schemas/                     Pydantic request/response models
        ├── utils/                       Image processing, text cleaning, similarity
        ├── db/                          Database connection + pgvector operations
        ├── scripts/                     Training, evaluation, bulk embedding scripts
        └── tests/                       Unit + integration tests
```

> 🔗 = Shared/config file — changes require team coordination. See `.github/CODEOWNERS`.

---

## 4. Data Flow & State Management

### Request Lifecycle

```
┌──────────┐       ┌──────────────────┐       ┌────────────────────┐       ┌──────────────────┐
│          │ HTTP  │                  │ HTTP  │                    │  SQL  │                  │
│  User    │──────▶│  React Frontend  │──────▶│  Spring Boot API   │──────▶│  PostgreSQL      │
│ (Browser)│◀──────│  (Vite :3000)    │◀──────│  (Java :8080)      │◀──────│  + pgvector      │
│          │  JSON │                  │  JSON │                    │       │  (Supabase)      │
└──────────┘       └──────────────────┘       └────────┬───────────┘       └──────────────────┘
                                                       │ ▲
                                                  HTTP │ │ JSON
                                                       ▼ │
                                              ┌────────────────────┐
                                              │  FastAPI AI Service │
                                              │  (Python :8000)     │
                                              │                     │
                                              │  CLIP → Embed       │
                                              │  pgvector → Retrieve│
                                              │  LR → Re-rank       │
                                              └────────────────────┘
```

### Detailed Flow: Found Item → Match → Claim

```
1. Finder uploads photo        → Frontend → POST /api/found-items → Backend saves to DB + Cloudinary
2. Finder hands item to desk   → Security → POST /api/custody/confirm → Status: IN_SECURITY_CUSTODY
3. Backend calls AI service    → POST http://ai-service:8000/embed/image → CLIP encodes → vector stored in pgvector
4. If open lost tickets exist  → POST http://ai-service:8000/match → embed → retrieve → re-rank → P(match)
5. If P(match) ≥ 0.90         → Backend creates match record → sends in-app notification to owner only
6. Owner taps notification     → sees blurred preview → clicks "Submit Claim Request"
7. Security approves claim     → PUT /api/claims/{id}/approve → generates CLM-YYYY-XXXXX → wallet returned
```

### Frontend State Management

| Mechanism | Scope | Used For |
|-----------|-------|----------|
| `AuthContext` (React Context) | Global | JWT token, user object, role, login/logout |
| `NotificationContext` (React Context) | Global | Unread count, notification list |
| Component local state (`useState`) | Per-component | Form inputs, UI toggle states |
| URL params (`useParams`) | Per-route | Match ID, claim ID, report ID |

### Core Database Entities

| Entity | Related To | Relationship |
|--------|-----------|-------------|
| `users` | `lost_tickets`, `found_items`, `claims`, `notifications`, `audit_logs` | One-to-Many |
| `lost_tickets` | `users` (owner), `matches` | Many-to-One, One-to-Many |
| `found_items` | `users` (finder), `users` (custody_confirmed_by), `matches` | Many-to-One, One-to-Many |
| `embeddings` | `lost_tickets` or `found_items` (polymorphic via `entity_type`) | Many-to-One |
| `matches` | `lost_tickets`, `found_items`, `claims`, `notifications` | Many-to-One, One-to-Many |
| `claims` | `matches`, `users` (requester), `users` (approved_by) | Many-to-One |
| `notifications` | `users`, `matches` | Many-to-One |
| `audit_logs` | `users` (actor) | Many-to-One |

---

## 5. Design Tokens & UI Standards

### Color Palette

| Token | Hex | Usage |
|-------|-----|-------|
| `--primary` | `#003366` | Navy — navbars, headers, primary buttons, sidebar |
| `--primary-dark` | `#002244` | Hover/active sidebar, button press |
| `--primary-light` | `#EFF4FA` | Card hover backgrounds, subtle highlights |
| `--accent` | `#F58220` | Orange — CTAs, active states, important numbers |
| `--accent-dark` | `#D4701A` | Button hover state |
| `--accent-light` | `#FEF3E6` | Alert card backgrounds |
| `--bg` | `#F5F7FA` | Page background |
| `--surface` | `#FFFFFF` | Card/panel background |
| `--text` | `#0D1B2A` | Body text |
| `--muted` | `#64748B` | Timestamps, labels, secondary text |
| `--border` | `#E2E8F0` | Card/input borders |
| `--success` | `#16A34A` | Returned, confirmed, approved |
| `--warning` | `#D97706` | Pending states |
| `--error` | `#DC2626` | Rejected, error, expired |
| `--info` | `#2563EB` | Info state, in-custody badge |
| `--matched` | `#0F766E` | Matched status (teal) |

### Typography

| Element | Font | Size | Weight | Line Height |
|---------|------|------|--------|-------------|
| H1 | Inter | 32px | 700 | 1.2 |
| H2 | Inter | 24px | 700 | 1.3 |
| Body | Inter | 16px | 400 | 1.6 |
| Caption | Inter | 12px | 600 | 1.4 (0.08em tracking) |

### Spacing System (Base-4)

| Token | Value |
|-------|-------|
| `--space-xs` | 4px |
| `--space-sm` | 8px |
| `--space-md` | 16px |
| `--space-lg` | 24px |
| `--space-xl` | 32px |
| `--space-2xl` | 48px |

### Component Behavior Standards

| Behavior | Standard |
|----------|----------|
| **Border radius** | Cards: `10px`, Buttons: `6px`, Pills/badges: `9999px` |
| **Shadows** | Cards: `0 4px 12px rgba(0,0,0,0.1)`, Elevated: `0 8px 24px rgba(0,0,0,0.12)` |
| **Hover states** | Buttons: darken by one shade token. Cards: `background: var(--primary-light)` |
| **Loading states** | Chase-dot spinner animation. Skeleton placeholders for content loading. |
| **Status badges** | Pill-shaped, uppercase, 12px bold, color mapped from `STATUS_COLORS` in `constants.js` |
| **Blurred preview** | Match notification shows found item image with `filter: blur(8px)` until claim is approved |
| **Transitions** | All interactive elements: `transition: all 0.2s ease` |
| **Mobile breakpoint** | 390px primary (student), 768px tablet (security), 1280px desktop (admin/analytics) |

---

## 6. Integrations & External APIs

| Service | Purpose | Auth Method | Called From |
|---------|---------|-------------|-------------|
| Cloudinary | Image upload, storage, CDN delivery | API Key + Secret | Backend (`CloudinaryService.java`) |
| HuggingFace (CLIP) | Pre-trained model weights download | Public (no auth) | AI Service (startup / `download_clip_model.py`) |
| pgvector (PostgreSQL extension) | Vector similarity search (HNSW index) | DB credentials | AI Service (`vector_store.py`) |
| Supabase | Managed PostgreSQL hosting | Connection string | Backend + AI Service |
| Vercel | Frontend hosting + CDN | Deploy token (CI) | GitHub Actions |
| Railway | Backend hosting | Deploy token (CI) | GitHub Actions |
| Render | AI service hosting | Deploy token (CI) | GitHub Actions |

---

## 7. Deployment & Environment Variables

### Hosting

| Service | Dev | Production |
|---------|-----|-----------|
| Frontend | `localhost:3000` | Vercel (free) |
| Backend | `localhost:8080` | Railway (free) |
| AI Service | `localhost:8000` | Render (free) |
| Database | `localhost:5432` | Supabase (free) |
| Images | Cloudinary | Cloudinary |

### Frontend `.env`

```bash
VITE_API_URL=http://localhost:8080/api          # Backend API base URL
VITE_CLOUDINARY_CLOUD_NAME=your_cloud_name      # Cloudinary cloud name for image display
```

### Backend `application.yml` / `.env`

```bash
DB_URL=jdbc:postgresql://localhost:5432/campusfind    # PostgreSQL connection URL
DB_USER=campusfind                                     # Database username
DB_PASS=campusfind_dev                                 # Database password
JWT_SECRET=your_jwt_secret_min_32_chars                # JWT signing secret (min 32 chars)
CLOUDINARY_URL=cloudinary://key:secret@cloud           # Cloudinary full URL
AI_SERVICE_URL=http://localhost:8000                    # Python AI service base URL
```

### AI Service `.env`

```bash
DATABASE_URL=postgresql://campusfind:campusfind_dev@localhost:5432/campusfind  # PostgreSQL + pgvector
MODEL_PATH=app/models/                                                         # Path to model weights
CLOUDINARY_URL=cloudinary://key:secret@cloud                                   # Cloudinary (if fetching images)
```

> ⚠️ **NEVER commit `.env` files.** Only `.env.example` templates are tracked in git.
