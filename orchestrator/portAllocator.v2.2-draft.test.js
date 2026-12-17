'use strict';

/*
 * Tests for portAllocator.v2.2-draft.js — DRAFT v2.2, pre-foundation,
 * Bugworld 2026, not locked. Run: node --test portAllocator.v2.2-draft.test.js
 * No new dependencies: node:test, node:sqlite, node:http only.
 * Every database and directory here is throwaway (in-memory or
 * /tmp); the running bugbase.db, the live install and the live
 * ports 5005/5026/5105/5126 are never bound or touched — port
 * occupation is simulated with an injected checker. The
 * integration test boots a test Orchestrator on throwaway port
 * 15026 from stub companions, not from the running .bughub/src.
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
    resolveDbpaPort,
    determineHierarchy,
    canonicalRootServices,
    canonicalServicesForPair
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

function freshAllocator(config = {}, occupiedPorts = []) {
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
        {
            pairIndex: 1,
            seniority: 'root',
            // Simulated occupation: tests never bind a real port
            // (in particular never 5005/5026/5105/5126).
            isPortAvailable: async port => !occupiedPorts.includes(port),
            ...config
        },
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
    // 5199 simulated occupied via the injected checker; no binding.
    const { database, allocator } = freshAllocator({}, [5199]);

    const lease = await allocator.requestLease('instance-pair-2', 9, false, { pair_index: 2 });
    assert.equal(lease.status, 201);
    assert.deepEqual(lease.body.cells.map(cell => cell.cell_start), [5180]);
    assert.ok(!lease.body.allocations.some(a => a.port === 5199));

    assert.equal(count(database,
        "SELECT COUNT(*) AS count FROM port_allocations WHERE port = 5199"), 0);
});

test('describePair records a DBPA bump in port_bumps when a pair port is occupied', async () => {
    // 5126 is pair 2's Orchestrator port; simulated occupied via
    // the injected checker — the live port is never bound.
    const { database, allocator } = freshAllocator({}, [5126]);

    const described = await allocator.describePair(2, { instance_id: 'instance-pair-2' });
    assert.equal(described.orchestrator.requested_port, 5126);
    assert.equal(described.orchestrator.bound_port, 15126);
    assert.equal(described.orchestrator.bumps, 1);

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

    const released = await allocator.releaseLease(lease.body.block_id);
    assert.equal(released.status, 200);
    assert.equal(released.body.lease_state, 'released');

    const again = await allocator.releaseLease(lease.body.block_id);
    assert.equal(again.status, 409);
});

test('integration: test Orchestrator boots on 15026 and leases through bugbase.db', async () => {
    const here = __dirname;
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-test-'));
    const src = path.join(root, 'src');

    fs.mkdirSync(path.join(src, 'routes'), { recursive: true });
    fs.mkdirSync(path.join(src, 'config'), { recursive: true });
    fs.mkdirSync(path.join(root, 'config'), { recursive: true });
    fs.mkdirSync(path.join(root, 'db'), { recursive: true });

    // Only orchestrator-strand drafts are copied; main/logger and
    // the non-lease routes are throwaway stubs written here, so
    // the running .bughub/src is never read or touched.
    const copies = [
        [path.join(here, 'serviceFactory.v2.2-draft.js'), path.join(src, 'serviceFactory.js')],
        [path.join(here, 'config.v2.2-draft.js'), path.join(src, 'config.js')],
        [path.join(here, 'database.v2.2-draft.js'), path.join(src, 'database.js')],
        [path.join(here, 'portAllocator.v2.2-draft.js'), path.join(src, 'portAllocator.js')],
        [path.join(here, 'leaseRoutes.v2.2-draft.js'), path.join(src, 'routes', 'leaseRoutes.js')],
        [path.join(here, 'defaults.v2.2-draft.json'), path.join(src, 'config', 'defaults.json')]
    ];

    for (const [from, to] of copies) {
        fs.copyFileSync(from, to);
    }

    fs.writeFileSync(path.join(src, 'main.js'),
        "require('./serviceFactory').createService().start();\n");
    fs.writeFileSync(path.join(src, 'logger.js'),
        'module.exports = { createLogger: () => ({ info() {}, warn() {}, error() {} }) };\n');
    fs.writeFileSync(path.join(src, 'routes', 'healthRoutes.js'), `
        function registerHealthRoutes(router, config) {
            router.get(config.apiPrefix + '/health', () => ({
                status: 200, body: { status: 'ok' }
            }));
        }
        module.exports = { registerHealthRoutes };
    `);
    fs.writeFileSync(path.join(src, 'routes', 'machineRoutes.js'),
        'module.exports = { registerMachineRoutes() {} };\n');
    fs.writeFileSync(path.join(src, 'routes', 'reservationRoutes.js'),
        'module.exports = { registerReservationRoutes() {} };\n');
    fs.writeFileSync(path.join(src, 'routes', 'instanceRoutes.js'), `
        function registerInstanceRoutes(router, database, config) {
            router.post(config.apiPrefix + '/instances/register', (body) => {
                const now = new Date().toISOString();
                database.prepare(
                    'INSERT INTO bugworld_instances ' +
                    '(instance_id, instance_name, root_path, created_at, updated_at) ' +
                    'VALUES (?, ?, ?, ?, ?)'
                ).run(body.instance_id, body.instance_name, body.root_path, now, now);
                return { status: 201, body: { instance_id: body.instance_id } };
            });
        }
        module.exports = { registerInstanceRoutes };
    `);

    fs.writeFileSync(path.join(root, 'config', 'bughub.json'), JSON.stringify({
        schema_version: 1,
        machine_name: 'v22-test',
        database: { driver: 'node:sqlite' },
        control: { listen_host: '127.0.0.1', listen_port: 2026, api_prefix: '/bughub/v1' },
        port_doctrine: { pair_index: 2, seniority: 'pair-2', bugworld_year: 2026 }
    }, null, 2));

    const databasePath = path.join(root, 'db', 'bugbase.db');
    const setup = new DatabaseSync(databasePath);
    setup.exec(BASE_SCHEMA);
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

        const hierarchyResponse = await fetch('http://127.0.0.1:15026/bughub/v1/hierarchy');
        const hierarchyBody = await hierarchyResponse.json();
        assert.equal(hierarchyResponse.status, 200);
        assert.equal(hierarchyBody.bugworld_year, 2026);
        // Boot root is a .bughub-equivalent, not a .bughub folder:
        // hierarchy is honestly reported as undetermined.
        assert.equal(hierarchyBody.hierarchy.determined, false);
        assert.equal(hierarchyBody.canonical_root_services.length, 23);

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

/*
 * Hierarchy tests (Dbug, 2026-12-16): root .bughub most senior
 * dominant; else bugworld_project_0 / renamed top folder dominant;
 * subsidiaries defer directly to the dominant; dominant leases and releases.
 * All structures are throwaway /tmp directories; deferral uses an
 * injected in-process client, so no port is bound.
 */

