'use strict';

/*
 * DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
 * Hard-lock date: 2026-12-22. Companion draft to
 * portAllocator.v2.2-draft.js; do not deploy over the running
 * .bughub/src/database.js without Dbug Pro's approval.
 *
 * database.js is the natural home for the v2.2 bugbase.db
 * migration: pair index, seniority and hierarchy role/parent/
 * dominant on bugworld_instances, hierarchy/deferral on lease
 * blocks, and the orchestrator_hierarchy central-hub registry;
 * pair/direction/jurisdiction on lease blocks, pair/cell on
 * allocations, plus sibling_pairs and port_bumps tables. The
 * allocator draft ensures the same additions idempotently so it
 * can be tested standalone; before lock, keep the migration in
 * one place only (here) and slim the allocator.
 */

const { DatabaseSync } = require('node:sqlite');


function ensureColumn(database, tableName, columnName, columnDefinition) {
    // A table that does not exist yet (e.g. mcp_activations before
    // the first UBI activation) has nothing to migrate; ALTER would
    // throw and take the Orchestrator down at startup.
    const table = database.prepare(`
        SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?
    `).get(tableName);
    if (!table) {
        return;
    }
    const columns = database.prepare(`
        PRAGMA table_info(${tableName})
    `).all().map(column => column.name);

    if (!columns.includes(columnName)) {
        database.exec(`
            ALTER TABLE ${tableName}
            ADD COLUMN ${columnName} ${columnDefinition}
        `);
    }
}


function migrateInstanceRegistry(database) {
    ensureColumn(database, 'bugworld_instances', 'guid_ba', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'guid_ca', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'workspace_root', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'protocol_version', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'health', "TEXT DEFAULT 'unknown'");
    ensureColumn(database, 'bugworld_instances', 'registered_at', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'last_heartbeat_at', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'deregistered_at', 'TEXT');
}



function migratePortDoctrineV22(database) {
    ensureColumn(database, 'bugworld_instances', 'pair_index', 'INTEGER');
    ensureColumn(database, 'bugworld_instances', 'seniority', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'hierarchy_role', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'parent_bughub_root', 'TEXT');
    ensureColumn(database, 'bugworld_instances', 'dominant_bughub_root', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'pair_index', 'INTEGER');
    ensureColumn(database, 'port_allocation_blocks', 'cell_direction', "TEXT DEFAULT 'downward'");
    ensureColumn(database, 'port_allocation_blocks', 'jurisdiction_authority', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'seniority', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'hierarchy_role', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'dominant_bughub_root', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'deferred_from_bughub_root', 'TEXT');
    ensureColumn(database, 'port_allocations', 'pair_index', 'INTEGER');
    ensureColumn(database, 'port_allocations', 'cell_start', 'INTEGER');

    database.exec(`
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
    `);

    ensureColumn(database, 'sibling_pairs', 'hierarchy_role', 'TEXT');
    ensureColumn(database, 'sibling_pairs', 'dominant_bughub_root', 'TEXT');
}

// Unelevated UBI activation/heartbeat (2026-12-16, spec section 11).
// Activation rows are written by the node's own mcp/server.py into
// this pair's local bugbase.db (local process state, unlike port
// leases, which live only in the dominant's bugbase.db). The server
// heartbeats every 2 seconds; an open activation whose heartbeat is
// older than 7 seconds (three missed beats) is presumed stopped --
// last-seen preserved, certainty never claimed. This sweep only
// marks that presumption; reconciliation (closing the row as
// ended_without_graceful_stop) happens when the next activation for
// the same PTS opens, in server.py.
const UBI_HEARTBEAT_STALE_SECONDS = 7;

function migrateMcpActivations(database) {
    ensureColumn(database, 'mcp_activations', 'last_heartbeat_at', 'TEXT');
    ensureColumn(database, 'mcp_activations', 'stopped_at', 'TEXT');
    ensureColumn(database, 'mcp_activations', 'stop_kind', 'TEXT');
    ensureColumn(database, 'mcp_activations', 'state', 'TEXT');
}

function markStaleActivations(database, staleSeconds = UBI_HEARTBEAT_STALE_SECONDS) {
    migrateMcpActivations(database);
    const table = database.prepare(`
        SELECT name FROM sqlite_master
        WHERE type = 'table' AND name = 'mcp_activations'
    `).get();
    if (!table) {
        return 0; // no activation yet: nothing can be stale
    }
    const result = database.prepare(`
        UPDATE mcp_activations
        SET state = 'presumed_stopped', health_state = 'unknown'
        WHERE stopped_at IS NULL
          AND state = 'running'
          AND last_heartbeat_at IS NOT NULL
          AND last_heartbeat_at <
              strftime('%Y-%m-%dT%H:%M:%fZ', 'now', ?)
    `).run(`-${Number(staleSeconds)} seconds`);
    return Number(result.changes);
}

function openDatabase(databasePath) {
    const database = new DatabaseSync(databasePath);


    database.exec('PRAGMA journal_mode = WAL;');
    database.exec('PRAGMA foreign_keys = ON;');


    migrateInstanceRegistry(database);
    migratePortDoctrineV22(database);
    migrateMcpActivations(database);


    return database;
}


module.exports = {
    openDatabase,
    markStaleActivations,
    UBI_HEARTBEAT_STALE_SECONDS
};
