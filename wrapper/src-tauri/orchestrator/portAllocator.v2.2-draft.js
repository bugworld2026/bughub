'use strict';

/*
 * DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
 * Hard-lock date: 2026-12-22. Do not deploy over the running
 * .bughub/src/portAllocator.js without Dbug Pro's approval.
 *
 * Design settled by Dbug on 2026-12-16:
 *
 * - At most ten sibling pairs on a machine, in the 5000 series.
 *   Pair n (1-10) binds unelevated UBI 5005+(n-1)*100 and the
 *   Bughub Orchestrator 5026+(n-1)*100:
 *   pair 1: 5005/5026, pair 2: 5105/5126, ... pair 10: 5905/5926.
 * - Those sibling-pair ports are RESERVED. This allocator no longer
 *   has the right to allocate any port in 5000-5999 freely; the old
 *   whole-range (5000-5999) allocation is deprecated.
 * - If a pair's bound ports are occupied, apply the DBPA strategy
 *   (Deterministic Bump Port Allocation): bump by 10,000
 *   (5005 -> 15005 -> 25005), within the real TCP range.
 * - Further allocations to an instance come only through its Bughub
 *   Orchestrator (its immediate neighbour, or deferring to a more
 *   senior Orchestrator; the root/home pair has top seniority), as
 *   leases under that jurisdiction. A lease is a better chance of
 *   no collision, not an absolute guarantee; if a collision still
 *   happens, DBPA applies.
 * - Cells are reused, working DOWN. A cell is 10 ports, tens-aligned,
 *   and the 0-ending port is held in reserve for emergencies and is
 *   never allocated. Within an instance's hundred-block only cells
 *   with tens digit 4-9 may be leased (endings 40-99): six cells
 *   maximum, because the years 2026-2031 are reserved (the Bugworld
 *   2026...2031 organisations exist; in Bugworld 2027 the ending
 *   becomes 27, not 26 — hence working down, away from the years).
 *   Worked example, pair 2 (5105/5126): cells 5190-5199, 5180-5189,
 *   5170-5179, 5160-5169, 5150-5159, 5140-5149, in that order.
 *   That's it; don't give any more.
 * - Six cells = 60 ports, 54 usable once the six reserved
 *   0-ending ports are excluded.
 *
 * Everything goes through the Bughub DB, bugbase.db: leases in
 * port_allocation_blocks/port_allocations, reservations in
 * port_reservations, sibling pairs in sibling_pairs, DBPA bumps in
 * port_bumps, and an audit trail in lifecycle_events. Schema
 * additions are drafted in bugbase-schema.v2.2-draft.sql and are
 * also ensured idempotently here so the draft can run against a
 * throwaway copy of the current database.
 *
 * Interface: createPortAllocator(database, config, logger) and the
 * five lease methods keep their original names and response shape
 * ({ status, body }). Changes are listed in
 * portAllocator-v2.2-draft-notes.md; the headline one is that a
 * lease request must now resolve to a pair index (options.pair_index,
 * bugworld_instances.pair_index if that column exists, or
 * config.pairIndex), because cells are leased inside one pair's
 * hundred-block and nowhere else.
 */

const crypto = require('node:crypto');
const http = require('node:http');

const CELL_SIZE = 10;
const USABLE_PORTS_PER_CELL = 9; // the 0-ending port is emergency reserve
const MAX_PAIRS = 10;
const SERIES_START = 5000;
const SERIES_END = 5999;
const UBI_BASE_PORT = 5005;
const ORCHESTRATOR_BASE_PORT = 5026;
const PAIR_STEP = 100;
const CELL_TENS_DIGITS_DOWNWARD = [9, 8, 7, 6, 5, 4];
const MAX_CELLS_PER_INSTANCE = CELL_TENS_DIGITS_DOWNWARD.length; // six
const MAX_SERVICES_PER_INSTANCE = MAX_CELLS_PER_INSTANCE * USABLE_PORTS_PER_CELL; // 54
const DBPA_BUMP = 10000;
const MAX_TCP_PORT = 65535;
const ALLOCATION_STRATEGY = 'sibling_pair_cellular_downward_v2_2';
const ALLOCATION_MODE = '6x9';

function isValidPairIndex(pairIndex) {
    return Number.isInteger(pairIndex) && pairIndex >= 1 && pairIndex <= MAX_PAIRS;
}

function siblingPairPorts(pairIndex) {
    if (!isValidPairIndex(pairIndex)) {
        throw new RangeError(`pair_index must be an integer between 1 and ${MAX_PAIRS}`);
    }

    const offset = (pairIndex - 1) * PAIR_STEP;

    return {
        pair_index: pairIndex,
        block_start: SERIES_START + offset,
        block_end: SERIES_START + offset + 99,
        unelevated_ubi_port: UBI_BASE_PORT + offset,
        orchestrator_port: ORCHESTRATOR_BASE_PORT + offset
    };
}

function siblingPairTable() {
    const table = [];

    for (let pairIndex = 1; pairIndex <= MAX_PAIRS; pairIndex++) {
        table.push(siblingPairPorts(pairIndex));
    }

    return table;
}

