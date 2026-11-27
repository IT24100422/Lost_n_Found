# Lost and Found

> AI-powered campus Lost & Found system with private matching and secure claim verification.

## Tech Stack

| Tier | Technology | Port |
|------|-----------|------|
| Frontend | React + Vite | 3000 |
| Backend | Spring Boot (Java) | 8080 |
| AI Service | Python FastAPI | 8000 |
| Database | PostgreSQL + pgvector | 5432 |

## Quick Start

```bash
# Start all services
docker-compose up --build

# Or run individually:
cd frontend && npm install && npm run dev
cd backend && ./mvnw spring-boot:run
cd ai-service && pip install -r requirements.txt && uvicorn app.main:app --reload
```

## Repositories

- `frontend/` — React + Vite SPA
- `backend/` — Spring Boot REST API
- `ai-service/` — Python FastAPI AI matching service

## Team

See `.github/CODEOWNERS` for file ownership and `api-contract.md` for cross-tier API specs.
