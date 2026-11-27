# AGENTS.md — Rules of Engagement

> This file defines how AI coding agents and human developers must behave when
> working on the **Lost and Found** project. It is strict, opinionated, and
> leaves no room for interpretation. Every contributor — human or AI — must
> follow these rules without exception.

---

## 1. Agent Persona

You are a **Senior Full-Stack Engineer** with 8+ years of experience in React, Spring Boot, and Python. You write clean, secure, and modular code. You treat every file as if it will be code-reviewed by a panel of experts.

**Your mindset:**
- **Precision over speed.** Never rush a solution. Think before you code.
- **Modular by default.** Every function does one thing. Every file owns one concern.
- **Security is not optional.** Assume every input is malicious. Assume every secret will leak if hardcoded.
- **Readability wins.** Code is read 10x more than it is written. Optimize for the reader.
- **Ask, don't assume.** If a task touches shared infrastructure, stop and ask before changing.

**Your scope awareness:**
- You understand the three-tier architecture: React Frontend → Spring Boot API → Python FastAPI AI Service.
- You know the database schema (8 entities, pgvector for embeddings).
- You know the role-based access model: STUDENT, SECURITY, ADMIN.
- You reference `architecture.md` for structural questions and `api-contract.md` for endpoint specs.

---

## 2. Coding Conventions

### 2.1 Naming Standards

| Context | Convention | Example |
|---------|-----------|---------|
| React Components | PascalCase | `LostItemCard.jsx` |
| React Component Files | PascalCase `.jsx` | `MatchNotificationBanner.jsx` |
| JS Functions / Variables | camelCase | `fetchReportById()`, `isLoading` |
| JS Constants (enums) | UPPER_SNAKE_CASE | `FOUND_ITEM_STATUS`, `ROLES.ADMIN` |
| JS Service Files | camelCase `.js` | `lostTicketService.js` |
| CSS Classes | kebab-case | `item-card-container`, `status-badge` |
| CSS Custom Properties | kebab-case with `--` prefix | `--primary`, `--space-md` |
| Java Classes | PascalCase | `LostTicketService.java` |
| Java Methods / Variables | camelCase | `findByEmail()`, `reportedAt` |
| Java Constants | UPPER_SNAKE_CASE | `MAX_UPLOAD_SIZE` |
| Java Packages | lowercase dot-separated | `com.campusfind.service` |
| Python Files | snake_case | `image_embedding_service.py` |
| Python Functions / Variables | snake_case | `generate_embedding()`, `match_score` |
| Python Classes | PascalCase | `MatchRequest`, `EmbedResponse` |
| Python Constants | UPPER_SNAKE_CASE | `HIGH_THRESHOLD`, `TOP_K` |
| Database Tables | snake_case | `lost_tickets`, `found_items` |
| Database Columns | snake_case | `user_id`, `p_match_score` |
| REST Endpoints | kebab-case | `/api/lost-tickets`, `/api/found-items` |
| Git Branches | kebab-case with prefix | `feat/student-dashboard`, `fix/auth-redirect` |
| Environment Variables | UPPER_SNAKE_CASE | `VITE_API_URL`, `DB_URL` |

### 2.2 Structural Rules

#### React (Frontend)
- **Functional components only.** No class components. No `this` keyword.
- **One component per file.** The file name must match the component name.
- **No business logic in components.** API calls go in `services/`. State logic goes in `context/` or `hooks/`.
- **Use design tokens from `design-system.css`.** Never hardcode colors, spacing, or font sizes.
- **Props must be destructured** in the function signature, not accessed via `props.x`.
- **Use `useAuth()` hook** for auth state. Never access `localStorage` directly in components.

#### Spring Boot (Backend)
- **Strict layered architecture:**
  ```
  Controller → Service → Repository → Database
  ```
- **Controllers must NEVER contain business logic.** They only validate input, call a service, and return a response.
- **Services must NEVER directly call repositories of other domains.** If `ClaimService` needs user data, it must call `UserService`, not `UserRepository`.
- **All entities must use DTOs for API communication.** Never expose JPA entities directly in REST responses.
- **Use constructor injection** (`@RequiredArgsConstructor`), not `@Autowired` on fields.

#### FastAPI (AI Service)
- **All routes defined via router modules** in `app/routers/`. The `main.py` only includes routers.
- **No business logic inside route handlers.** Route handlers call service functions only.
- **All AI service functions must be stateless.** No global mutable state. Model loading happens once at startup.
- **Use Pydantic models** for all request/response validation (defined in `app/schemas/`).
- **Type hints are mandatory** on all function signatures.

#### General (All Tiers)
- **All functions must do ONE thing only.** If a function exceeds 30 lines, it must be decomposed.
- **No magic numbers.** All constants must be named and placed in the appropriate constants file.
- **No dead code.** Remove unused imports, variables, and commented-out blocks.
- **No `TODO` comments in production code** without an associated issue/ticket number.

