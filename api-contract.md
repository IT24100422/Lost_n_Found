# Lost and Found — API Contract

> Cross-tier API specification. Changes require review from **@backend-lead**, **@ai-lead**, and **@frontend-lead**.

---

## 1. Backend REST API → Frontend

**Base URL:** `http://localhost:8080/api`

### Auth
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| POST | `/auth/register` | `{ name, email, password, contact }` | `{ token, user: { id, name, email, role } }` | No |
| POST | `/auth/login` | `{ email, password }` | `{ token, user: { id, name, email, role } }` | No |

### Lost Tickets
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| POST | `/lost-tickets` | `{ category, description, lastSeenZone, timeRangeStart, timeRangeEnd, imageUrl? }` | `LostTicketResponse` | Student |
| GET | `/lost-tickets/my` | — | `LostTicketResponse[]` | Student |
| GET | `/lost-tickets/{id}` | — | `LostTicketResponse` | Student / Security |

### Found Items
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| POST | `/found-items` | `{ category, foundZone, foundTime, imageUrls[] }` | `{ foundId, referenceCode }` | Student |
| GET | `/found-items/my` | — | `FoundItemResponse[]` | Student |
| GET | `/found-items/{id}` | — | `FoundItemResponse` | Student / Security |

### Custody (Security)
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| GET | `/custody/pending` | — | `FoundItemResponse[]` | Security |
| POST | `/custody/confirm` | `{ foundId }` | `{ status: "IN_SECURITY_CUSTODY" }` | Security |

### Matches
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| GET | `/matches?ticketId={id}` | — | `MatchResponse[]` | Student / Security |
| GET | `/matches/{id}` | — | `MatchResponse` | Student / Security |

### Claims
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| POST | `/claims` | `{ matchId }` | `{ claimId, referenceCode }` | Student |
| GET | `/claims/queue` | — | `ClaimResponse[]` | Security |
| PUT | `/claims/{id}/approve` | — | `ClaimResponse` | Security |
| PUT | `/claims/{id}/reject` | `{ reason? }` | `ClaimResponse` | Security |

### Notifications
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| GET | `/notifications` | — | `NotificationResponse[]` | Any |
| PUT | `/notifications/{id}/read` | — | `{ status: "READ" }` | Any |

### Admin
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| GET | `/users` | — | `UserResponse[]` | Admin |
| PUT | `/users/{id}/role` | `{ role }` | `UserResponse` | Admin |
| GET | `/audit-logs?page&size` | — | `AuditLogResponse[]` | Admin |
| GET | `/ai-config` | — | `{ highThreshold, mediumThreshold }` | Admin |
| PUT | `/ai-config` | `{ highThreshold, mediumThreshold }` | `{ updated: true }` | Admin |

### Analytics
| Method | Endpoint | Request Body | Response | Auth |
|--------|----------|-------------|----------|------|
| GET | `/analytics/kpi` | — | `{ totalItems, matched, matchRate, avgRecoveryHours }` | Admin |
| GET | `/analytics/trends?range` | — | `{ labels[], lostData[], foundData[] }` | Admin |
| GET | `/analytics/categories` | — | `{ labels[], values[] }` | Admin |
| GET | `/analytics/export` | — | CSV file download | Admin |

---

## 2. Backend → AI Service (Internal)

**Base URL:** `http://localhost:8000`

### Embed Image
```
POST /embed/image
Request:  { "image_url": "https://cloudinary.com/...", "entity_id": "found_123", "entity_type": "FOUND_ITEM" }
Response: { "embedding_id": "emb_456", "vector_dim": 512, "status": "stored" }
```

### Embed Text
```
POST /embed/text
Request:  { "text": "black leather wallet with SLIIT ID", "entity_id": "ticket_789", "entity_type": "LOST_TICKET" }
Response: { "embedding_id": "emb_012", "vector_dim": 512, "status": "stored" }
```

### Match (Full Pipeline)
```
POST /match
Request: {
    "ticket_id": "ticket_789",
    "text_embedding": [0.12, -0.34, ...],     // or null if embed on-the-fly
    "category": "wallet",
    "location_zone": "MAIN_BUILDING",
    "time_lost": "2026-02-22T14:00:00",
    "top_k": 5
}
Response: {
    "matches": [
        {
            "found_id": "found_123",
            "p_match": 0.91,
            "confidence_band": "HIGH",
            "features": {
                "sim_text_image": 0.87,
                "sim_image_image": null,
                "time_gap_hours": 2.5,
                "same_location_zone": true,
                "category_match": true
            }
        }
    ]
}
```

### Health Check
```
GET /health
Response: { "status": "healthy", "model_loaded": true, "db_connected": true }
```

---

## 3. Shared Enums

Both Backend and Frontend must agree on these values:

```
UserRole:         STUDENT | SECURITY | ADMIN
FoundItemStatus:  PENDING_HANDOVER | IN_SECURITY_CUSTODY | RETURNED | EXPIRED
LostTicketStatus: OPEN | MATCHED | CLOSED
ClaimStatus:      CLAIM_REQUESTED | APPROVED | REJECTED | RETURNED
ConfidenceBand:   HIGH | MEDIUM | LOW
ItemCategory:     WALLET | PHONE | LAPTOP | KEYS | BAG | ID_CARD | BOTTLE | OTHER
LocationZone:     MAIN_BUILDING | LIBRARY | CAFETERIA | LAB_BLOCK | PARKING | SPORTS | OTHER
```

---

## 4. Reference Code Formats

| Type | Format | Example |
|------|--------|---------|
| Found Item | `FND-YYYY-XXXXX` | `FND-2026-00421` |
| Claim | `CLM-YYYY-XXXXX` | `CLM-2026-00154` |