function makePairFolder(parent, name) {
    const pairFolder = path.join(parent, name);
    fs.mkdirSync(path.join(pairFolder, '.bughub'), { recursive: true });
    fs.mkdirSync(path.join(pairFolder, 'dbug'), { recursive: true });
    return pairFolder;
}

function hierarchyOf(pairFolder, declared) {
    return determineHierarchy({
        bughubRoot: path.join(pairFolder, '.bughub'),
        declared
    });
}

test('hierarchy: root .bughub has priority over bugworld_project_0', () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-root-'));

    try {
        const rootPair = makePairFolder(root, 'install-root');
        const project0 = makePairFolder(rootPair, 'bugworld_project_0');
        const project1 = makePairFolder(project0, 'bugworld_project_1');

        const rootHierarchy = hierarchyOf(rootPair, { seniority: 'dominant' });
        assert.equal(rootHierarchy.is_dominant, true);
        assert.equal(rootHierarchy.depth, 0);
        assert.equal(rootHierarchy.mismatch, null);

        const project0Hierarchy = hierarchyOf(project0, { seniority: 'subsidiary' });
        assert.equal(project0Hierarchy.role, 'subsidiary');
        assert.equal(project0Hierarchy.depth, 1);
        assert.equal(project0Hierarchy.dominant_kind, 'root');
        assert.equal(project0Hierarchy.dominant_bughub_root,
            path.join(rootPair, '.bughub'));
        assert.equal(project0Hierarchy.parent_bughub_root,
            path.join(rootPair, '.bughub'));

        const project1Hierarchy = hierarchyOf(project1);
        assert.equal(project1Hierarchy.role, 'subsidiary');
        assert.equal(project1Hierarchy.depth, 2);
        assert.equal(project1Hierarchy.parent_bughub_root,
            path.join(project0, '.bughub'));
        assert.equal(project1Hierarchy.dominant_bughub_root,
            path.join(rootPair, '.bughub'));
        assert.deepEqual(project1Hierarchy.chain_bughub_roots, [
            path.join(rootPair, '.bughub'),
            path.join(project0, '.bughub'),
            path.join(project1, '.bughub')
        ]);
    } finally {
        fs.rmSync(root, { recursive: true, force: true });
    }
});

