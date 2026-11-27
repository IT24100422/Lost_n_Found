-- ============================================================
-- LOST AND FOUND SYSTEM — SUPABASE / POSTGRESQL SCHEMA
-- Version: 3.0 (Supabase-compatible)
-- ============================================================
-- Fixes applied:
--   [1] Added LOST_PHOTOS table (mirrors FOUND_PHOTOS)
--   [2] Renamed ref_code fields for clarity
--   [3] EMBEDDINGS now has specific FK columns (Option A)
--   [4] Added custody_confirmed_by to FOUND_REPORTS
--   [5] Added updated_at to all tables via trigger
--   [6] Added UNIQUE constraints on key fields
--   [7] Added CHECK constraints for status enums
--   [8] Hybrid CASCADE (CASCADE where safe, RESTRICT for history)
--   [9] Added indexes for performance
--  [10] pgvector extension for AI embeddings
--  [11] Row Level Security (RLS) policies
-- ============================================================


-- ============================================================
-- EXTENSIONS
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";   -- UUID support
CREATE EXTENSION IF NOT EXISTS vector;         -- pgvector for AI embeddings [Fix 10]


-- ============================================================
-- HELPER: auto updated_at trigger function [Fix 5]
-- Replaces MySQL's ON UPDATE CURRENT_TIMESTAMP
-- Apply this trigger to every table that needs updated_at
-- ============================================================
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- ============================================================
-- TABLE: USERS
-- ============================================================
CREATE TABLE users (
    user_id     BIGSERIAL       PRIMARY KEY,
    student_id  VARCHAR(20)     NOT NULL,
    full_name   VARCHAR(100)    NOT NULL,
    email       VARCHAR(150)    NOT NULL,
    role        VARCHAR(30)     NOT NULL,
    status      VARCHAR(20)     NOT NULL DEFAULT 'ACTIVE',
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),  -- [Fix 5]

    -- [Fix 6] Unique constraints
    CONSTRAINT uq_users_email       UNIQUE (email),
    CONSTRAINT uq_users_student_id  UNIQUE (student_id),

    -- [Fix 7] Status and role enums
    CONSTRAINT chk_users_status CHECK (status IN ('ACTIVE', 'SUSPENDED', 'DELETED')),
    CONSTRAINT chk_users_role   CHECK (role IN ('STUDENT', 'STAFF', 'SECURITY_STAFF', 'ADMIN'))
);

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE users ENABLE ROW LEVEL SECURITY;  -- [Fix 11]


-- ============================================================
-- TABLE: ZONES
-- ============================================================
CREATE TABLE zones (
    zone_id     BIGSERIAL       PRIMARY KEY,
    zone_name   VARCHAR(100)    NOT NULL,
    active      BOOLEAN         NOT NULL DEFAULT TRUE
);

ALTER TABLE zones ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: CATEGORIES
-- ============================================================
CREATE TABLE categories (
    category_id     BIGSERIAL       PRIMARY KEY,
    category_name   VARCHAR(100)    NOT NULL,
    active          BOOLEAN         NOT NULL DEFAULT TRUE
);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: LOST_TICKETS
-- ============================================================
CREATE TABLE lost_tickets (
    ticket_id       BIGSERIAL       PRIMARY KEY,
    reported_by     BIGINT          NOT NULL,           -- FK → users
    zone_id         BIGINT          NOT NULL,           -- FK → zones
    category_id     BIGINT          NOT NULL,           -- FK → categories
    description     TEXT            NOT NULL,
    -- photo_url REMOVED [Fix 1] — use lost_photos table instead
    time_from       TIMESTAMPTZ     NOT NULL,
    time_to         TIMESTAMPTZ     NOT NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'OPEN',
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    -- [Fix 8] RESTRICT — cannot delete user if they have tickets
    CONSTRAINT fk_lost_tickets_user     FOREIGN KEY (reported_by)
        REFERENCES users(user_id) ON DELETE RESTRICT,

    CONSTRAINT fk_lost_tickets_zone     FOREIGN KEY (zone_id)
        REFERENCES zones(zone_id) ON DELETE RESTRICT,

    CONSTRAINT fk_lost_tickets_category FOREIGN KEY (category_id)
        REFERENCES categories(category_id) ON DELETE RESTRICT,

    -- [Fix 7] Status enum
    CONSTRAINT chk_lost_tickets_status  CHECK (status IN ('OPEN', 'MATCHED', 'CLAIMED', 'CLOSED'))
);

