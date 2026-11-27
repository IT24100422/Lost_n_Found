# Lost and Found — Comprehensive Project Backup
> **Generated:** Saturday, 22 February 2026 · 22:18 IST  
> **Original Name:** CampusFind AI → **Renamed to: Lost and Found**  
> **Conversation ID:** 36f6b6ca-8cda-4cd6-8b75-10c52acdd646

---

## 1. Project Overview

### Project Name
**Lost and Found** *(previously called CampusFind AI)*

### Description
A privacy-first, campus-specific Lost and Found system that replaces delayed public announcements with private AI-driven matching. Students create Lost Tickets with text descriptions, time/location, and optional photo. Finders upload Found Reports with photos, hand the item to security. Security confirms physical custody before AI matching activates. Core AI: multimodal CLIP embeddings + Logistic Regression re-ranker outputting P(match). On high-confidence match, only the likely owner is privately notified. Owner submits a one-click Claim Request, visits desk with Student ID + reference code, security verifies face-to-face. Every action is in a full audit trail.

### Main Objectives
1. Eliminate the WhatsApp bottleneck — reduce recovery time dramatically
2. Improve privacy — no public exposure of found items → fewer false claims
3. Cross-modal AI matching — text description can match against found item photo
4. Re-ranking model combines similarity + contextual signals for accuracy
5. Reduce security officer workload with structured status workflows
6. Correct handover via Claim Request + desk verification + reference codes
7. Full accountability via audit logging and status tracking

---

## 2. Problem Background

