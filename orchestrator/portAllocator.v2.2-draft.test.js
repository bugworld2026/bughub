'use strict';

/*
 * Tests for portAllocator.v2.2-draft.js — DRAFT v2.2, pre-foundation,
 * Bugworld 2026, not locked. Run: node --test portAllocator.v2.2-draft.test.js
 * No new dependencies: node:test, node:sqlite, node:http only.
 * Every database here is throwaway (in-memory or /tmp); the running
 * bugbase.db and the services on 2026/5005 are never touched. The
 * integration test boots a test Orchestrator on port 15026.
 */

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const http = require('node:http');
const os = require('node:os');
const path = require('node:path');
const { spawn } = require('node:child_process');
const { DatabaseSync } = require('node:sqlite');

const allocatorModule = require('./portAllocator.v2.2-draft');
const {
    createPortAllocator,
    siblingPairTable,
    siblingPairPorts,
    reservedSiblingPorts,
    cellsForPair,
    dbpaSequence,
    resolveDbpaPort
} = allocatorModule;

const logger = { info() {}, warn() {}, error() {} };

const BASE_SCHEMA = `
CREATE TABLE bugworld_instances (
    instance_id TEXT PRIMARY KEY,
    instance_name TEXT NOT NULL,
    root_path TEXT NOT NULL UNIQUE,
    is_primary INTEGER NOT NULL DEFAULT 0,
    guid_ba TEXT, guid_ca TEXT,
    status TEXT NOT NULL DEFAULT 'registered',
    created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
    workspace_root TEXT, protocol_version TEXT,
    health TEXT DEFAULT 'unknown',
    registered_at TEXT, last_heartbeat_at TEXT, deregistered_at TEXT
);
CREATE TABLE port_allocations (
    allocation_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    service_name TEXT NOT NULL,
    port INTEGER NOT NULL UNIQUE,
    protocol TEXT NOT NULL DEFAULT 'tcp',
    allocation_mode TEXT NOT NULL,
    lease_state TEXT NOT NULL DEFAULT 'active',
    allocated_at TEXT NOT NULL, released_at TEXT, block_id TEXT
);
CREATE TABLE port_allocation_blocks (
    block_id TEXT PRIMARY KEY,
    instance_id TEXT NOT NULL,
    start_port INTEGER NOT NULL, end_port INTEGER NOT NULL,
    service_count INTEGER NOT NULL,
    allocation_mode TEXT NOT NULL,
    lease_state TEXT NOT NULL DEFAULT 'active',
    allocated_at TEXT NOT NULL, released_at TEXT
);
CREATE TABLE port_reservations (
    reservation_id TEXT PRIMARY KEY,
    range_start INTEGER NOT NULL, range_end INTEGER NOT NULL,
    scope TEXT NOT NULL, owner TEXT NOT NULL, authority TEXT NOT NULL,
    reason TEXT NOT NULL, reserved_at TEXT NOT NULL, released_at TEXT,
    UNIQUE (range_start, range_end, scope)
);
CREATE TABLE lifecycle_events (
    event_id TEXT PRIMARY KEY,
    instance_id TEXT, event_type TEXT NOT NULL,
    event_status TEXT NOT NULL DEFAULT 'recorded',
    payload_json TEXT, created_at TEXT NOT NULL
);
INSERT INTO port_reservations VALUES
    ('bughub-secondary-lease-pool', 5000, 5999, 'bughub_secondary_lease',
     'Custom applications', 'BUGHUB', 'Initial pool.', '2026-12-16T00:00:00Z', NULL);
`;

function freshAllocator(config = {}) {
    const database = new DatabaseSync(':memory:');
    database.exec(BASE_SCHEMA);

    const now = new Date().toISOString();
    const insert = database.prepare(`
        INSERT INTO bugworld_instances
            (instance_id, instance_name, root_path, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?)
    `);
    insert.run('instance-pair-1', 'pair-one', '/tmp/pair-one', now, now);
    insert.run('instance-pair-2', 'pair-two', '/tmp/pair-two', now, now);

    const allocator = createPortAllocator(
        database,
        { pairIndex: 1, seniority: 'root', ...config },
        logger
    );

    return { database, allocator };
}