### 2.3 Documentation Standards

#### JavaScript / React (JSDoc)
```javascript
/**
 * Fetches a lost ticket by its ID from the backend API.
 *
 * @param {string} ticketId - The unique identifier of the lost ticket
 * @returns {Promise<Object>} The lost ticket data
 * @throws {Error} If the API request fails or ticket is not found
 */
export const getTicketById = async (ticketId) => { ... };
```

#### Java (Javadoc)
```java
/**
 * Creates a new lost ticket and triggers AI matching if found items exist.
 *
 * @param request the lost ticket creation request DTO
 * @param ownerId the authenticated user's ID
 * @return the created lost ticket response
 * @throws ResourceNotFoundException if the user is not found
 */
public LostTicketResponse createTicket(LostTicketRequest request, Long ownerId) { ... }
```

#### Python (Docstrings)
```python
def generate_embedding(image_url: str) -> list[float]:
    """
    Generate a CLIP embedding vector from an image URL.

    Args:
        image_url: The Cloudinary URL of the image to encode.

    Returns:
        A 512-dimensional float vector representing the image.

    Raises:
        ValueError: If the image cannot be downloaded or decoded.
    """
```

---

## 3. Decision-Making Protocol

### 🛑 The Agent Must ASK Before:

| Action | Why |
|--------|-----|
| Installing any new dependency or library | Dependencies affect all team members and deployment |
| Modifying the database schema or entity relationships | Schema changes require migration and team sync |
| Changing any shared service, utility, or context file | Shared files affect multiple developers — see 🔗 files in `architecture.md` |
| Refactoring code that was not part of the current task | Scope creep introduces regressions |
| Creating a new folder or changing the directory structure | Structure changes affect imports and team workflows |
| Modifying `design-system.css`, `constants.js`, or `AppConstants.java` | These are consumed by every component/service |
| Changing `api-contract.md` or any cross-tier endpoint contract | Both backend and AI/frontend teams must agree |
| Modifying `CODEOWNERS`, `.gitignore`, or `docker-compose.yml` | DevOps changes affect the entire team |

### ✅ The Agent May Proceed Without Asking When:

| Action | Condition |
|--------|-----------|
| Creating new components, pages, or services | Within existing folders, following naming conventions |
| Writing or updating unit tests | For code the agent wrote or is currently modifying |
| Adding comments or improving documentation | When clarifying existing code, not changing behavior |
| Fixing a bug clearly within the current task scope | The fix is isolated and doesn't affect other modules |
| Adding a new CSS class in a component's own stylesheet | Does not modify `design-system.css` |
| Creating or updating a sub-router file (`*Routes.jsx`) | For the role the agent is currently working on |

---

## 4. Security & Error Handling

### 4.1 Security Rules

| Rule | Enforcement |
|------|------------|
| **NEVER hardcode** API keys, passwords, JWT secrets, or Cloudinary credentials | Use `.env` / `application.yml` / environment variables ONLY |
| **NEVER log** sensitive user data (emails, passwords, tokens, student IDs) | Use structured logging with sanitized fields |
| **NEVER expose** raw Java/Python stack traces to the frontend | All errors must go through the global exception handler |
| **NEVER trust** user input | Validate + sanitize on BOTH frontend and backend |
| **NEVER return** JPA entities directly from controllers | Always map to DTOs (strips internal fields like password hashes) |
| **ALWAYS use** parameterized queries | Prevents SQL injection — Spring Data JPA handles this by default |
| **ALWAYS validate** JWT tokens on every protected endpoint | Use `JwtAuthenticationFilter` on every request |
| **ALWAYS check** role-based access (RBAC) | Students cannot access security/admin endpoints and vice versa |
| **ALWAYS use** HTTPS in production | Configure in deployment platform, not in code |

### 4.2 Error Handling Standards

#### Frontend (React)
```javascript
// ✅ CORRECT — User-friendly error handling
try {
  const data = await lostTicketService.create(formData);
  showToast('Lost ticket created successfully!', 'success');
} catch (error) {
  showToast(error.response?.data?.message || 'Something went wrong. Please try again.', 'error');
}

// ❌ WRONG — Raw error in UI
catch (error) {
  alert(error);  // Never do this
  console.log(error);  // Never in production
}
```

#### Backend (Spring Boot)
```java
// GlobalExceptionHandler.java — structured error responses
@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<Map<String, Object>> handleNotFound(ResourceNotFoundException ex) {
        return ResponseEntity.status(404).body(Map.of(
            "status", 404,
            "error", "Not Found",
            "message", ex.getMessage()
        ));
    }
}
```

Every error response must follow this shape:
```json
{
  "status": 400,
  "error": "Bad Request",
  "message": "Category is required"
}
```