test('hierarchy: bugworld_project_0 top is dominant, project_1 subsidiary', () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-p0-'));

    try {
        const project0 = makePairFolder(root, 'bugworld_project_0');
        const project1 = makePairFolder(project0, 'bugworld_project_1');

        const top = hierarchyOf(project0, { seniority: 'dominant', pair_index: 1 });
        assert.equal(top.is_dominant, true);
        assert.equal(top.dominant_kind, 'bugworld_project_0_top');
        assert.equal(top.inferred_pair_index, 1);
        assert.equal(top.evidence.look_down_nested_bugworld_project_1, true);
        assert.equal(top.mismatch, null);

        const subsidiary = hierarchyOf(project1, { seniority: 'subsidiary', pair_index: 2 });
        assert.equal(subsidiary.role, 'subsidiary');
        assert.equal(subsidiary.depth, 1);
        assert.equal(subsidiary.inferred_pair_index, 2);
        assert.equal(subsidiary.parent_bughub_root, path.join(project0, '.bughub'));
        assert.equal(subsidiary.dominant_bughub_root, path.join(project0, '.bughub'));
        assert.equal(subsidiary.dominant_kind, 'bugworld_project_0_top');
        assert.equal(subsidiary.mismatch, null);
    } finally {
        fs.rmSync(root, { recursive: true, force: true });
    }
});

test('hierarchy: renamed top folder determined by looking up and down', () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-renamed-'));

    try {
        const location = path.join(root, 'chosen-location');
        fs.mkdirSync(location, { recursive: true });
        const renamedTop = makePairFolder(location, 'my-bugworld');
        const project1 = makePairFolder(renamedTop, 'bugworld_project_1');

        // Look up finds no root .bughub/parent; look down finds
        // flat bugworld_project_1, so the renamed folder is top.
        const top = hierarchyOf(renamedTop, { seniority: 'dominant', pair_index: 1 });
        assert.equal(top.is_dominant, true);
        assert.equal(top.dominant_kind, 'renamed_top_folder');
        assert.equal(top.inferred_pair_index, 1);
        assert.deepEqual(top.evidence.look_up_senior_ancestors, []);
        assert.equal(top.evidence.look_down_nested_bugworld_project_1, true);
        assert.equal(top.mismatch, null);

        const subsidiary = hierarchyOf(project1);
        assert.equal(subsidiary.role, 'subsidiary');
        assert.equal(subsidiary.dominant_kind, 'renamed_top_folder');
        assert.equal(subsidiary.dominant_bughub_root,
            path.join(renamedTop, '.bughub'));
    } finally {
        fs.rmSync(root, { recursive: true, force: true });
    }
});

test('hierarchy: flat bugworld_project_2 sibling defers directly to top', () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-flat-'));
    try {
        const project0 = makePairFolder(root, 'bugworld_project_0');
        makePairFolder(project0, 'bugworld_project_1');
        const project2 = makePairFolder(project0, 'bugworld_project_2');
        const hierarchy = determineHierarchy({
            bughubRoot: path.join(project2, '.bughub')
        });
        assert.equal(hierarchy.role, 'subsidiary');
        assert.equal(hierarchy.parent_pair_folder, project0);
        assert.equal(hierarchy.dominant_pair_folder, project0);
        assert.equal(hierarchy.depth, 1);
    } finally {
        fs.rmSync(root, { recursive: true, force: true });
    }
});