function count(database, sql, ...params) {
    return database.prepare(sql).get(...params).count;
}

test('pair port table 1-10', () => {
    const table = siblingPairTable();
    assert.equal(table.length, 10);
    assert.deepEqual(
        table.map(pair => [pair.unelevated_ubi_port, pair.orchestrator_port]),
        [
            [5005, 5026], [5105, 5126], [5205, 5226], [5305, 5326],
            [5405, 5426], [5505, 5526], [5605, 5626], [5705, 5726],
            [5805, 5826], [5905, 5926]
        ]
    );
    assert.throws(() => siblingPairPorts(0), RangeError);
    assert.throws(() => siblingPairPorts(11), RangeError);
});

test('pair 2 cell order is exactly the worked example, working down', () => {
    assert.deepEqual(
        cellsForPair(2).map(cell => [cell.cell_start, cell.cell_end]),
        [
            [5190, 5199], [5180, 5189], [5170, 5179],
            [5160, 5169], [5150, 5159], [5140, 5149]
        ]
    );
    assert.deepEqual(cellsForPair(2)[0].usable_ports,
        [5199, 5198, 5197, 5196, 5195, 5194, 5193, 5192, 5191]);
});

test('reserved sibling ports and zero ports are never leased as cells', async () => {
    const { allocator } = freshAllocator();

    for (let pairIndex = 1; pairIndex <= 10; pairIndex++) {
        for (const cell of cellsForPair(pairIndex)) {
            for (const port of cell.usable_ports) {
                assert.ok(!reservedSiblingPorts().includes(port), `reserved ${port}`);
                assert.notEqual(port % 10, 0, `zero port ${port}`);
                const ending = port % 100;
                assert.ok(ending >= 40 && ending <= 99, `ending ${ending}`);
            }
        }
    }

    const lease = await allocator.requestLease('instance-pair-2', 54, false, { pair_index: 2 });
    assert.equal(lease.status, 201);
    assert.equal(lease.body.allocations.length, 54);
    for (const allocation of lease.body.allocations) {
        assert.ok(!reservedSiblingPorts().includes(allocation.port));
        assert.notEqual(allocation.port % 10, 0);
    }
});

test('max six cells per instance, then refusal; rows land in bugbase.db', async () => {
    const { database, allocator } = freshAllocator();

    const first = await allocator.requestLease('instance-pair-2', 9, false, { pair_index: 2 });
    assert.equal(first.status, 201);
    assert.deepEqual(first.body.cells.map(cell => cell.cell_start), [5190]);
    assert.deepEqual(first.body.allocations.map(a => a.port),
        [5199, 5198, 5197, 5196, 5195, 5194, 5193, 5192, 5191]);

    const rest = await allocator.requestLease('instance-pair-2', 45, false, { pair_index: 2 });
    assert.equal(rest.status, 201);
    assert.deepEqual(rest.body.cells.map(cell => cell.cell_start),
        [5180, 5170, 5160, 5150, 5140]);

    const refused = await allocator.requestLease('instance-pair-2', 1, false, { pair_index: 2 });
    assert.equal(refused.status, 409);
    assert.equal(refused.body.error, 'Instance cell limit reached');

    const tooMany = await allocator.requestLease('instance-pair-1', 55, false, { pair_index: 1 });
    assert.equal(tooMany.status, 400);

    // Everything through the database:
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_allocation_blocks WHERE lease_state='active'"), 2);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active' AND pair_index=2"), 54);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_allocations WHERE port % 10 = 0"), 0);
    assert.equal(count(database,
        'SELECT COUNT(*) AS count FROM sibling_pairs'), 10);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_reservations WHERE scope='sibling_pair_reserved'"), 10);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_reservations WHERE scope='emergency_zero_reserve'"), 60);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_reservations WHERE reservation_id='bughub-secondary-lease-pool' AND released_at IS NOT NULL"), 1);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM lifecycle_events WHERE event_type='port_lease_allocated'"), 2);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM lifecycle_events WHERE event_type='port_lease_refused'"), 1);

    const instance = database.prepare(
        'SELECT pair_index, seniority FROM bugworld_instances WHERE instance_id = ?'
    ).get('instance-pair-2');
    assert.equal(instance.pair_index, 2);
});