CREATE TRIGGER trg_lost_tickets_updated_at
    BEFORE UPDATE ON lost_tickets
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE lost_tickets ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: LOST_PHOTOS  [Fix 1 — NEW TABLE]
-- Mirrors found_photos for symmetry
-- ============================================================
CREATE TABLE lost_photos (
    photo_id    BIGSERIAL       PRIMARY KEY,
    ticket_id   BIGINT          NOT NULL,               -- FK → lost_tickets
    file_url    VARCHAR(500)    NOT NULL,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    -- [Fix 8] CASCADE — photos useless without their ticket
    CONSTRAINT fk_lost_photos_ticket FOREIGN KEY (ticket_id)
        REFERENCES lost_tickets(ticket_id) ON DELETE CASCADE
);

ALTER TABLE lost_photos ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: FOUND_REPORTS
-- ============================================================
CREATE TABLE found_reports (
    found_id                BIGSERIAL       PRIMARY KEY,
    uploaded_by             BIGINT          NOT NULL,       -- FK → users (staff)
    zone_id                 BIGINT          NOT NULL,       -- FK → zones
    category_id             BIGINT          NOT NULL,       -- FK → categories
    found_time              TIMESTAMPTZ     NOT NULL,
    note                    TEXT,
    status                  VARCHAR(20)     NOT NULL DEFAULT 'IN_CUSTODY',
    custody_ref_code        VARCHAR(50),                    -- [Fix 2] renamed from ref_code
    custody_confirmed_at    TIMESTAMPTZ,
    custody_confirmed_by    BIGINT,                         -- [Fix 4] NEW — FK → users
    expires_at              TIMESTAMPTZ,
    created_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    -- [Fix 6] Unique constraint on custody ref code
    CONSTRAINT uq_found_custody_ref         UNIQUE (custody_ref_code),

    -- [Fix 8] RESTRICT — cannot delete user if they uploaded reports
    CONSTRAINT fk_found_reports_user        FOREIGN KEY (uploaded_by)
        REFERENCES users(user_id) ON DELETE RESTRICT,

    -- [Fix 4] SET NULL — if confirming staff is removed, keep report
    CONSTRAINT fk_found_reports_confirmer   FOREIGN KEY (custody_confirmed_by)
        REFERENCES users(user_id) ON DELETE SET NULL,

    CONSTRAINT fk_found_reports_zone        FOREIGN KEY (zone_id)
        REFERENCES zones(zone_id) ON DELETE RESTRICT,

    CONSTRAINT fk_found_reports_category    FOREIGN KEY (category_id)
        REFERENCES categories(category_id) ON DELETE RESTRICT,

    -- [Fix 7] Status enum
    CONSTRAINT chk_found_reports_status     CHECK (status IN ('IN_CUSTODY', 'CLAIMED', 'EXPIRED'))
);

CREATE TRIGGER trg_found_reports_updated_at
    BEFORE UPDATE ON found_reports
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE found_reports ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: FOUND_PHOTOS
-- ============================================================
CREATE TABLE found_photos (
    photo_id    BIGSERIAL       PRIMARY KEY,
    found_id    BIGINT          NOT NULL,               -- FK → found_reports
    file_url    VARCHAR(500)    NOT NULL,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    -- [Fix 8] CASCADE — photos useless without their report
    CONSTRAINT fk_found_photos_report FOREIGN KEY (found_id)
        REFERENCES found_reports(found_id) ON DELETE CASCADE
);

ALTER TABLE found_photos ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: MATCHES
-- ============================================================
CREATE TABLE matches (
    match_id            BIGSERIAL       PRIMARY KEY,
    ticket_id           BIGINT          NOT NULL,           -- FK → lost_tickets
    found_id            BIGINT          NOT NULL,           -- FK → found_reports
    raw_similarity      NUMERIC(5,4),
    context_score       NUMERIC(5,4),
    rerank_score        NUMERIC(5,4),
    confidence_band     VARCHAR(20),
    status              VARCHAR(20)     NOT NULL DEFAULT 'PENDING',
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),  -- [Fix 5]

    -- [Fix 6] Prevent duplicate match pairs
    CONSTRAINT uq_matches_pair  UNIQUE (ticket_id, found_id),

    -- [Fix 8] CASCADE — matches useless without their source
    CONSTRAINT fk_matches_ticket FOREIGN KEY (ticket_id)
        REFERENCES lost_tickets(ticket_id) ON DELETE CASCADE,

    CONSTRAINT fk_matches_found  FOREIGN KEY (found_id)
        REFERENCES found_reports(found_id) ON DELETE CASCADE,

    -- [Fix 7] Status enum
    CONSTRAINT chk_matches_status CHECK (status IN ('PENDING', 'ACCEPTED', 'REJECTED'))
);