test('hierarchy: subsidiary defers lease and release to the dominant', async () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-defer-'));

    try {
        const project0 = makePairFolder(root, 'bugworld_project_0');
        const project1 = makePairFolder(project0, 'bugworld_project_1');

        const dominant = freshAllocator({
            pairIndex: 1,
            hierarchy: hierarchyOf(project0, { seniority: 'dominant' })
        });

        // In-process deferral transport: the dominant allocator is
        // the central hub. No HTTP, no bound ports.
        const dominantClient = {
            requestLease: payload => dominant.allocator.requestLease(
                payload.instance_id, payload.service_count, payload.contiguous,
                { pair_index: payload.pair_index, deferred_from: payload.deferred_from }),
            releaseLease: blockId => dominant.allocator.releaseLease(blockId),
            getLease: blockId => dominant.allocator.getLease(blockId),
            verifyLease: blockId => dominant.allocator.verifyLease(blockId)
        };

        const subsidiary = freshAllocator({
            pairIndex: 2,
            hierarchy: hierarchyOf(project1, { seniority: 'subsidiary' }),
            dominantClient
        });

        const lease = await subsidiary.allocator.requestLease(
            'instance-subsidiary-only', 9, false, { pair_index: 2 });
        assert.equal(lease.status, 201, JSON.stringify(lease.body));
        assert.equal(lease.body.deferred, true);
        assert.equal(lease.body.answered_by, 'dominant_bughub_orchestrator');
        assert.deepEqual(lease.body.cells.map(cell => cell.cell_start), [5190]);

        // The lease lives in the dominant's bugbase.db, recorded as
        // deferred from the subsidiary; the subsidiary wrote no
        // lease rows, only deferral/hierarchy audit rows.
        assert.equal(count(dominant.database,
            "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active' AND pair_index=2"), 9);
        const block = dominant.database.prepare(
            'SELECT * FROM port_allocation_blocks WHERE block_id = ?'
        ).get(lease.body.block_id);
        assert.equal(block.jurisdiction_authority, 'dominant_bughub_orchestrator');
        assert.equal(block.hierarchy_role, 'subsidiary');
        assert.equal(block.deferred_from_bughub_root, path.join(project1, '.bughub'));
        assert.equal(block.dominant_bughub_root, path.join(project0, '.bughub'));

        const registered = dominant.database.prepare(
            'SELECT hierarchy_role, dominant_bughub_root FROM bugworld_instances WHERE instance_id = ?'
        ).get('instance-subsidiary-only');
        assert.equal(registered.hierarchy_role, 'subsidiary');
        assert.equal(registered.dominant_bughub_root, path.join(project0, '.bughub'));

        assert.equal(count(subsidiary.database,
            'SELECT COUNT(*) AS count FROM port_allocations'), 0);
        assert.equal(count(subsidiary.database,
            "SELECT COUNT(*) AS count FROM lifecycle_events WHERE event_type='hierarchy_deferred_to_dominant'"), 1);
        assert.ok(count(subsidiary.database,
            'SELECT COUNT(*) AS count FROM orchestrator_hierarchy') >= 2);

        // Get and verify answer through the dominant too.
        const fetched = await subsidiary.allocator.getLease(lease.body.block_id);
        assert.equal(fetched.status, 200);
        assert.equal(fetched.body.deferred, true);
        const verified = await subsidiary.allocator.verifyLease(lease.body.block_id);
        assert.equal(verified.status, 200);
        assert.equal(verified.body.verification_state, 'verified');

        // The dominant releases.
        const released = await subsidiary.allocator.releaseLease(lease.body.block_id);
        assert.equal(released.status, 200);
        assert.equal(released.body.deferred, true);
        assert.equal(count(dominant.database,
            "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active'"), 0);
        const again = await subsidiary.allocator.releaseLease(lease.body.block_id);
        assert.equal(again.status, 409);
    } finally {
        fs.rmSync(root, { recursive: true, force: true });
    }
});

