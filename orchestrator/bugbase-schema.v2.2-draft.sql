-- DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
-- Hard-lock date: 2026-12-22.
-- Companion draft to portAllocator.v2.2-draft.js. Additions only;
-- nothing here drops or rewrites existing tables. Do not apply to
-- the running bugbase.db without Dbug Pro's approval; tests apply
-- it to a throwaway database.
--
-- Assessment of the current schema (runtime/bugbase-schema.sql):
--   * Leases already have a home: port_allocation_blocks and
--     port_allocations. No new lease table is needed.
--   * Reservations already have a home: port_reservations. The
--     seeded 'bughub-secondary-lease-pool' row (5000-5999, free
--     allocation) is deprecated by v2.2 and should be marked
--     released, not deleted, so history stays readable.
--   * Audit already has a home: lifecycle_events.
--   * What the current schema cannot say, and v2.2 must record:
--       - which sibling pair (1-10) an instance / lease belongs to;
--       - seniority / hierarchy: root .bughub is most senior
--         dominant, else bugworld_project_0 (or renamed top
--         folder); subsidiaries defer directly to the dominant and the
--         dominant leases/releases. Declared seniority at install
--         is a FLAGGED design decision (Muse proposal, not
--         confirmed by Dbug), verified by looking up/down;
--       - that cells are leased working downward;
--       - the reserved sibling-pair ports and each cell's
--         emergency zero-reserve port;
--       - a DBPA bump (requested port -> bound port, +10000 steps).
--   Those are the additions below. The allocator draft also
--   ensures them idempotently at startup, so this file is the
--   reviewable statement of the same change; before lock, choose
--   one home for the migration (database.js is the natural one)
--   and remove the duplication.

ALTER TABLE bugworld_instances ADD COLUMN pair_index INTEGER;
ALTER TABLE bugworld_instances ADD COLUMN seniority TEXT;
ALTER TABLE bugworld_instances ADD COLUMN hierarchy_role TEXT;
ALTER TABLE bugworld_instances ADD COLUMN parent_bughub_root TEXT;
ALTER TABLE bugworld_instances ADD COLUMN dominant_bughub_root TEXT;

ALTER TABLE port_allocation_blocks ADD COLUMN pair_index INTEGER;
ALTER TABLE port_allocation_blocks ADD COLUMN cell_direction TEXT DEFAULT 'downward';
ALTER TABLE port_allocation_blocks ADD COLUMN jurisdiction_authority TEXT;
ALTER TABLE port_allocation_blocks ADD COLUMN seniority TEXT;
ALTER TABLE port_allocation_blocks ADD COLUMN hierarchy_role TEXT;
ALTER TABLE port_allocation_blocks ADD COLUMN dominant_bughub_root TEXT;
ALTER TABLE port_allocation_blocks ADD COLUMN deferred_from_bughub_root TEXT;

ALTER TABLE port_allocations ADD COLUMN pair_index INTEGER;
ALTER TABLE port_allocations ADD COLUMN cell_start INTEGER;

-- Unelevated UBI activation/heartbeat (2026-12-16, spec section 11):
-- mcp_activations rows are written by the node's own mcp/server.py
-- into this pair's local bugbase.db. state is 'running',
-- 'presumed_stopped' (heartbeat stale; never certain) or 'stopped';
-- stop_kind is 'graceful' or 'ended_without_graceful_stop'.
ALTER TABLE mcp_activations ADD COLUMN last_heartbeat_at TEXT;
ALTER TABLE mcp_activations ADD COLUMN stopped_at TEXT;
ALTER TABLE mcp_activations ADD COLUMN stop_kind TEXT;
ALTER TABLE mcp_activations ADD COLUMN state TEXT;

CREATE TABLE IF NOT EXISTS sibling_pairs (
    pair_index INTEGER PRIMARY KEY CHECK (pair_index BETWEEN 1 AND 10),
    block_start INTEGER NOT NULL,
    block_end INTEGER NOT NULL,
    unelevated_ubi_port INTEGER NOT NULL UNIQUE,
    orchestrator_port INTEGER NOT NULL UNIQUE,
    seniority TEXT,
    instance_id TEXT,
    reserved_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

CREATE TABLE IF NOT EXISTS port_bumps (
    bump_id TEXT PRIMARY KEY,
    instance_id TEXT,
    pair_index INTEGER,
    service_name TEXT,
    requested_port INTEGER NOT NULL,
    bound_port INTEGER,
    bumps INTEGER,
    reason TEXT,
    recorded_at TEXT NOT NULL,
    FOREIGN KEY (instance_id) REFERENCES bugworld_instances (instance_id)
);

-- Central-hub hierarchy registry: every Orchestrator this hub
-- knows, its verified role/depth, parent and dominant, the
-- install declaration, and any declared-vs-verified mismatch.
CREATE TABLE IF NOT EXISTS orchestrator_hierarchy (
    bughub_root TEXT PRIMARY KEY,
    pair_folder TEXT,
    role TEXT,
    dominant_kind TEXT,
    depth INTEGER,
    pair_index INTEGER,
    parent_bughub_root TEXT,
    dominant_bughub_root TEXT,
    declared_seniority TEXT,
    verification TEXT,
    mismatch_json TEXT,
    updated_at TEXT NOT NULL
);

ALTER TABLE sibling_pairs ADD COLUMN hierarchy_role TEXT;
ALTER TABLE sibling_pairs ADD COLUMN dominant_bughub_root TEXT;

CREATE INDEX IF NOT EXISTS idx_sibling_pairs_instance
    ON sibling_pairs (instance_id);
CREATE INDEX IF NOT EXISTS idx_port_bumps_instance
    ON port_bumps (instance_id);
CREATE INDEX IF NOT EXISTS idx_port_allocations_pair
    ON port_allocations (pair_index, cell_start);

-- Seed rows (the allocator draft seeds the same rows idempotently):
-- ten sibling_pairs rows (pair n: UBI 5005+(n-1)*100, Orchestrator
-- ending follows the Bugworld year: 5026+(n-1)*100 in 2026,
-- 5027+(n-1)*100 in 2027), ten port_reservations rows of scope
-- 'sibling_pair_reserved' over each hundred-block, and sixty
-- port_reservations rows of scope 'emergency_zero_reserve', one
-- for the 0-ending port of every leasable cell (tens digit 5-9).
-- Example, pair 2:
--
-- INSERT OR IGNORE INTO sibling_pairs
--     (pair_index, block_start, block_end, unelevated_ubi_port,
--      orchestrator_port, reserved_at, updated_at)
-- VALUES (2, 5100, 5199, 5105, 5126, datetime('now'), datetime('now'));
--
-- INSERT OR IGNORE INTO port_reservations
--     (reservation_id, range_start, range_end, scope, owner,
--      authority, reason, reserved_at)
-- VALUES ('sibling-pair-2', 5100, 5199, 'sibling_pair_reserved',
--         'Sibling pair 2 (UBI 5105, Orchestrator 5126)', 'BUGHUB',
--         'Reserved hundred-block; downward cells ending 50-99 only.',
--         datetime('now'));
--
-- Deprecate the old free pool, keeping the row for history:
UPDATE port_reservations
SET released_at = COALESCE(released_at, datetime('now'))
WHERE reservation_id = 'bughub-secondary-lease-pool';