test('pair 1 leases its own block only, downward from 5090', async () => {
    const { allocator } = freshAllocator();
    const lease = await allocator.requestLease('instance-pair-1', 54, false, { pair_index: 1 });
    assert.equal(lease.status, 201);
    assert.deepEqual(lease.body.cells.map(cell => cell.cell_start),
        [5090, 5080, 5070, 5060, 5050, 5040]);
    assert.ok(lease.body.allocations.every(a => a.port >= 5041 && a.port <= 5099));
});

test('DBPA bump sequence and resolver', async () => {
    assert.deepEqual(dbpaSequence(5005), [5005, 15005, 25005, 35005, 45005, 55005, 65005]);
    assert.deepEqual(dbpaSequence(5026).slice(0, 3), [5026, 15026, 25026]);

    const occupied = new Set([5005, 15005]);
    const resolved = await resolveDbpaPort(5005, async port => !occupied.has(port));
    assert.deepEqual(resolved, {
        requested_port: 5005, bound_port: 25005, bumps: 2, dbpa_applied: true
    });

    const free = await resolveDbpaPort(5126, async () => true);
    assert.equal(free.bound_port, 5126);
    assert.equal(free.dbpa_applied, false);
});

test('collision with an occupied cell port skips that cell', async () => {
    const { database, allocator } = freshAllocator();
    const blocker = http.createServer();

    await new Promise(resolve => blocker.listen(5199, '127.0.0.1', resolve));

    try {
        const lease = await allocator.requestLease('instance-pair-2', 9, false, { pair_index: 2 });
        assert.equal(lease.status, 201);
        assert.deepEqual(lease.body.cells.map(cell => cell.cell_start), [5180]);
        assert.ok(!lease.body.allocations.some(a => a.port === 5199));
    } finally {
        await new Promise(resolve => blocker.close(resolve));
    }

    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_allocations WHERE port = 5199"), 0);
});

test('describePair records a DBPA bump in port_bumps when a pair port is occupied', async () => {
    const { database, allocator } = freshAllocator();
    const blocker = http.createServer();

    // 5126 is pair 2's Orchestrator port; occupy it for the test.
    await new Promise(resolve => blocker.listen(5126, '127.0.0.1', resolve));

    try {
        const described = await allocator.describePair(2, { instance_id: 'instance-pair-2' });
        assert.equal(described.orchestrator.requested_port, 5126);
        assert.equal(described.orchestrator.bound_port, 15126);
        assert.equal(described.orchestrator.bumps, 1);
    } finally {
        await new Promise(resolve => blocker.close(resolve));
    }

    const bump = database.prepare(
        'SELECT * FROM port_bumps WHERE requested_port = 5126'
    ).get();
    assert.ok(bump);
    assert.equal(bump.bound_port, 15126);
    assert.equal(bump.pair_index, 2);
    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM lifecycle_events WHERE event_type='dbpa_bump_recorded'"), 1);
});

test('release and verify keep the original response shape', async () => {
    const { allocator } = freshAllocator();
    const lease = await allocator.requestLease('instance-pair-2', 9, false, { pair_index: 2 });
    assert.equal(lease.status, 201);

    const verified = await allocator.verifyLease(lease.body.block_id);
    assert.equal(verified.status, 200);
    assert.equal(verified.body.verification_state, 'verified');
    assert.equal(verified.body.port_count, 9);

    const released = allocator.releaseLease(lease.body.block_id);
    assert.equal(released.status, 200);
    assert.equal(released.body.lease_state, 'released');

    const again = allocator.releaseLease(lease.body.block_id);
    assert.equal(again.status, 409);
});