test('hierarchy: declared-vs-verified mismatch fails closed', async () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-mismatch-'));

    try {
        const project0 = makePairFolder(root, 'bugworld_project_0');
        const project1 = makePairFolder(project0, 'bugworld_project_1');

        // Claims dominant, but a senior Orchestrator exists above.
        const falseDominant = hierarchyOf(project1, { seniority: 'dominant' });
        assert.ok(falseDominant.mismatch);
        assert.ok(falseDominant.mismatch.reasons.includes(
            'declared_dominant_but_senior_orchestrator_exists_above'));

        const { database, allocator } = freshAllocator({
            pairIndex: 2,
            hierarchy: falseDominant,
            dominantClient: null
        });
        const refused = await allocator.requestLease(
            'instance-pair-2', 9, false, { pair_index: 2 });
        assert.equal(refused.status, 409);
        assert.equal(refused.body.error,
            'Declared seniority does not match verified hierarchy');
        assert.equal(count(database,
            'SELECT COUNT(*) AS count FROM port_allocations'), 0);
        assert.equal(count(database,
            "SELECT COUNT(*) AS count FROM lifecycle_events WHERE event_type='hierarchy_mismatch_detected'"), 1);

        // Claims subsidiary, but verified dominant (renamed top).
        const renamedTop = makePairFolder(root, 'renamed-top');
        makePairFolder(renamedTop, 'bugworld_project_1');
        const falseSubsidiary = hierarchyOf(renamedTop, { seniority: 'subsidiary' });
        assert.ok(falseSubsidiary.mismatch.reasons.includes(
            'declared_subsidiary_but_verified_dominant'));
    } finally {
        fs.rmSync(root, { recursive: true, force: true });
    }
});

test('hierarchy: subsidiary with unreachable dominant fails closed', async () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-down-'));

    try {
        const project0 = makePairFolder(root, 'bugworld_project_0');
        const project1 = makePairFolder(project0, 'bugworld_project_1');
        const subsidiaryHierarchy = hierarchyOf(project1, { seniority: 'subsidiary' });

        for (const dominantClient of [
            null,
            { requestLease: async () => { throw new Error('connect ECONNREFUSED'); } }
        ]) {
            const { database, allocator } = freshAllocator({
                pairIndex: 2,
                hierarchy: subsidiaryHierarchy,
                dominantClient
            });
            const refused = await allocator.requestLease(
                'instance-pair-2', 9, false, { pair_index: 2 });
            assert.equal(refused.status, 503);
            assert.match(refused.body.error, /will not lease locally/);
            assert.equal(count(database,
                'SELECT COUNT(*) AS count FROM port_allocations'), 0);
        }
    } finally {
        fs.rmSync(root, { recursive: true, force: true });
    }
});

test('Orchestrator ending follows Bugworld year; canonical services map', () => {
    assert.deepEqual(
        siblingPairTable(2026).map(pair => pair.orchestrator_port),
        [5026, 5126, 5226, 5326, 5426, 5526, 5626, 5726, 5826, 5926]);
    assert.deepEqual(
        siblingPairTable(2027).map(pair => pair.orchestrator_port),
        [5027, 5127, 5227, 5327, 5427, 5527, 5627, 5727, 5827, 5927]);
    assert.deepEqual(
        siblingPairTable(2028).map(pair => pair.orchestrator_port).slice(0, 2),
        [5028, 5128]);
    // UBI and cells do not move with the year.
    assert.equal(siblingPairPorts(2, 2027).unelevated_ubi_port, 5105);
    assert.deepEqual(cellsForPair(2, 2027).map(cell => cell.cell_start),
        [5190, 5180, 5170, 5160, 5150, 5140]);

    const rootServices = Object.fromEntries(
        canonicalRootServices(2026).map(service => [service.name, service.port]));
    assert.deepEqual(rootServices, {
        'emergency-reserve-2000': 2000,
        'tiangan-core': 2001,
        'agent-dashboard': 2002,
        'alias-monitor': 2003,
        uci: 2004,
        ubi: 2005,
        'script-writer': 2006,
        'peer-api': 2007,
        'bug-switch-control': 2008,
        'first-foundation': 2009,
        'emergency-reserve-2010': 2010,
        'theia-blueprint': 2011,
        'gaia-machine': 2012,
        'operations-report': 2013,
        'encoder-model': 2014,
        'secret-moon': 2015,
        'bbc-book-editor': 2016,
        'multiplayer-api': 2017,
        'bank-account-manager': 2018,
        'second-foundation': 2019,
        'emergency-reserve-2020': 2020,
        dsa1: 2021,
        'bughub-orchestrator': 2026
    });
    assert.equal(Object.fromEntries(
        canonicalRootServices(2027).map(s => [s.name, s.port]))['bughub-orchestrator'], 2027);

    // Scenario-two mirror: pair 2 block 5100-5140.
    const pair2Services = Object.fromEntries(
        canonicalServicesForPair(2, 2026).map(service => [service.name, service.port]));
    assert.equal(pair2Services['tiangan-core'], 5101);
    assert.equal(pair2Services.ubi, 5105);
    assert.equal(pair2Services['bank-account-manager'], 5118);
    assert.equal(pair2Services['bughub-orchestrator'], 5126);
    assert.equal(Object.fromEntries(
        canonicalServicesForPair(10, 2027).map(s => [s.name, s.port]))['bughub-orchestrator'], 5927);
});