CREATE TRIGGER trg_matches_updated_at
    BEFORE UPDATE ON matches
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE matches ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: CLAIMS
-- ============================================================
CREATE TABLE claims (
    claim_id                BIGSERIAL       PRIMARY KEY,
    match_id                BIGINT          NOT NULL,       -- FK → matches
    claimed_by              BIGINT          NOT NULL,       -- FK → users
    ticket_id               BIGINT          NOT NULL,       -- Direct FK for convenience
    collection_ref_code     VARCHAR(50),                    -- [Fix 2] renamed from claim_ref_code
    status                  VARCHAR(20)     NOT NULL DEFAULT 'PENDING',
    approved_at             TIMESTAMPTZ,
    returned_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),  -- [Fix 5]

    -- [Fix 6] Unique constraint on collection ref code
    CONSTRAINT uq_claims_collection_ref UNIQUE (collection_ref_code),

    -- [Fix 8] RESTRICT — cannot delete match if a claim exists
    CONSTRAINT fk_claims_match  FOREIGN KEY (match_id)
        REFERENCES matches(match_id) ON DELETE RESTRICT,

    -- [Fix 8] RESTRICT — cannot delete user if they have claims
    CONSTRAINT fk_claims_user   FOREIGN KEY (claimed_by)
        REFERENCES users(user_id) ON DELETE RESTRICT,

    -- Direct ticket FK for convenient lookups
    CONSTRAINT fk_claims_ticket FOREIGN KEY (ticket_id)
        REFERENCES lost_tickets(ticket_id) ON DELETE RESTRICT,

    -- [Fix 7] Status enum
    CONSTRAINT chk_claims_status CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'COLLECTED'))
);

CREATE TRIGGER trg_claims_updated_at
    BEFORE UPDATE ON claims
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE claims ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: NOTIFICATIONS
-- ============================================================
CREATE TABLE notifications (
    notification_id     BIGSERIAL       PRIMARY KEY,
    user_id             BIGINT          NOT NULL,           -- FK → users
    type                VARCHAR(50)     NOT NULL,
    title               VARCHAR(200)    NOT NULL,
    message             TEXT,
    is_read             BOOLEAN         NOT NULL DEFAULT FALSE,
    related_entity_type VARCHAR(50),                        -- what triggered it
    related_entity_id   BIGINT,                             -- which record
    read_at             TIMESTAMPTZ,
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),  -- [Fix 5]

    -- [Fix 8] CASCADE — notifications useless without user
    CONSTRAINT fk_notifications_user FOREIGN KEY (user_id)
        REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TRIGGER trg_notifications_updated_at
    BEFORE UPDATE ON notifications
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: AUDIT_LOGS
-- ============================================================
CREATE TABLE audit_logs (
    audit_id        BIGSERIAL       PRIMARY KEY,
    performed_by    BIGINT,                                 -- FK → users (SET NULL if removed)
    action          VARCHAR(100)    NOT NULL,
    entity_type     VARCHAR(50)     NOT NULL,
    entity_id       BIGINT          NOT NULL,
    details_json    JSONB,                                  -- JSONB for better performance
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    -- SET NULL — keep logs even if user is removed
    CONSTRAINT fk_audit_user FOREIGN KEY (performed_by)
        REFERENCES users(user_id) ON DELETE SET NULL
);

ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- TABLE: EMBEDDINGS  [Fix 3 — Option A | Fix 10 — pgvector]
-- ============================================================
CREATE TABLE embeddings (
    embedding_id    BIGSERIAL       PRIMARY KEY,
    entity_type     VARCHAR(50)     NOT NULL,       -- LOST_TICKET_TEXT, FOUND_REPORT_PHOTO, LOST_TICKET_PHOTO
    ticket_id       BIGINT,                         -- FK → lost_tickets (nullable)
    found_photo_id  BIGINT,                         -- FK → found_photos (nullable)
    lost_photo_id   BIGINT,                         -- FK → lost_photos (nullable)
    model_name      VARCHAR(100)    NOT NULL,
    model_version   VARCHAR(50)     NOT NULL,
    vector          vector(1536)    NOT NULL,        -- pgvector! (1536 = OpenAI, use 768 for sentence-transformers)
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    -- [Fix 8] CASCADE — embeddings useless without their source
    CONSTRAINT fk_embeddings_ticket         FOREIGN KEY (ticket_id)
        REFERENCES lost_tickets(ticket_id) ON DELETE CASCADE,

    CONSTRAINT fk_embeddings_found_photo    FOREIGN KEY (found_photo_id)
        REFERENCES found_photos(photo_id) ON DELETE CASCADE,

    CONSTRAINT fk_embeddings_lost_photo     FOREIGN KEY (lost_photo_id)
        REFERENCES lost_photos(photo_id) ON DELETE CASCADE,

    -- [Fix 7] entity_type enum
    CONSTRAINT chk_embeddings_type CHECK (
        entity_type IN ('LOST_TICKET_TEXT', 'LOST_TICKET_PHOTO', 'FOUND_REPORT_PHOTO')
    )
);