### The Manual Process (Before This System)
- Student finds item → hands to security officer
- Security must contact **Mr. Vindana** (only person with campus WhatsApp access)
- Mr. Vindana sends campus-wide WhatsApp message (or doesn't, if unavailable)
- Owner may never see message → item sits unclaimed

### Pain Points
- Entire notification chain depends on **one person**
- No way for students to actively search for their lost item
- Public announcements allow false claimants
- No centralized status tracking or audit trail

---

## 3. Key Decisions Made

| Decision | Choice Made | Rationale |
|---|---|---|
| **App Name** | `Lost and Found` (from CampusFind AI) | More intuitive for campus users |
| **AI Core** | CLIP embeddings + Logistic Regression re-ranker | Cross-modal: text matches against photos |
| **Notification privacy** | Private, targeted only — no public broadcast | Prevents false claims |
| **Custody gate** | AI only activates AFTER security confirms custody | Prevents hoax reports triggering notifications |
| **Frontend** | **React + Vite** | Fast, modern, component-based |
| **Build type** | Mobile-responsive web app | Accessible without app store install |
| **Color theme** | Navy `#003366` + Orange `#F58220` | Navy = trust; Orange = action |
| **Font** | Inter (Google Fonts) | Legible across all screen sizes |
| **Design tool** | Google Stitch | AI-powered UI generation |
| **Claim verification** | Physical desk verification | Handles ambiguous matches |
| **Image storage** | Cloudinary (free tier) | URL-based, CDN delivery |
| **Vector DB** | PostgreSQL + pgvector (HNSW) | Integrated with main DB |
| **Reference codes** | `FND-YYYY-XXXXX` / `CLM-YYYY-XXXXX` | No QR scanner needed in MVP |
| **MCP** | Empty / not configured | Stitch is browser-only, no MCP server |

---

## 4. Stakeholders & User Roles

| Role | Permissions |
|---|---|
| **Student (Owner)** | Create lost tickets, receive match notifications, submit claims, view own status |
| **Student (Finder)** | Upload found reports, view own found report status |
| **Security Officer** | Confirm custody, approve/reject claims, return items, view all queues |
| **System Admin** | Full access, user management, AI config, audit logs, data export |

---

## 5. Technical Architecture

```
Student / Security / Admin (Browser — Mobile Responsive)
            ↓
   React + Vite Frontend (Vercel)
            ↓
   Spring Boot Backend API (Railway)
    ↓                        ↓
PostgreSQL + pgvector     Python AI Service (Render)
   (Supabase)                    ↓
                        CLIP Model (HuggingFace)
                                  ↓
                       Cloudinary (Image Storage)
```

### Tech Stack

| Component | Technology |
|---|---|
| Frontend | React.js + Vite |
| Styling | Vanilla CSS (mobile-first responsive) |
| Backend API | Spring Boot (Java) |
| AI Service | Python + FastAPI |
| Database | PostgreSQL + pgvector |
| Vector Indexing | HNSW (pgvector) |
| Image Storage | Cloudinary |
| ML Model | scikit-learn (Logistic Regression) |
| AI Embeddings | CLIP via HuggingFace (pretrained) |
| Dev Tooling | Docker Compose, GitHub (3 repos) |
| Deployment | Vercel / Railway / Render / Supabase |
| Charts | Chart.js (CDN) |
| Font | Inter (Google Fonts) |

### GitHub Repositories
- `campusfind-frontend`
- `campusfind-backend`
- `campusfind-ai`

### Hosting

| Component | Dev | Production |
|---|---|---|
| Frontend | localhost:3000 | Vercel (free) |
| Spring Boot | localhost:8080 | Railway (free) |
| Python AI | localhost:8000 | Render (free) |
| PostgreSQL | localhost:5432 | Supabase (free) |
| Images | Cloudinary | Cloudinary |

---

## 6. Database Schema

```sql
users (user_id, role, name, email, contact, created_at)

lost_tickets (
    ticket_id, owner_id, category, description,
    last_seen_location_zone, time_range_start, time_range_end,
    status, created_at, updated_at
)

found_items (
    found_id, uploader_id, category,
    found_location_zone, found_time,
    image_urls[], status,
    custody_confirmed_by, custody_confirmed_at,
    created_at, updated_at
)

embeddings (
    embedding_id, entity_id, entity_type,
    embedding_vector (pgvector), embedding_type,
    model_version, created_at
)

matches (match_id, ticket_id, found_id, p_match_score, confidence_band, status, created_at)

claims (claim_id, match_id, requester_id, status, approved_by, created_at, updated_at)

notifications (notification_id, user_id, match_id, channel, sent_at, status)

audit_logs (event_id, actor_id, entity_id, event_type, action, timestamp, details_json)
```

---

## 7. Item Status Flows

```
Found Item:   PENDING_HANDOVER → IN_SECURITY_CUSTODY → RETURNED/CLOSED | EXPIRED
Lost Ticket:  OPEN → MATCHED → CLOSED
Claim:        CLAIM_REQUESTED → APPROVED | REJECTED → RETURNED
```

| Code | Format | Used For |
|---|---|---|
| Found Reference | `FND-YYYY-XXXXX` | Finder hands item to security |
| Claim Reference | `CLM-YYYY-XXXXX` | Owner collects item from security |

---

## 8. AI Components (5 Members) ⚠️ NOTE: One member component missing — to be updated

### Member 1 — Image Embedding
CLIP image encoder → image vectors → stored in pgvector. Handles 1–3 photos per found item.

### Member 2 — Text Embedding + Cross-Modal Matching
CLIP text encoder → text vectors. Key innovation: text description can match directly against found item photo vectors (same vector space).

### Member 3 — Vector Retrieval
Top-K cosine similarity search in pgvector + HNSW. Pre-filters: category, location zone, time window.

### Member 4 — Re-Ranking Model (Logistic Regression)

**Features:**
| Feature | Description |
|---|---|
| `sim_text_image` | Cosine similarity: text vector vs image vector |
| `sim_image_image` | Cosine similarity: image vs image (if owner has photo) |
| `time_gap_hours` | Hours between reported loss and found time |
| `same_location_zone` | 1 = same campus zone |
| `category_match` | 1 = same category |

**Formula:**
```
z = b + w1×sim_text_image + w2×sim_image_image
      + w3×time_gap_hours + w4×same_location_zone + w5×category_match
P(match) = 1 / (1 + e^(-z))
```

### Member 5 — Threshold Engineering & Explainability
| P(match) | Band | Action |
|---|---|---|
| ≥ 0.90 | HIGH | Notify owner immediately |
| 0.75–0.90 | MEDIUM | Soft notify or hold for review |
| < 0.75 | LOW | Store silently, no notification |

**Critical Rule:** Notifications ONLY if status is `IN_SECURITY_CUSTODY`.

### Member 6 — ⚠️ TO BE CONFIRMED (Missing Component)
*Awaiting clarification from team on which component belongs to the 6th member.*

---

## 9. UI Design System

### Color Tokens
```css
--primary:       #003366;  /* Navy — navbars, headers, primary buttons */
--accent:        #F58220;  /* Orange — CTAs, active states, highlights */
--primary-dark:  #002244;  /* Hover/active sidebar */
--primary-light: #EFF4FA;  /* Card hover backgrounds */
--accent-dark:   #D4701A;  /* Button hover */
--accent-light:  #FEF3E6;  /* Alert card backgrounds */
--bg:            #F5F7FA;  /* Page background */
--surface:       #FFFFFF;  /* Card background */
--text:          #0D1B2A;  /* Body text */
--muted:         #64748B;  /* Timestamps, labels */
--border:        #E2E8F0;  /* Card/input borders */
--success:       #16A34A;  /* Returned, confirmed */
--warning:       #D97706;  /* Pending */
--error:         #DC2626;  /* Rejected, error */
--info:          #2563EB;  /* Info state */
```

### Typography
- Font: **Inter** (Google Fonts)
- H1: 32px / 700 / Navy
- H2: 24px / 700 / Navy
- Body: 16px / 400 / 1.6 line-height
- Caption: 12px / 600 / 0.08em letter-spacing

### Status Badge Colors
| Status | Color |
|---|---|
| OPEN / PENDING_HANDOVER | Orange `#D97706` |
| IN_SECURITY_CUSTODY | Blue `#2563EB` |
| MATCHED | Teal `#0F766E` |
| CLAIM_REQUESTED | Amber `#F59E0B` |
| RETURNED / CLOSED | Green `#16A34A` |
| EXPIRED / REJECTED | Red `#DC2626` |

---

## 10. Five Dashboard Panels

### Dashboard 1 — Student / User (Mobile-First, 390px)
- **Home:** Two hero cards — Navy "Report Lost" + Orange "Report Found"
- **Report Lost Form:** Category, description, location zone, time range, optional photo
- **Report Found Form:** Photo upload (1–3) → Reference code success screen (`FND-2026-00421`)
- **My Reports:** Tabbed — Lost Tickets / Found Reports with status badges
- **Match Notification:** Navy banner + blurred image `blur(8px)` + "High Confidence Match" chip + orange "Submit Claim Request" CTA
- **Claim Status:** Step progress bar (Claimed → Verified → Returned)
- **Nav:** Bottom tab bar — Home / Reports / Notifications / Profile

### Dashboard 2 — Security Officer (Tablet/Desktop)
- **Layout:** Fixed navy sidebar 240px + white main content
- **Home:** 3 queue cards — Pending Handover (orange), Active Matches (navy), Claim Requests (green)
- **Pending Handover Queue:** Table + orange "Confirm Custody" button + confirmation modal
- **Active Matches Queue:** Matched items with confidence band
- **Claim Requests Queue:** Approve (green filled) / Reject (red outlined) — 16px apart
- **Reference Code Search:** Instant FND-/CLM- code lookup

### Dashboard 3 — System Admin (Desktop, 1280px+)
- **Layout:** Collapsible navy sidebar 280px/64px
- **System Health Cards:** Active users, items in custody, AI status, DB health
- **User Management:** Role badges — Navy=Student, Orange=Security, Red=Admin
- **AI Config Panel:** Threshold slider (navy track, orange thumb) with live band labels
- **Audit Log:** Monospace event rows, hover highlight `#EFF4FA`

### Dashboard 4 — Analytics (Desktop, 1280px+)
- **KPI Bar:** Total Items / Matched (orange) / Match Rate % (orange) / Avg Recovery (green)
- **Line Chart:** Lost (navy) vs Found (orange) over time — Chart.js
- **Donut Chart:** Category breakdown — navy/orange/teal/green segments
- **Bar Chart:** AI model performance — Baseline 1 (grey) / Baseline 2 (teal) / Full System (navy + orange labels)
- **Export CSV:** Orange button top-right

### Dashboard 5 — Notifications (All Roles)
| Type | Left Border | Badge |
|---|---|---|
| Match Found | Navy | Orange NEW pill |
| Reminder | Amber | Amber |
| Status Update | Green | Green |
| System Warning | Red full-width sticky banner | Red ! |

---

## 11. Google Stitch Prompts (10 Steps)

| Step | Screen |
|---|---|
| Step 1 | Design System & Style Guide |
| Step 2 | Student Home Dashboard (Mobile) |
| Step 3 | Report Lost Item Form |
| Step 4 | Report Found Item + Reference Code Success |
| Step 5 | Match Notification + Claim Request Screen |
| Step 6 | Security Officer Dashboard Home + Queue Overview |
| Step 7 | Claim Requests Queue + Approval Modal |
| Step 8 | Analytics Dashboard |
| Step 9 | Notifications Center (Mobile + Desktop) |
| Step 10 | System Admin: User Management + AI Config Panel |

> Full prompt text is in the Antigravity conversation history.

---

## 12. End-to-End Workflow (The Kamal Scenario)

```
1. Priya finds wallet → uploads photos → submits Found Report
   → receives FND-2026-00421 → takes wallet to Officer Nimal

2. Officer Nimal confirms custody → Status: IN_SECURITY_CUSTODY
   → AI matching engine ACTIVATES

3. Kamal notices missing wallet → submits Lost Ticket

4. AI computes P(match): 0.91 → HIGH CONFIDENCE

5. Private notification to Kamal only → "We may have found your item"

6. Kamal taps → sees blurred preview → clicks "Submit Claim Request"

7. Kamal visits desk with Student ID → Officer verifies → Approves
   → CLM-2026-00154 generated → wallet returned

Total time: ~35 minutes
```

---

## 13. Scope

### In Scope (MVP)
- Student lost ticket creation and found report upload
- Security custody confirmation + reference codes
- AI pipeline: CLIP embeddings + pgvector + Logistic Regression re-ranker
- Private in-app notifications
- Claim + desk verification + return confirmation
- Full audit trail and RBAC

### Out of Scope (Future)
- QR code generation/scanning
- Campus ID integration
- SMS/email notifications
- Heatmap analytics
- Duplicate detection
- Explainability UI
- Second-stage claim verification model

---

## 14. Risk Register

| Risk | Mitigation |
|---|---|
| False matches | Filters + re-ranker + desk verification |
| Poor photo quality | Upload guidance + up to 3 photos |
| Finder doesn't hand to security | Reminder notifications + expiry timer |
| Spam/hoax reports | Campus auth + rate limiting + audit logs |
| Privacy exposure | RBAC + blurred preview only for matched owner |
| DB performance | HNSW indexing + metadata pre-filtering |
| AI service goes down | Retry queue + health checks |
| Wrong threshold | Validation set tuning + confidence bands |

---

## 15. Evaluation Plan

| Baseline | Included |
|---|---|
| Baseline 1 | Cosine similarity only |
| Baseline 2 | Cosine + contextual filters |
| Baseline 3 (Full) | Similarity + context + LR re-ranker |

**Metrics:** Top-1 Accuracy, Recall@5, Recall@10, MRR, Precision, Recall, F1, Threshold Analysis

---

## 16. Action Items & Next Steps

### Design Phase
- [ ] Use Google Stitch prompts Step 1–10 to generate all UI screens
- [ ] Review Stitch output and share for feedback
- [ ] Export components for React handover

### Development Phase
- [ ] Scaffold React + Vite project (`campusfind-frontend`)
- [ ] Create shared `design-system.css` with all color tokens
- [ ] Build 5 dashboards (Student → Security → Admin → Analytics → Notifications)
- [ ] Spring Boot: RBAC, CRUD, orchestrator, notification service, audit log
- [ ] Python FastAPI: embedding API, retrieval API, re-ranker inference

### AI Members
- [ ] Member 1: CLIP image embedding pipeline
- [ ] Member 2: CLIP text embedding + cross-modal matching
- [ ] Member 3: pgvector + HNSW + Top-K retrieval
- [ ] Member 4: Logistic Regression re-ranker training
- [ ] Member 5: Threshold engineering + explainability report
- [ ] Member 6: ⚠️ TBD — confirm missing component

### Pending Questions
- [ ] What is Member 6's AI component?
- [ ] Project deadline / demo day date?
- [ ] Who owns the Spring Boot backend?
- [ ] Docker Compose needed for demo environment?

---

## 17. Design Philosophy

> **Navy `#003366` = Structure & Authority** — every header, sidebar, label.
>
> **Orange `#F58220` = Action & Energy** — every CTA, important number, active state.
>
> Together: **safe and urgent** — appropriate for a system handling personal belongings with real accountability.

---

*End of Lost and Found Project Backup*  
*Generated by DesignMind via Antigravity — 22 Feb 2026*