function reservedSiblingPorts() {
    const ports = [];

    for (const pair of siblingPairTable()) {
        ports.push(pair.unelevated_ubi_port, pair.orchestrator_port);
    }

    return ports.sort((a, b) => a - b);
}

function isReservedSiblingPort(port) {
    return reservedSiblingPorts().includes(port);
}

function isEmergencyReservePort(port) {
    return Number.isInteger(port) && port % CELL_SIZE === 0;
}

/*
 * The six leasable cells of a pair's hundred-block, in lease order:
 * working down from the top, tens digit 9 first, 4 last. Cells with
 * tens digit 0-3 are never leased; the year endings 26-31 live there.
 */
function cellsForPair(pairIndex) {
    const pair = siblingPairPorts(pairIndex);

    return CELL_TENS_DIGITS_DOWNWARD.map(tensDigit => {
        const cellStart = pair.block_start + tensDigit * CELL_SIZE;

        return {
            cell_start: cellStart,
            cell_end: cellStart + CELL_SIZE - 1,
            emergency_reserve_port: cellStart,
            usable_ports: usablePortsInCell(cellStart)
        };
    });
}

/*
 * Usable ports of a cell, in allocation order: working down from the
 * top of the cell (for example 5199 down to 5191), never touching
 * the 0-ending emergency reserve port (5190).
 */
function usablePortsInCell(cellStart) {
    const ports = [];

    for (let port = cellStart + CELL_SIZE - 1; port > cellStart; port--) {
        ports.push(port);
    }

    return ports;
}

function isLeasableCellPort(pairIndex, port) {
    if (!isValidPairIndex(pairIndex) || !Number.isInteger(port)) {
        return false;
    }

    if (isEmergencyReservePort(port) || isReservedSiblingPort(port)) {
        return false;
    }

    return cellsForPair(pairIndex).some(cell =>
        port >= cell.cell_start && port <= cell.cell_end
    );
}

/*
 * DBPA strategy: bump by 10,000 until the port is free or the TCP
 * range runs out. Pure sequence first, then the checked resolver.
 */
function dbpaSequence(port, maxBumps = 6) {
    const sequence = [port];

    for (let bump = 1; bump <= maxBumps; bump++) {
        const bumped = port + bump * DBPA_BUMP;

        if (bumped > MAX_TCP_PORT) {
            break;
        }

        sequence.push(bumped);
    }

    return sequence;
}

async function resolveDbpaPort(port, isAvailable) {
    for (const candidate of dbpaSequence(port)) {
        if (await isAvailable(candidate)) {
            return {
                requested_port: port,
                bound_port: candidate,
                bumps: (candidate - port) / DBPA_BUMP,
                dbpa_applied: candidate !== port
            };
        }
    }

    return {
        requested_port: port,
        bound_port: null,
        bumps: null,
        dbpa_applied: true,
        error: `No DBPA bump of port ${port} is available within ${MAX_TCP_PORT}`
    };
}


function tableExists(database, tableName) {
    return database.prepare(`
        SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?
    `).get(tableName) !== undefined;
}