test('config: hierarchy determined, declared seniority verified', () => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-config-'));
    const previousRoot = process.env.BUGHUB_ROOT;
    const previousPort = process.env.BUGHUB_LISTEN_PORT;

    function writeInstall(pairFolder, doctrine) {
        const bughubRoot = path.join(pairFolder, '.bughub');
        fs.mkdirSync(path.join(bughubRoot, 'config'), { recursive: true });
        fs.mkdirSync(path.join(bughubRoot, 'db'), { recursive: true });
        fs.writeFileSync(path.join(bughubRoot, 'db', 'bugbase.db'), '');
        fs.writeFileSync(path.join(bughubRoot, 'config', 'bughub.json'), JSON.stringify({
            machine_name: 'v22-config-test',
            database: { driver: 'node:sqlite' },
            control: { listen_host: '127.0.0.1', api_prefix: '/bughub/v1' },
            port_doctrine: doctrine
        }));
        return bughubRoot;
    }

    try {
        const renamedTop = makePairFolder(root, 'renamed-top');
        const project1 = makePairFolder(renamedTop, 'bugworld_project_1');
        const { resolveConfig } = require('./config.v2.2-draft');
        delete process.env.BUGHUB_LISTEN_PORT;

        process.env.BUGHUB_ROOT = writeInstall(renamedTop, {
            pair_index: 1, seniority: 'dominant', bugworld_year: 2026
        });
        const topConfig = resolveConfig();
        assert.equal(topConfig.hierarchy.dominant_kind, 'renamed_top_folder');
        assert.equal(topConfig.seniority, 'dominant');
        assert.equal(topConfig.hierarchy.mismatch, null);
        assert.equal(topConfig.listenPort, 5026);
        assert.equal(topConfig.dominantOrchestratorUrl, null);

        process.env.BUGHUB_ROOT = writeInstall(project1, {
            pair_index: 2,
            seniority: 'subsidiary',
            bugworld_year: 2027,
            hierarchy: { role: 'subsidiary', depth: 1 }
        });
        const subsidiaryConfig = resolveConfig();
        assert.equal(subsidiaryConfig.hierarchy.role, 'subsidiary');
        assert.equal(subsidiaryConfig.hierarchy.mismatch, null);
        assert.equal(subsidiaryConfig.listenPort, 5127);
        // Dominant is the renamed top (pair 1): 5027 in Bugworld 2027.
        assert.equal(subsidiaryConfig.dominantOrchestratorUrl, 'http://127.0.0.1:5027');

        process.env.BUGHUB_ROOT = writeInstall(project1, {
            pair_index: 2, seniority: 'dominant', bugworld_year: 2026
        });
        const mismatchConfig = resolveConfig();
        assert.equal(mismatchConfig.seniority, 'subsidiary');
        assert.equal(mismatchConfig.declaredSeniority, 'dominant');
        assert.ok(mismatchConfig.hierarchy.mismatch);
    } finally {
        if (previousRoot === undefined) {
            delete process.env.BUGHUB_ROOT;
        } else {
            process.env.BUGHUB_ROOT = previousRoot;
        }
        if (previousPort === undefined) {
            delete process.env.BUGHUB_LISTEN_PORT;
        } else {
            process.env.BUGHUB_LISTEN_PORT = previousPort;
        }
        fs.rmSync(root, { recursive: true, force: true });
    }
});