test('integration: test Orchestrator boots on 15026 and leases through bugbase.db', async () => {
    const here = __dirname;
    const runningSrc = '/home/hatch/.bughub/src';
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-test-'));
    const src = path.join(root, 'src');

    fs.mkdirSync(path.join(src, 'routes'), { recursive: true });
    fs.mkdirSync(path.join(src, 'config'), { recursive: true });
    fs.mkdirSync(path.join(root, 'config'), { recursive: true });
    fs.mkdirSync(path.join(root, 'db'), { recursive: true });

    const copies = [
        [path.join(runningSrc, 'main.js'), path.join(src, 'main.js')],
        [path.join(here, 'serviceFactory.v2.2-draft.js'), path.join(src, 'serviceFactory.js')],
        [path.join(here, 'config.v2.2-draft.js'), path.join(src, 'config.js')],
        [path.join(here, 'database.v2.2-draft.js'), path.join(src, 'database.js')],
        [path.join(runningSrc, 'logger.js'), path.join(src, 'logger.js')],
        [path.join(here, 'portAllocator.v2.2-draft.js'), path.join(src, 'portAllocator.js')],
        [path.join(here, 'leaseRoutes.v2.2-draft.js'), path.join(src, 'routes', 'leaseRoutes.js')],
        [path.join(here, 'defaults.v2.2-draft.json'), path.join(src, 'config', 'defaults.json')]
    ];

    for (const route of ['healthRoutes', 'machineRoutes', 'reservationRoutes', 'instanceRoutes']) {
        copies.push([
            path.join(runningSrc, 'routes', `${route}.js`),
            path.join(src, 'routes', `${route}.js`)
        ]);
    }

    for (const [from, to] of copies) {
        fs.copyFileSync(from, to);
    }

    fs.writeFileSync(path.join(root, 'config', 'bughub.json'), JSON.stringify({
        schema_version: 1,
        machine_name: 'v22-test',
        database: { driver: 'node:sqlite' },
        control: { listen_host: '127.0.0.1', listen_port: 2026, api_prefix: '/bughub/v1' },
        port_doctrine: { pair_index: 2, seniority: 'pair-2' }
    }, null, 2));

    const databasePath = path.join(root, 'db', 'bugbase.db');
    const setup = new DatabaseSync(databasePath);
    setup.exec(fs.readFileSync('/home/hatch/.bughub/runtime/bugbase-schema.sql', 'utf8'));
    setup.close();

    const child = spawn(process.execPath, [path.join(src, 'main.js')], {
        env: {
            ...process.env,
            BUGHUB_ROOT: root,
            BUGHUB_LISTEN_PORT: '15026'
        },
        stdio: ['ignore', 'pipe', 'pipe']
    });

    let output = '';
    child.stdout.on('data', chunk => { output += chunk; });
    child.stderr.on('data', chunk => { output += chunk; });

    try {
        let health = null;

        for (let attempt = 0; attempt < 50 && !health; attempt++) {
            try {
                const response = await fetch('http://127.0.0.1:15026/bughub/v1/health');
                if (response.ok) {
                    health = await response.json();
                }
            } catch {
                await new Promise(resolve => setTimeout(resolve, 100));
            }
        }

        assert.ok(health, `test Orchestrator did not come up. Output:\n${output}`);
        assert.equal(health.status, 'ok');

        const register = await fetch('http://127.0.0.1:15026/bughub/v1/instances/register', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                instance_id: 'instance-pair-2',
                instance_name: 'pair-two',
                root_path: root
            })
        });
        assert.equal(register.status, 201);

        const leaseResponse = await fetch('http://127.0.0.1:15026/bughub/v1/port-leases/request', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                instance_id: 'instance-pair-2',
                service_count: 18,
                pair_index: 2
            })
        });
        const lease = await leaseResponse.json();
        assert.equal(leaseResponse.status, 201, JSON.stringify(lease));
        assert.deepEqual(lease.cells.map(cell => cell.cell_start), [5190, 5180]);
        assert.equal(lease.allocations.length, 18);
        assert.equal(lease.allocations[0].port, 5199);
    } finally {
        child.kill('SIGTERM');
        await new Promise(resolve => child.once('exit', resolve));
    }

    const check = new DatabaseSync(databasePath, { readOnly: true });
    assert.equal(count(check,
        "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active' AND pair_index=2"), 18);
    assert.equal(count(check, 'SELECT COUNT(*) AS count FROM sibling_pairs'), 10);
    assert.equal(count(check,
        "SELECT COUNT(*) AS count FROM port_reservations WHERE scope='emergency_zero_reserve'"), 60);
    assert.equal(count(check,
        "SELECT COUNT(*) AS count FROM lifecycle_events WHERE event_type='port_lease_allocated'"), 1);
    check.close();

    fs.rmSync(root, { recursive: true, force: true });
});