function ensureColumn(database, tableName, columnName, columnDefinition) {
    if (!tableExists(database, tableName)) {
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

/*
 * v2.2 schema additions, ensured idempotently. The same DDL is
 * drafted for review in bugbase-schema.v2.2-draft.sql. Existing
 * tables already carry leases (port_allocation_blocks,
 * port_allocations), reservations (port_reservations) and audit
 * events (lifecycle_events); what they cannot yet say is pair
 * index, seniority, cell direction, the zero-reserve, or a DBPA
 * bump. Those are the additions below.
 */
function ensureV22Schema(database) {
    ensureColumn(database, 'bugworld_instances', 'pair_index', 'INTEGER');
    ensureColumn(database, 'bugworld_instances', 'seniority', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'pair_index', 'INTEGER');
    ensureColumn(database, 'port_allocation_blocks', 'cell_direction', "TEXT DEFAULT 'downward'");
    ensureColumn(database, 'port_allocation_blocks', 'jurisdiction_authority', 'TEXT');
    ensureColumn(database, 'port_allocation_blocks', 'seniority', 'TEXT');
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

        CREATE INDEX IF NOT EXISTS idx_sibling_pairs_instance
            ON sibling_pairs (instance_id);
        CREATE INDEX IF NOT EXISTS idx_port_bumps_instance
            ON port_bumps (instance_id);
        CREATE INDEX IF NOT EXISTS idx_port_allocations_pair
            ON port_allocations (pair_index, cell_start);
    `);
}

/*
 * Seed the reservations that make the design durable in bugbase.db:
 * ten sibling-pair hundred-blocks, and the emergency zero-reserve
 * port of every leasable cell. The old free secondary lease pool
 * reservation over 5000-5999 is marked released (deprecated), not
 * deleted, so the history stays readable.
 */
function seedReservations(database, now) {
    if (!tableExists(database, 'port_reservations')) {
        return;
    }

    const insertReservation = database.prepare(`
        INSERT OR IGNORE INTO port_reservations (
            reservation_id, range_start, range_end, scope, owner,
            authority, reason, reserved_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `);

    for (const pair of siblingPairTable()) {
        database.prepare(`
            INSERT INTO sibling_pairs (
                pair_index, block_start, block_end, unelevated_ubi_port,
                orchestrator_port, reserved_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(pair_index) DO UPDATE SET
                block_start = excluded.block_start,
                block_end = excluded.block_end,
                unelevated_ubi_port = excluded.unelevated_ubi_port,
                orchestrator_port = excluded.orchestrator_port,
                updated_at = excluded.updated_at
        `).run(
            pair.pair_index, pair.block_start, pair.block_end,
            pair.unelevated_ubi_port, pair.orchestrator_port, now, now
        );

        insertReservation.run(
            `sibling-pair-${pair.pair_index}`,
            pair.block_start,
            pair.block_end,
            'sibling_pair_reserved',
            `Sibling pair ${pair.pair_index} (UBI ${pair.unelevated_ubi_port}, Orchestrator ${pair.orchestrator_port})`,
            'BUGHUB',
            'Reserved hundred-block: sibling-pair ports plus downward cells ending 40-99 only; years 2026-2031 reserved. No free allocation in 5000-5999.',
            now
        );

        for (const cell of cellsForPair(pair.pair_index)) {
            insertReservation.run(
                `emergency-zero-pair-${pair.pair_index}-cell-${cell.cell_start}`,
                cell.emergency_reserve_port,
                cell.emergency_reserve_port,
                'emergency_zero_reserve',
                `Sibling pair ${pair.pair_index} cell ${cell.cell_start}-${cell.cell_end}`,
                'BUGHUB',
                '0-ending port of a leasable cell, held in reserve for emergencies; never allocated.',
                now
            );
        }
    }

    database.prepare(`
        UPDATE port_reservations
        SET released_at = COALESCE(released_at, ?)
        WHERE reservation_id = 'bughub-secondary-lease-pool'
    `).run(now);
}

function recordLifecycleEvent(database, instanceId, eventType, payload, now) {
    if (!tableExists(database, 'lifecycle_events')) {
        return null;
    }

    const eventId = crypto.randomUUID();

    database.prepare(`
        INSERT INTO lifecycle_events (
            event_id, instance_id, event_type, event_status,
            payload_json, created_at
        ) VALUES (?, ?, ?, 'recorded', ?, ?)
    `).run(eventId, instanceId || null, eventType, JSON.stringify(payload || {}), now);

    return eventId;
}

function recordDbpaBump(database, bump, now) {
    const bumpId = crypto.randomUUID();

    database.prepare(`
        INSERT INTO port_bumps (
            bump_id, instance_id, pair_index, service_name,
            requested_port, bound_port, bumps, reason, recorded_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).run(
        bumpId,
        bump.instance_id || null,
        bump.pair_index === undefined ? null : bump.pair_index,
        bump.service_name || null,
        bump.requested_port,
        bump.bound_port === undefined ? null : bump.bound_port,
        bump.bumps === undefined ? null : bump.bumps,
        bump.reason || null,
        now
    );

    recordLifecycleEvent(database, bump.instance_id, 'dbpa_bump_recorded', {
        bump_id: bumpId,
        pair_index: bump.pair_index === undefined ? null : bump.pair_index,
        service_name: bump.service_name || null,
        requested_port: bump.requested_port,
        bound_port: bump.bound_port === undefined ? null : bump.bound_port,
        bumps: bump.bumps === undefined ? null : bump.bumps,
        reason: bump.reason || null
    }, now);

    return bumpId;
}

function createPortAllocator(database, config, logger) {
    function ensureAllocationSchema() {
        const columns = database.prepare(`
            PRAGMA table_info(port_allocations)
        `).all().map(column => column.name);

        if (!columns.includes('block_id')) {
            database.exec(`
                ALTER TABLE port_allocations
                ADD COLUMN block_id TEXT
            `);
        }
    }

    ensureAllocationSchema();
    ensureV22Schema(database);
    seedReservations(database, new Date().toISOString());

    function instanceHasPairIndexColumn() {
        return database.prepare(`
            PRAGMA table_info(bugworld_instances)
        `).all().map(column => column.name).includes('pair_index');
    }

    function isPortAvailable(port) {
        return new Promise(resolve => {
            const server = http.createServer();

            server.once('error', () => {
                resolve(false);
            });

            server.once('listening', () => {
                server.close(() => {
                    resolve(true);
                });
            });

            server.listen(port, '127.0.0.1');
        });
    }

    function getPortConflict(port) {
        const allocation = database.prepare(`
            SELECT
                allocation_id,
                instance_id,
                service_name,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocations
            WHERE port = ?
        `).get(port);

        if (allocation && allocation.lease_state === 'active') {
            return {
                type: 'bughub_active_lease',
                port,
                authority: 'bughub',
                allocation_id: allocation.allocation_id,
                instance_id: allocation.instance_id,
                service_name: allocation.service_name,
                lease_state: allocation.lease_state,
                allocated_at: allocation.allocated_at,
                released_at: allocation.released_at,
                message: `Port ${port} is already actively leased by BUGHUB.`,
                workaround: 'Release the active BUGHUB lease through the controlled lease-release endpoint.'
            };
        }

        if (allocation && allocation.lease_state === 'released') {
            return {
                type: 'external_localhost_listener',
                port,
                authority: 'external',
                allocation_id: allocation.allocation_id,
                instance_id: allocation.instance_id,
                service_name: allocation.service_name,
                lease_state: allocation.lease_state,
                allocated_at: allocation.allocated_at,
                released_at: allocation.released_at,
                message: `Port ${port} was released by BUGHUB, but an unrelated service is still listening on 127.0.0.1:${port}.`,
                workaround: 'Do not terminate the process automatically. Identify and stop the conflicting service through its own controlled lifecycle procedure.'
            };
        }

        return {
            type: 'external_localhost_listener',
            port,
            authority: 'external',
            message: `Port ${port} is occupied by an unrelated service listening on 127.0.0.1:${port}.`,
            workaround: 'Do not terminate the process automatically. Identify and stop the conflicting service through its own controlled lifecycle procedure.'
        };
    }

    /*
     * A cell is bindable when every usable port is free. The reserved
     * 0-ending port is observed and reported, but its occupation does
     * not block the lease: it only means the emergency reserve for
     * that cell is already compromised.
     */
    async function isCellBindable(cell) {
        const conflicts = [];

        for (const port of cell.usable_ports) {
            const available = await isPortAvailable(port);

            if (!available) {
                conflicts.push(getPortConflict(port));
            }
        }

        const reserveAvailable = await isPortAvailable(cell.emergency_reserve_port);

        return {
            bindable: conflicts.length === 0,
            conflicts,
            emergency_reserve: {
                port: cell.emergency_reserve_port,
                state: reserveAvailable ? 'held_in_reserve' : 'occupied_externally'
            }
        };
    }

    function isCellDatabaseAvailable(cell) {
        const activeCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM port_allocations
            WHERE port BETWEEN ? AND ?
              AND lease_state = 'active'
        `).get(cell.cell_start, cell.cell_end).count;

        return activeCount === 0;
    }

    function activeCellsForInstance(instanceId) {
        const allocations = database.prepare(`
            SELECT port
            FROM port_allocations
            WHERE instance_id = ?
              AND lease_state = 'active'
        `).all(instanceId);

        const cellStarts = new Set(
            allocations.map(allocation =>
                Math.floor(allocation.port / CELL_SIZE) * CELL_SIZE
            )
        );

        return [...cellStarts].sort((a, b) => b - a);
    }

    /*
     * Select cells for one pair only, working down. There is no pool
     * beyond the pair's own six cells: if they are gone, the answer
     * is no, not a wander into another pair's hundred-block.
     */
    async function allocateCells(pairIndex, serviceCount, alreadyHeldCellStarts) {
        const cellsRequired = Math.ceil(serviceCount / USABLE_PORTS_PER_CELL);
        const selectedCells = [];
        const rejectedCells = [];

        for (const cell of cellsForPair(pairIndex)) {
            if (selectedCells.length >= cellsRequired) {
                break;
            }

            if (alreadyHeldCellStarts.includes(cell.cell_start)) {
                rejectedCells.push({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    reason: 'already_leased_to_this_instance'
                });

                continue;
            }

            if (!isCellDatabaseAvailable(cell)) {
                rejectedCells.push({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    reason: 'active_bughub_lease'
                });

                continue;
            }

            const bindCheck = await isCellBindable(cell);

            if (!bindCheck.bindable) {
                rejectedCells.push({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    reason: 'external_or_bind_conflict',
                    conflicts: bindCheck.conflicts,
                    emergency_reserve: bindCheck.emergency_reserve
                });

                continue;
            }

            selectedCells.push({
                cell_start: cell.cell_start,
                cell_end: cell.cell_end,
                emergency_reserve_port: cell.emergency_reserve_port,
                emergency_reserve_state: bindCheck.emergency_reserve.state,
                usable_ports: cell.usable_ports
            });
        }

        return {
            selectedCells,
            rejectedCells,
            cellsRequired
        };
    }

    function resolvePairIndex(instance, options) {
        if (options && options.pair_index !== undefined) {
            return options.pair_index;
        }

        if (instance && instance.pair_index !== undefined && instance.pair_index !== null) {
            return instance.pair_index;
        }

        if (config && config.pairIndex !== undefined) {
            return config.pairIndex;
        }

        return null;
    }

    function jurisdiction() {
        return {
            authority: 'bughub_orchestrator',
            seniority: config && config.seniority !== undefined ? config.seniority : null,
            guarantee: 'better_chance_not_absolute',
            on_collision: 'apply_dbpa_strategy_bump_by_10000'
        };
    }

    /*
     * Where this pair would actually bind today: its reserved ports,
     * or their DBPA bumps if occupied. Observes only; binds nothing
     * permanently and records nothing (recording is an open question).
     */
    async function describePair(pairIndex, options = {}) {
        const pair = siblingPairPorts(pairIndex);
        const ubi = await resolveDbpaPort(pair.unelevated_ubi_port, isPortAvailable);
        const orchestrator = await resolveDbpaPort(pair.orchestrator_port, isPortAvailable);

        if (options.record !== false) {
            const now = new Date().toISOString();

            for (const [serviceName, resolution] of [
                ['unelevated_ubi', ubi],
                ['bughub_orchestrator', orchestrator]
            ]) {
                if (resolution.dbpa_applied) {
                    recordDbpaBump(database, {
                        instance_id: options.instance_id || null,
                        pair_index: pairIndex,
                        service_name: serviceName,
                        requested_port: resolution.requested_port,
                        bound_port: resolution.bound_port,
                        bumps: resolution.bumps,
                        reason: 'sibling_pair_port_occupied'
                    }, now);
                }
            }

            recordLifecycleEvent(database, options.instance_id, 'sibling_pair_described', {
                pair_index: pairIndex,
                unelevated_ubi: ubi,
                orchestrator
            }, now);
        }

        return {
            ...pair,
            reserved: true,
            unelevated_ubi: ubi,
            orchestrator,
            leasable_cells: cellsForPair(pairIndex).map(cell => ({
                cell_start: cell.cell_start,
                cell_end: cell.cell_end,
                emergency_reserve_port: cell.emergency_reserve_port
            })),
            max_cells: MAX_CELLS_PER_INSTANCE,
            max_services: MAX_SERVICES_PER_INSTANCE
        };
    }

    function getLeaseAllocations(blockId) {
        return database.prepare(`
            SELECT
                allocation_id,
                service_name,
                port,
                protocol,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocations
            WHERE block_id = ?
            ORDER BY port DESC
        `).all(blockId);
    }

    function listLeases() {
        const blocks = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                service_count,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocation_blocks
            ORDER BY allocated_at DESC
        `).all();

        return {
            status: 200,
            body: {
                lease_count: blocks.length,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_size: CELL_SIZE,
                usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                max_pairs: MAX_PAIRS,
                max_cells_per_instance: MAX_CELLS_PER_INSTANCE,
                leases: blocks.map(block => ({
                    ...block,
                    allocation_count: getLeaseAllocations(block.block_id).length
                }))
            }
        };
    }

    function getLease(blockId) {
        if (!blockId) {
            return {
                status: 400,
                body: {
                    error: 'block_id is required'
                }
            };
        }

        const block = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                service_count,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocation_blocks
            WHERE block_id = ?
        `).get(blockId);

        if (!block) {
            return {
                status: 404,
                body: {
                    error: `Port block not found: ${blockId}`
                }
            };
        }

        const allocations = getLeaseAllocations(blockId);

        const cells = [];
        let currentCell = null;

        for (const allocation of allocations) {
            const cellStart = Math.floor(allocation.port / CELL_SIZE) * CELL_SIZE;
            const cellEnd = cellStart + CELL_SIZE - 1;

            if (!currentCell || currentCell.cell_start !== cellStart) {
                currentCell = {
                    cell_start: cellStart,
                    cell_end: cellEnd,
                    emergency_reserve_port: cellStart
                };

                cells.push(currentCell);
            }
        }

        return {
            status: 200,
            body: {
                ...block,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_size: CELL_SIZE,
                usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                cells,
                allocation_count: allocations.length,
                allocations
            }
        };
    }

    async function verifyLease(blockId) {
        if (!blockId) {
            return {
                status: 400,
                body: {
                    error: 'block_id is required'
                }
            };
        }

        const block = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                service_count,
                allocation_mode,
                lease_state,
                allocated_at,
                released_at
            FROM port_allocation_blocks
            WHERE block_id = ?
        `).get(blockId);

        if (!block) {
            return {
                status: 404,
                body: {
                    error: `Port block not found: ${blockId}`
                }
            };
        }

        if (block.lease_state !== 'active') {
            return {
                status: 409,
                body: {
                    error: 'Port block is not active',
                    block_id: block.block_id,
                    lease_state: block.lease_state,
                    message: 'Only an active lease can be verified.',
                    workaround: 'Request a new lease if the required ports are needed again.'
                }
            };
        }

        const allocations = getLeaseAllocations(blockId)
            .filter(allocation => allocation.lease_state === 'active');

        const verificationStartedAt = new Date().toISOString();
        const ports = [];
        let verifiedCount = 0;
        let conflictCount = 0;

        for (const allocation of allocations) {
            const available = await isPortAvailable(allocation.port);

            if (available) {
                verifiedCount++;

                ports.push({
                    port: allocation.port,
                    state: 'verified',
                    authority: 'bughub',
                    allocation_id: allocation.allocation_id,
                    service_name: allocation.service_name,
                    message: `Port ${allocation.port} is recorded active by BUGHUB and is currently bindable.`
                });

                continue;
            }

            conflictCount++;

            const conflict = getPortConflict(allocation.port);

            ports.push({
                port: allocation.port,
                state: 'external_conflict',
                authority: conflict.authority,
                allocation_id: allocation.allocation_id,
                service_name: allocation.service_name,
                message: conflict.message,
                workaround: conflict.workaround,
                dbpa_suggestion: dbpaSequence(allocation.port).slice(1)
            });
        }

        const verificationCompletedAt = new Date().toISOString();
        const verificationState = conflictCount === 0
            ? 'verified'
            : 'degraded';

        recordLifecycleEvent(database, block.instance_id, 'port_lease_verified', {
            block_id: blockId,
            verification_state: verificationState,
            port_count: allocations.length,
            verified_count: verifiedCount,
            conflict_count: conflictCount
        }, verificationCompletedAt);

        logger.warn('Sibling-pair cell lease verification completed', {
            block_id: blockId,
            instance_id: block.instance_id,
            verification_state: verificationState,
            port_count: allocations.length,
            verified_count: verifiedCount,
            conflict_count: conflictCount
        });

        return {
            status: 200,
            body: {
                block_id: block.block_id,
                instance_id: block.instance_id,
                lease_state: block.lease_state,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_size: CELL_SIZE,
                usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                jurisdiction: jurisdiction(),
                verification_state: verificationState,
                verification_started_at: verificationStartedAt,
                verification_completed_at: verificationCompletedAt,
                port_count: allocations.length,
                verified_count: verifiedCount,
                conflict_count: conflictCount,
                ports,
                policy: 'BUGHUB does not terminate unrelated processes automatically.',
                note: 'Verification observes port availability only. It does not terminate, restart, close, or release another process.'
            }
        };
    }

    async function requestLease(instanceId, serviceCount, contiguous = false, options = {}) {
        if (!instanceId) {
            return {
                status: 400,
                body: {
                    error: 'instance_id is required'
                }
            };
        }

        if (!Number.isInteger(serviceCount) || serviceCount < 1) {
            return {
                status: 400,
                body: {
                    error: 'service_count must be a positive integer'
                }
            };
        }

        if (serviceCount > MAX_SERVICES_PER_INSTANCE) {
            return {
                status: 400,
                body: {
                    error: `service_count ${serviceCount} exceeds the maximum of ${MAX_SERVICES_PER_INSTANCE} usable ports per instance (six cells of nine usable ports; the 0-ending port of each cell is emergency reserve)`,
                    max_services_per_instance: MAX_SERVICES_PER_INSTANCE,
                    max_cells_per_instance: MAX_CELLS_PER_INSTANCE,
                    workaround: 'Request at most 54 services for one instance, or use another sibling pair.'
                }
            };
        }

        const pairIndexColumn = instanceHasPairIndexColumn()
            ? ', pair_index'
            : '';

        const instance = database.prepare(`
            SELECT instance_id${pairIndexColumn}
            FROM bugworld_instances
            WHERE instance_id = ?
        `).get(instanceId);

        if (!instance) {
            return {
                status: 404,
                body: {
                    error: `BUGWORLD instance not found: ${instanceId}`
                }
            };
        }

        const pairIndex = resolvePairIndex(instance, options);

        if (!isValidPairIndex(pairIndex)) {
            return {
                status: 400,
                body: {
                    error: `pair_index is required and must be an integer between 1 and ${MAX_PAIRS}; cells are leased only inside that pair's hundred-block`,
                    workaround: 'Pass pair_index in the lease request, record it on the instance, or set config.pairIndex for this Orchestrator.'
                }
            };
        }

        if (contiguous === true) {
            return {
                status: 400,
                body: {
                    error: 'Contiguous allocation is not supported by the cellular allocator',
                    policy: 'BUGHUB leases downward 10-port cells inside the pair hundred-block, with the 0-ending port of each cell held in reserve for emergencies.',
                    workaround: 'Submit the request without contiguous=true.'
                }
            };
        }

        const heldCellStarts = activeCellsForInstance(instanceId);
        const cellsRequired = Math.ceil(serviceCount / USABLE_PORTS_PER_CELL);

        if (heldCellStarts.length + cellsRequired > MAX_CELLS_PER_INSTANCE) {
            recordLifecycleEvent(database, instanceId, 'port_lease_refused', {
                reason: 'instance_cell_limit_reached',
                pair_index: pairIndex,
                service_count: serviceCount,
                cells_already_held: heldCellStarts.length,
                cells_required: cellsRequired,
                max_cells_per_instance: MAX_CELLS_PER_INSTANCE
            }, new Date().toISOString());

            return {
                status: 409,
                body: {
                    error: 'Instance cell limit reached',
                    instance_id: instanceId,
                    pair_index: pairIndex,
                    cells_already_held: heldCellStarts.length,
                    cells_required: cellsRequired,
                    max_cells_per_instance: MAX_CELLS_PER_INSTANCE,
                    policy: 'At most six cells (endings 40-99) may be leased to one instance; the years 2026-2031 are reserved. That is it; do not give any more.',
                    workaround: 'Release an existing lease, request fewer services, or use another sibling pair.'
                }
            };
        }

        const allocation = await allocateCells(pairIndex, serviceCount, heldCellStarts);

        if (allocation.selectedCells.length < allocation.cellsRequired) {
            recordLifecycleEvent(database, instanceId, 'port_lease_refused', {
                reason: 'insufficient_bindable_cells_in_pair_block',
                pair_index: pairIndex,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_available: allocation.selectedCells.length,
                rejected_cells: allocation.rejectedCells
            }, new Date().toISOString());

            logger.warn('Sibling-pair cell allocation incomplete', {
                instance_id: instanceId,
                pair_index: pairIndex,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_selected: allocation.selectedCells.length,
                rejected_cells: allocation.rejectedCells
            });

            return {
                status: 409,
                body: {
                    error: 'Insufficient bindable port cells available in this pair hundred-block',
                    instance_id: instanceId,
                    pair_index: pairIndex,
                    requested_service_count: serviceCount,
                    cells_required: allocation.cellsRequired,
                    cells_available: allocation.selectedCells.length,
                    cell_size: CELL_SIZE,
                    usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                    allocation_strategy: ALLOCATION_STRATEGY,
                    pair: siblingPairPorts(pairIndex),
                    rejected_cells: allocation.rejectedCells,
                    policy: 'BUGHUB does not terminate unrelated processes automatically, and does not lease outside the pair hundred-block.',
                    workaround: 'Release inactive BUGHUB leases, resolve external conflicts through their owning service lifecycle procedure, request fewer services, or apply the DBPA strategy to a colliding service port.'
                }
            };
        }

        const blockId = crypto.randomUUID();
        const now = new Date().toISOString();
        const cellStarts = allocation.selectedCells.map(cell => cell.cell_start);
        const cellEnds = allocation.selectedCells.map(cell => cell.cell_end);

        database.exec('BEGIN');

        try {
            database.prepare(`
                INSERT INTO port_allocation_blocks (
                    block_id,
                    instance_id,
                    start_port,
                    end_port,
                    service_count,
                    allocation_mode,
                    lease_state,
                    allocated_at,
                    pair_index,
                    cell_direction,
                    jurisdiction_authority,
                    seniority
                )
                VALUES (?, ?, ?, ?, ?, ?, 'active', ?, ?, 'downward', 'bughub_orchestrator', ?)
            `).run(
                blockId,
                instanceId,
                Math.min(...cellStarts),
                Math.max(...cellEnds),
                serviceCount,
                ALLOCATION_MODE,
                now,
                pairIndex,
                config && config.seniority !== undefined ? String(config.seniority) : null
            );

            database.prepare(`
                UPDATE bugworld_instances
                SET pair_index = ?,
                    seniority = COALESCE(seniority, ?),
                    updated_at = ?
                WHERE instance_id = ?
            `).run(
                pairIndex,
                config && config.seniority !== undefined ? String(config.seniority) : null,
                now,
                instanceId
            );

            database.prepare(`
                UPDATE sibling_pairs
                SET instance_id = ?,
                    seniority = COALESCE(seniority, ?),
                    updated_at = ?
                WHERE pair_index = ?
            `).run(
                instanceId,
                config && config.seniority !== undefined ? String(config.seniority) : null,
                now,
                pairIndex
            );

            const allocations = [];
            let serviceIndex = 0;

            for (const selectedCell of allocation.selectedCells) {
                for (const port of selectedCell.usable_ports) {
                    if (serviceIndex >= serviceCount) {
                        break;
                    }

                    const serviceName = `service_${serviceIndex + 1}`;

                    const existing = database.prepare(`
                        SELECT allocation_id
                        FROM port_allocations
                        WHERE port = ?
                    `).get(port);

                    let allocationId;

                    if (existing) {
                        allocationId = existing.allocation_id;

                        database.prepare(`
                            UPDATE port_allocations
                            SET instance_id = ?,
                                service_name = ?,
                                allocation_mode = ?,
                                lease_state = 'active',
                                allocated_at = ?,
                                released_at = NULL,
                                block_id = ?,
                                pair_index = ?,
                                cell_start = ?
                            WHERE allocation_id = ?
                        `).run(
                            instanceId,
                            serviceName,
                            ALLOCATION_MODE,
                            now,
                            blockId,
                            pairIndex,
                            selectedCell.cell_start,
                            allocationId
                        );
                    }
                    else {
                        allocationId = crypto.randomUUID();

                        database.prepare(`
                            INSERT INTO port_allocations (
                                allocation_id,
                                instance_id,
                                service_name,
                                port,
                                protocol,
                                allocation_mode,
                                lease_state,
                                allocated_at,
                                block_id,
                                pair_index,
                                cell_start
                            )
                            VALUES (?, ?, ?, ?, 'tcp', ?, 'active', ?, ?, ?, ?)
                        `).run(
                            allocationId,
                            instanceId,
                            serviceName,
                            port,
                            ALLOCATION_MODE,
                            now,
                            blockId,
                            pairIndex,
                            selectedCell.cell_start
                        );
                    }

                    allocations.push({
                        allocation_id: allocationId,
                        service_name: serviceName,
                        port
                    });

                    serviceIndex++;
                }
            }

            recordLifecycleEvent(database, instanceId, 'port_lease_allocated', {
                block_id: blockId,
                pair_index: pairIndex,
                service_count: serviceCount,
                allocation_strategy: ALLOCATION_STRATEGY,
                cell_direction: 'downward',
                cells: allocation.selectedCells.map(cell => ({
                    cell_start: cell.cell_start,
                    cell_end: cell.cell_end,
                    emergency_reserve_port: cell.emergency_reserve_port
                })),
                allocations
            }, now);

            database.exec('COMMIT');

            logger.info('Sibling-pair cell lease allocated', {
                instance_id: instanceId,
                pair_index: pairIndex,
                block_id: blockId,
                service_count: serviceCount,
                cells_required: allocation.cellsRequired,
                cells_selected: allocation.selectedCells.length,
                allocation_strategy: ALLOCATION_STRATEGY
            });

            return {
                status: 201,
                body: {
                    block_id: blockId,
                    instance_id: instanceId,
                    pair_index: pairIndex,
                    pair: siblingPairPorts(pairIndex),
                    allocation_mode: ALLOCATION_MODE,
                    allocation_strategy: ALLOCATION_STRATEGY,
                    cell_size: CELL_SIZE,
                    usable_ports_per_cell: USABLE_PORTS_PER_CELL,
                    jurisdiction: jurisdiction(),
                    service_count: serviceCount,
                    cells_required: allocation.cellsRequired,
                    cells: allocation.selectedCells.map(cell => ({
                        cell_start: cell.cell_start,
                        cell_end: cell.cell_end,
                        emergency_reserve_port: cell.emergency_reserve_port,
                        emergency_reserve_state: cell.emergency_reserve_state
                    })),
                    allocations
                }
            };
        }
        catch (error) {
            database.exec('ROLLBACK');
            logger.error('Sibling-pair cell lease failed', {
                error: error.message
            });

            return {
                status: 500,
                body: {
                    error: error.message
                }
            };
        }
    }

    function releaseLease(blockId) {
        if (!blockId) {
            return {
                status: 400,
                body: {
                    error: 'block_id is required'
                }
            };
        }

        const block = database.prepare(`
            SELECT
                block_id,
                instance_id,
                start_port,
                end_port,
                lease_state
            FROM port_allocation_blocks
            WHERE block_id = ?
        `).get(blockId);

        if (!block) {
            return {
                status: 404,
                body: {
                    error: `Port block not found: ${blockId}`
                }
            };
        }

        if (block.lease_state !== 'active') {
            return {
                status: 409,
                body: {
                    error: 'Port block is not active',
                    block_id: block.block_id,
                    lease_state: block.lease_state,
                    message: 'This port block has already been released or is otherwise not active.',
                    workaround: 'No further release action is required.'
                }
            };
        }

        const now = new Date().toISOString();

        database.exec('BEGIN');

        try {
            database.prepare(`
                UPDATE port_allocations
                SET lease_state = 'released',
                    released_at = ?
                WHERE block_id = ?
                  AND lease_state = 'active'
            `).run(now, blockId);

            database.prepare(`
                UPDATE port_allocation_blocks
                SET lease_state = 'released',
                    released_at = ?
                WHERE block_id = ?
            `).run(now, blockId);

            recordLifecycleEvent(database, block.instance_id, 'port_lease_released', {
                block_id: blockId,
                released_at: now
            }, now);

            database.exec('COMMIT');

            logger.info('Sibling-pair cell lease released', {
                block_id: blockId,
                instance_id: block.instance_id
            });

            return {
                status: 200,
                body: {
                    block_id: blockId,
                    instance_id: block.instance_id,
                    lease_state: 'released',
                    released_at: now,
                    allocation_strategy: ALLOCATION_STRATEGY,
                    message: 'BUGHUB lease records were released. The allocator does not terminate or close processes directly.',
                    note: 'If an unrelated process still holds a port, it must be stopped through its own controlled lifecycle procedure before that port can be leased again.'
                }
            };
        }
        catch (error) {
            database.exec('ROLLBACK');
            logger.error('Sibling-pair cell release failed', {
                error: error.message
            });

            return {
                status: 500,
                body: {
                    error: error.message
                }
            };
        }
    }

    return {
        listLeases,
        getLease,
        requestLease,
        verifyLease,
        releaseLease,
        describePair,
        recordDbpaBump(bump) {
            return recordDbpaBump(database, bump, new Date().toISOString());
        }
    };
}

module.exports = {
    createPortAllocator,
    CELL_SIZE,
    USABLE_PORTS_PER_CELL,
    MAX_PAIRS,
    MAX_CELLS_PER_INSTANCE,
    MAX_SERVICES_PER_INSTANCE,
    ALLOCATION_STRATEGY,
    isValidPairIndex,
    siblingPairPorts,
    siblingPairTable,
    reservedSiblingPorts,
    isReservedSiblingPort,
    isEmergencyReservePort,
    cellsForPair,
    usablePortsInCell,
    isLeasableCellPort,
    dbpaSequence,
    resolveDbpaPort,
    ensureV22Schema,
    seedReservations,
    recordLifecycleEvent,
    recordDbpaBump
};