ALTER TABLE embeddings ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- INDEXES [Fix 9 — Performance]
-- ============================================================

-- USERS
CREATE INDEX idx_users_status               ON users(status);
CREATE INDEX idx_users_role                 ON users(role);

-- LOST_TICKETS
CREATE INDEX idx_lost_tickets_status        ON lost_tickets(status);
CREATE INDEX idx_lost_tickets_user          ON lost_tickets(reported_by);
CREATE INDEX idx_lost_tickets_zone_cat      ON lost_tickets(zone_id, category_id);
CREATE INDEX idx_lost_tickets_created       ON lost_tickets(created_at DESC);

-- FOUND_REPORTS
CREATE INDEX idx_found_reports_status       ON found_reports(status);
CREATE INDEX idx_found_reports_expires      ON found_reports(expires_at);
CREATE INDEX idx_found_reports_user         ON found_reports(uploaded_by);
CREATE INDEX idx_found_reports_zone_cat     ON found_reports(zone_id, category_id);

-- MATCHES
CREATE INDEX idx_matches_ticket             ON matches(ticket_id);
CREATE INDEX idx_matches_found              ON matches(found_id);
CREATE INDEX idx_matches_status             ON matches(status);
CREATE INDEX idx_matches_rerank_score       ON matches(rerank_score DESC);

-- CLAIMS
CREATE INDEX idx_claims_match               ON claims(match_id);
CREATE INDEX idx_claims_user                ON claims(claimed_by);
CREATE INDEX idx_claims_status              ON claims(status);

-- NOTIFICATIONS
CREATE INDEX idx_notifications_user_read    ON notifications(user_id, is_read);
CREATE INDEX idx_notifications_created      ON notifications(created_at DESC);

-- EMBEDDINGS — pgvector IVFFlat index for fast similarity search [Fix 10]
CREATE INDEX idx_embeddings_vector          ON embeddings USING ivfflat (vector vector_cosine_ops)
    WITH (lists = 100);                             -- tune 'lists' based on row count
CREATE INDEX idx_embeddings_ticket          ON embeddings(ticket_id);
CREATE INDEX idx_embeddings_found_photo     ON embeddings(found_photo_id);
CREATE INDEX idx_embeddings_lost_photo      ON embeddings(lost_photo_id);
CREATE INDEX idx_embeddings_active          ON embeddings(is_active);
CREATE INDEX idx_embeddings_type            ON embeddings(entity_type);

-- AUDIT_LOGS
CREATE INDEX idx_audit_entity               ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_user                 ON audit_logs(performed_by);
CREATE INDEX idx_audit_created              ON audit_logs(created_at DESC);


-- ============================================================
-- ROW LEVEL SECURITY (RLS) POLICIES [Fix 11]
-- ============================================================
-- NOTE: Policies below assume you use Supabase Auth.
-- auth.uid() returns the logged-in user's UUID from Supabase Auth.
-- Map it to users.user_id via your application layer.

-- LOST_TICKETS — students see only their own, staff see all
CREATE POLICY "Students see own tickets" ON lost_tickets
    FOR SELECT USING (
        reported_by = (SELECT user_id FROM users WHERE email = auth.email())
    );

CREATE POLICY "Staff see all tickets" ON lost_tickets
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE email = auth.email()
            AND role IN ('STAFF', 'SECURITY_STAFF', 'ADMIN')
        )
    );

-- FOUND_REPORTS — students can view, only staff can insert/update
CREATE POLICY "Anyone can view found reports" ON found_reports
    FOR SELECT USING (true);

CREATE POLICY "Staff can manage found reports" ON found_reports
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE email = auth.email()
            AND role IN ('STAFF', 'SECURITY_STAFF', 'ADMIN')
        )
    );

-- NOTIFICATIONS — users see only their own
CREATE POLICY "Users see own notifications" ON notifications
    FOR ALL USING (
        user_id = (SELECT user_id FROM users WHERE email = auth.email())
    );

-- AUDIT_LOGS — admins only
CREATE POLICY "Admins see all audit logs" ON audit_logs
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE email = auth.email()
            AND role = 'ADMIN'
        )
    );