/* Redraft 2026-12-16: minimum two embedded instances + whole-machine
 * scan (root pair outranks; verified renamed outer by contents +
 * exactly bugworld_project_1 marker; bounded, exclusions). */
function scanFixturePair(folder) {
    fs.mkdirSync(path.join(folder, '.bughub', 'config'), { recursive: true });
    fs.mkdirSync(path.join(folder, '.bughub', 'db'), { recursive: true });
    fs.mkdirSync(path.join(folder, 'dbug', 'workspace'), { recursive: true });
    fs.writeFileSync(path.join(folder, '.bughub', 'config', 'bughub.json'), '{}');
    fs.writeFileSync(path.join(folder, '.bughub', 'db', 'bugbase.db'), '');
}

test('scenario two instance count is 2-10, single refused', () => {
    const { isValidScenarioTwoInstanceCount } = allocatorModule;
    assert.equal(isValidScenarioTwoInstanceCount(1), false);
    assert.equal(isValidScenarioTwoInstanceCount(2), true);
    assert.equal(isValidScenarioTwoInstanceCount(10), true);
    assert.equal(isValidScenarioTwoInstanceCount(11), false);
});

test('machine scan finds renamed outer by contents + bugworld_project_1 marker', () => {
    const machine = fs.mkdtempSync(path.join(os.tmpdir(), 'bw-scan-'));
    try {
        const outer = path.join(machine, 'home', 'someone', 'My Renamed Skin');
        scanFixturePair(outer);
        scanFixturePair(path.join(outer, 'bugworld_project_1'));
        // A same-named fake without contents must not verify.
        fs.mkdirSync(path.join(machine, 'bugworld_project_0', '.bughub'),
            { recursive: true });
        const scan = allocatorModule.scanMachineHierarchy({ roots: [machine] });
        assert.equal(scan.top_kind, 'scenario_two_outer');
        assert.equal(scan.top_path, outer);
        assert.equal(scan.stats.truncated, false);
    } finally {
        fs.rmSync(machine, { recursive: true, force: true });
    }
});

test('machine scan: root pair outranks scenario-two outer', () => {
    const machine = fs.mkdtempSync(path.join(os.tmpdir(), 'bw-scan-'));
    try {
        scanFixturePair(machine); // pair at scan root = root pair
        const outer = path.join(machine, 'home', 'renamed-outer');
        scanFixturePair(outer);
        scanFixturePair(path.join(outer, 'bugworld_project_1'));
        const scan = allocatorModule.scanMachineHierarchy({ roots: [machine] });
        assert.equal(scan.top_kind, 'root_pair');
        assert.equal(scan.top_path, machine);
        assert.ok(scan.candidates.some(
            c => c.kind === 'scenario_two_outer' && c.path === outer));
    } finally {
        fs.rmSync(machine, { recursive: true, force: true });
    }
});

test('machine scan: legacy single pair is not a scenario-two top; bounds truncate honestly', () => {
    const machine = fs.mkdtempSync(path.join(os.tmpdir(), 'bw-scan-'));
    try {
        const lone = path.join(machine, 'home', 'lone');
        scanFixturePair(lone); // no bugworld_project_1 marker
        const scan = allocatorModule.scanMachineHierarchy({ roots: [machine] });
        assert.equal(scan.top_kind, 'none');
        assert.ok(scan.candidates.some(
            c => c.kind === 'legacy_single_pair' && c.path === lone));
        const bounded = allocatorModule.scanMachineHierarchy(
            { roots: [machine], maxEntries: 1 });
        assert.equal(bounded.stats.truncated, true);
    } finally {
        fs.rmSync(machine, { recursive: true, force: true });
    }
});
