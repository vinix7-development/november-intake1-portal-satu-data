-- Prototipe Portal Web Terintegrasi "Satu Data Indonesia": skema awal
CREATE TABLE regions (              -- kode referensi wilayah
    code    TEXT PRIMARY KEY,
    name    TEXT NOT NULL,
    level   TEXT NOT NULL CHECK (level IN ('provinsi', 'kabupaten_kota', 'kecamatan', 'desa'))
);

CREATE TABLE agencies (             -- OPD
    id           BIGSERIAL PRIMARY KEY,
    code         TEXT NOT NULL UNIQUE,
    name         TEXT NOT NULL,
    region_code  TEXT NOT NULL REFERENCES regions(code)
);

CREATE TABLE users (
    id             BIGSERIAL PRIMARY KEY,
    agency_id      BIGINT REFERENCES agencies(id),
    name           TEXT NOT NULL,
    email          TEXT NOT NULL UNIQUE,
    password_hash  TEXT NOT NULL,
    role           TEXT NOT NULL CHECK (role IN ('produsen', 'walidata', 'pembina', 'admin'))
);

CREATE TABLE topics (
    id    BIGSERIAL PRIMARY KEY,
    name  TEXT NOT NULL UNIQUE
);

CREATE TABLE datasets (
    id               BIGSERIAL PRIMARY KEY,
    agency_id        BIGINT NOT NULL REFERENCES agencies(id),
    topic_id         BIGINT REFERENCES topics(id),
    slug             TEXT NOT NULL UNIQUE,
    title            TEXT NOT NULL,
    description      TEXT,
    frequency        TEXT CHECK (frequency IN ('harian', 'bulanan', 'triwulanan', 'semesteran', 'tahunan')),
    period_start     DATE,
    period_end       DATE,
    unit             TEXT,
    license          TEXT,
    region_code      TEXT REFERENCES regions(code),
    contact_email    TEXT,
    extra_metadata   JSONB NOT NULL DEFAULT '{}'::jsonb,
    file_path        TEXT,
    file_format      TEXT,
    status           TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'diajukan', 'revisi', 'terbit')),
    compliance_score SMALLINT CHECK (compliance_score BETWEEN 0 AND 100),
    published_at     TIMESTAMPTZ,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE metadata_rules (       -- aturan validasi metadata, bisa diubah walidata
    field      TEXT PRIMARY KEY,
    required   BOOLEAN NOT NULL DEFAULT true,
    pattern    TEXT,                -- regex opsional
    weight     SMALLINT NOT NULL DEFAULT 1
);

CREATE TABLE dataset_reviews (      -- jejak audit verifikasi
    id           BIGSERIAL PRIMARY KEY,
    dataset_id   BIGINT NOT NULL REFERENCES datasets(id) ON DELETE CASCADE,
    reviewer_id  BIGINT NOT NULL REFERENCES users(id),
    from_status  TEXT NOT NULL,
    to_status    TEXT NOT NULL,
    note         TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_datasets_search ON datasets
    USING gin (to_tsvector('simple', title || ' ' || coalesce(description, '')));
CREATE INDEX idx_datasets_agency_status ON datasets (agency_id, status);