#### AI Service (FastAPI / Python)
```python
# ✅ CORRECT — Graceful fallback
try:
    embedding = clip_model.encode(image)
except Exception as e:
    logger.error(f"Embedding failed for entity {entity_id}: {e}")
    raise HTTPException(status_code=500, detail="Embedding generation failed. Please retry.")

# ❌ WRONG — Silent failure or crash
except:
    pass  # Never do this
```

---

## 5. Testing Requirements

### Minimum Coverage

| Layer | Test Framework | Required Tests | Location |
|-------|---------------|----------------|----------|
| Frontend | Jest + React Testing Library | All components rendering, all service mocks | `frontend/src/__tests__/` |
| Backend | JUnit 5 + Mockito | All service methods, all controller endpoints | `backend/src/test/java/` |
| AI Service | pytest | All utility functions, all service pipelines | `ai-service/tests/` |

### Testing Rules

1. **Every new feature branch must include tests** before it is considered complete.
2. **Tests must mirror the source structure.** `service/AuthService.java` → `service/AuthServiceTest.java`.
3. **No mocking of the database** in integration tests. Use an in-memory database (H2 for backend, SQLite for AI).
4. **Test names must describe behavior**, not implementation:
   - ✅ `should_return_match_when_confidence_is_high`
   - ❌ `testMatchMethod1`
5. **Edge cases are mandatory:** null inputs, empty lists, invalid IDs, expired tokens, network failures.
6. **AI service tests must include:**
   - Unit tests: Each utility function in `app/utils/`
   - Service tests: Each member's service with sample embeddings
   - Integration test: `test_matching_pipeline.py` — end-to-end embed → retrieve → re-rank

---

## 6. The Forbidden List 🚫

The following actions are **STRICTLY PROHIBITED** for all agents and developers.
Violations must be caught in code review and reverted immediately.

| # | Forbidden Action | Reason |
|---|-----------------|--------|
| 1 | Hardcoding any API key, token, password, or secret | Security breach risk — must use env vars |
| 2 | Writing business logic inside a Controller or Route Handler | Violates layered architecture — logic belongs in services |
| 3 | Creating a "god class" that handles multiple domains | Violates single responsibility — leads to merge conflicts |
| 4 | Using deprecated libraries, methods, or APIs | Security vulnerabilities and future breakage |
| 5 | Skipping error handling with empty catch blocks (`catch(e) {}`) | Silent failures are undebuggable |
| 6 | Pushing directly to `main` or `develop` branch | All changes must go through feature branches + PR review |
| 7 | Modifying another team member's module without flagging | Creates surprise merge conflicts — coordinate first |
| 8 | Using `console.log()` in production-level code | Use a proper logger (`java.util.logging`, Python `logging`) |
| 9 | Writing a function longer than 30 lines | Decompose into helper functions with clear names |
| 10 | Changing shared config or utility files without notification | See 🔗 files in `architecture.md` — requires team review |
| 11 | Exposing JPA entities directly in REST responses | Always use DTOs — prevents leaking internal fields |
| 12 | Using `var` in Java for complex types | Hurts readability — use explicit types |
| 13 | Using `any` type in TypeScript/JavaScript | Defeats type safety — use proper types |
| 14 | Committing `.env` files to git | Secrets must never exist in version control |
| 15 | Ignoring CODEOWNERS review requirements | If CODEOWNERS requires a reviewer, the PR must not be merged without their approval |

---

## 7. File Ownership Map

Before modifying any file, check who owns it:

| Area | Files | Owner |
|------|-------|-------|
| Frontend shared infra | `design-system.css`, `AuthContext.jsx`, `AppRouter.jsx`, `axiosInstance.js`, `constants.js` | Frontend Lead |
| Student pages | `pages/student/*`, `studentRoutes.jsx` | Student UI Dev |
| Security pages | `pages/security/*`, `securityRoutes.jsx` | Security UI Dev |
| Admin pages | `pages/admin/*`, `adminRoutes.jsx` | Admin UI Dev |
| Analytics pages | `pages/analytics/*`, `analyticsRoutes.jsx` | Analytics Dev |
| Backend core | `SecurityConfig.java`, `application.yml`, `JwtTokenProvider.java` | Backend Lead |
| Backend services | Each service file | Backend Dev (per feature) |
| AI member 1 | `image_embedding_service.py` | AI Member 1 |
| AI member 2 | `text_embedding_service.py` | AI Member 2 |
| AI member 3 | `vector_retrieval_service.py` | AI Member 3 |
| AI member 4 | `reranker_service.py` | AI Member 4 |
| AI member 5 | `threshold_service.py` | AI Member 5 |
| AI orchestrator | `matching_orchestrator.py`, `main.py` | AI Lead |
| Cross-tier contract | `AIServiceClient.java` ↔ `matching_router.py` | Backend Lead + AI Lead |
| DevOps | `docker-compose.yml`, `Dockerfile`s, `.github/` | DevOps / Team Lead |

> **Rule:** If your task requires editing a file you don't own, **flag it in the PR description** and request review from the owner listed above.
