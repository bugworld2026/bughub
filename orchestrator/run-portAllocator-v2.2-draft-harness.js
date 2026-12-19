'use strict';

/*
 * Test harness for the v2.2 draft allocator — DRAFT, pre-foundation,
 * Bugworld 2026, not locked. Run:
 *   node run-portAllocator-v2.2-draft-harness.js
 *
 * Everything runs against throwaway bugbase.db files and directory
 * structures in /tmp. The running services, the live install and
 * the live ports 5005/5026/5105/5126 are never bound or touched:
 * port occupation is simulated with an injected checker, and
 * hierarchy deferral uses an in-process dominant client. A test
 * Orchestrator is booted on throwaway port 15026 from stub
 * companions (not the running .bughub/src) and killed after.
 */

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawn } = require('node:child_process');
const { DatabaseSync } = require('node:sqlite');
const {
    createPortAllocator,
    determineHierarchy
} = require('./portAllocator.v2.2-draft');

const logger = {
    info: (message, meta) => console.log(`[info] ${message}`, meta || ''),
    warn: (message, meta) => console.log(`[warn] ${message}`, meta || ''),
    error: (message, meta) => console.log(`[error] ${message}`, meta || '')
};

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

function freshDatabase(databasePath) {
    const database = new DatabaseSync(databasePath);
    database.exec(BASE_SCHEMA);
    return database;
}

function registerInstance(database, instanceId, rootPath) {
    const now = new Date().toISOString();
    database.prepare(`
        INSERT INTO bugworld_instances
            (instance_id, instance_name, root_path, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?)
    `).run(instanceId, instanceId, rootPath, now, now);
}

function makePairFolder(parent, name) {
    const pairFolder = path.join(parent, name);
    fs.mkdirSync(path.join(pairFolder, '.bughub'), { recursive: true });
    fs.mkdirSync(path.join(pairFolder, 'dbug'), { recursive: true });
    return pairFolder;
}

function showLease(label, result) {
    console.log(`\n${label}: HTTP ${result.status}`);

    if (result.body.cells) {
        console.log('  cells:', result.body.cells
            .map(cell => `${cell.cell_start}-${cell.cell_end}`).join(', '));
        console.log('  ports:', result.body.allocations.map(a => a.port).join(', '));
        if (result.body.deferred) {
            console.log('  deferred to dominant:', result.body.answered_by);
        }
    } else {
        console.log(' ', JSON.stringify(result.body));
    }
}

async function main() {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-harness-'));
    const databasePath = path.join(root, 'bugbase.db');
    const database = freshDatabase(databasePath);

    registerInstance(database, 'instance-pair-1', path.join(root, 'pair-one'));
    registerInstance(database, 'instance-pair-2', path.join(root, 'pair-two'));

    // Simulated occupation: pair 1 UBI 5005 held, as on a machine
    // where the tenancy is running. Nothing real is bound.
    const allocator = createPortAllocator(database, {
        pairIndex: 1,
        seniority: 'dominant',
        bugworldYear: 2026,
        isPortAvailable: async port => port !== 5005
    }, logger);

    console.log(`Throwaway bugbase.db: ${databasePath}`);

    console.log('\nPair 1 with 5005 simulated occupied (DBPA bump expected):');
    const pair1 = await allocator.describePair(1, { instance_id: 'instance-pair-1' });
    console.log('  UBI:', JSON.stringify(pair1.unelevated_ubi));
    console.log('  Orchestrator:', JSON.stringify(pair1.orchestrator));

    console.log('\nPair 2 as observed (all simulated free):');
    const pair2 = await allocator.describePair(2, { instance_id: 'instance-pair-2' });
    console.log('  UBI:', JSON.stringify(pair2.unelevated_ubi));
    console.log('  Orchestrator:', JSON.stringify(pair2.orchestrator));

    showLease('Pair 2 requests 9 services',
        await allocator.requestLease('instance-pair-2', 9, false, { pair_index: 2 }));
    showLease('Pair 2 requests 36 more (five cells total)',
        await allocator.requestLease('instance-pair-2', 45, false, { pair_index: 2 }));
    showLease('Pair 2 requests 1 more (must refuse)',
        await allocator.requestLease('instance-pair-2', 1, false, { pair_index: 2 }));
    showLease('Pair 1 requests 45 services',
        await allocator.requestLease('instance-pair-1', 45, false, { pair_index: 1 }));
    showLease('Pair 1 requests 55 at once on a fresh count (must refuse)',
        await allocator.requestLease('instance-pair-1', 55, false, { pair_index: 1 }));

    console.log('\nRows written to the throwaway bugbase.db:');
    const counts = [
        ['sibling_pairs', 'SELECT COUNT(*) AS count FROM sibling_pairs'],
        ['port_reservations sibling_pair_reserved',
            "SELECT COUNT(*) AS count FROM port_reservations WHERE scope='sibling_pair_reserved'"],
        ['port_reservations emergency_zero_reserve',
            "SELECT COUNT(*) AS count FROM port_reservations WHERE scope='emergency_zero_reserve'"],
        ['old secondary pool marked released',
            "SELECT COUNT(*) AS count FROM port_reservations WHERE reservation_id='bughub-secondary-lease-pool' AND released_at IS NOT NULL"],
        ['port_allocation_blocks active',
            "SELECT COUNT(*) AS count FROM port_allocation_blocks WHERE lease_state='active'"],
        ['port_allocations active pair 1',
            "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active' AND pair_index=1"],
        ['port_allocations active pair 2',
            "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active' AND pair_index=2"],
        ['port_allocations on zero ports (must be 0)',
            'SELECT COUNT(*) AS count FROM port_allocations WHERE port % 10 = 0'],
        ['port_bumps', 'SELECT COUNT(*) AS count FROM port_bumps'],
        ['lifecycle_events', 'SELECT COUNT(*) AS count FROM lifecycle_events']
    ];

    for (const [label, sql] of counts) {
        console.log(`  ${label}: ${database.prepare(sql).get().count}`);
    }

    console.log('  port_bumps rows:',
        JSON.stringify(database.prepare(
            'SELECT pair_index, service_name, requested_port, bound_port, bumps FROM port_bumps'
        ).all()));

    database.close();

    /*
     * Hierarchy demo: renamed top folder (dominant) with flat
     * bugworld_project_1 inside it (subsidiary). The subsidiary defers lease
     * and release to the dominant; rows land in the dominant's
     * throwaway bugbase.db only.
     */
    console.log('\nHierarchy demo (renamed top + flat bugworld_project_1):');
    const renamedTop = makePairFolder(root, 'renamed-top');
    const project1 = makePairFolder(renamedTop, 'bugworld_project_1');

    const topHierarchy = determineHierarchy({
        bughubRoot: path.join(renamedTop, '.bughub'),
        declared: { seniority: 'dominant', pair_index: 1 }
    });
    const subsidiaryHierarchy = determineHierarchy({
        bughubRoot: path.join(project1, '.bughub'),
        declared: { seniority: 'subsidiary', pair_index: 2 }
    });
    console.log('  top:', topHierarchy.role, topHierarchy.dominant_kind,
        'depth', topHierarchy.depth, 'mismatch', topHierarchy.mismatch);
    console.log('  subsidiary:', subsidiaryHierarchy.role,
        'depth', subsidiaryHierarchy.depth,
        'dominant', subsidiaryHierarchy.dominant_bughub_root);

    const dominantDb = freshDatabase(path.join(root, 'dominant-bugbase.db'));
    const subsidiaryDb = freshDatabase(path.join(root, 'subsidiary-bugbase.db'));
    const dominant = createPortAllocator(dominantDb, {
        pairIndex: 1,
        hierarchy: topHierarchy,
        isPortAvailable: async () => true
    }, logger);
    const subsidiary = createPortAllocator(subsidiaryDb, {
        pairIndex: 2,
        hierarchy: subsidiaryHierarchy,
        isPortAvailable: async () => true,
        dominantClient: {
            requestLease: payload => dominant.requestLease(
                payload.instance_id, payload.service_count, payload.contiguous,
                { pair_index: payload.pair_index, deferred_from: payload.deferred_from }),
            releaseLease: blockId => dominant.releaseLease(blockId),
            getLease: blockId => dominant.getLease(blockId),
            verifyLease: blockId => dominant.verifyLease(blockId)
        }
    }, logger);

    const deferredLease = await subsidiary.requestLease(
        'instance-project-1', 9, false, { pair_index: 2 });
    showLease('Subsidiary requests 9 services (deferred to dominant)', deferredLease);
    console.log('  dominant active allocations:',
        dominantDb.prepare(
            "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active'"
        ).get().count);
    console.log('  subsidiary local allocations:',
        subsidiaryDb.prepare(
            'SELECT COUNT(*) AS count FROM port_allocations').get().count);

    const deferredRelease = await subsidiary.releaseLease(deferredLease.body.block_id);
    console.log('Subsidiary release via dominant: HTTP', deferredRelease.status,
        'deferred:', deferredRelease.body.deferred === true);
    console.log('  dominant active allocations after release:',
        dominantDb.prepare(
            "SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active'"
        ).get().count);
    dominantDb.close();
    subsidiaryDb.close();

    // Boot a test Orchestrator from the companion drafts on 15026.
    const here = __dirname;
    const bootRoot = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-boot-'));
    const src = path.join(bootRoot, 'src');
    fs.mkdirSync(path.join(src, 'routes'), { recursive: true });
    fs.mkdirSync(path.join(src, 'config'), { recursive: true });
    fs.mkdirSync(path.join(bootRoot, 'config'), { recursive: true });
    fs.mkdirSync(path.join(bootRoot, 'db'), { recursive: true });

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
        'module.exports = { createLogger: () => ({' +
        ' info: (m, meta) => console.log("[info]", m, meta || ""),' +
        ' warn: (m, meta) => console.log("[warn]", m, meta || ""),' +
        ' error: (m, meta) => console.log("[error]", m, meta || "") }) };\n');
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

    fs.writeFileSync(path.join(bootRoot, 'config', 'bughub.json'), JSON.stringify({
        schema_version: 1,
        machine_name: 'v22-harness',
        database: { driver: 'node:sqlite' },
        control: { listen_host: '127.0.0.1', listen_port: 2026, api_prefix: '/bughub/v1' },
        port_doctrine: { pair_index: 2, seniority: 'pair-2', bugworld_year: 2026 }
    }, null, 2));

    const bootDbPath = path.join(bootRoot, 'db', 'bugbase.db');
    const setup = freshDatabase(bootDbPath);
    setup.close();

    const child = spawn(process.execPath, [path.join(src, 'main.js')], {
        env: { ...process.env, BUGHUB_ROOT: bootRoot, BUGHUB_LISTEN_PORT: '15026' },
        stdio: ['ignore', 'pipe', 'pipe']
    });
    child.stdout.on('data', chunk => process.stdout.write(`[orchestrator] ${chunk}`));
    child.stderr.on('data', chunk => process.stderr.write(`[orchestrator] ${chunk}`));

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

        console.log('\nTest Orchestrator health on 15026:', JSON.stringify(health));

        const hierarchyResponse = await fetch('http://127.0.0.1:15026/bughub/v1/hierarchy');
        const hierarchyBody = await hierarchyResponse.json();
        console.log('Hierarchy endpoint: HTTP', hierarchyResponse.status,
            'determined:', hierarchyBody.hierarchy.determined,
            'bugworld_year:', hierarchyBody.bugworld_year);

        const register = await fetch('http://127.0.0.1:15026/bughub/v1/instances/register', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                instance_id: 'instance-pair-2',
                instance_name: 'pair-two',
                root_path: bootRoot
            })
        });
        console.log('Register instance-pair-2: HTTP', register.status);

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
        console.log('Lease 18 services for pair 2: HTTP', leaseResponse.status);
        console.log('  cells:', lease.cells.map(cell => `${cell.cell_start}-${cell.cell_end}`).join(', '));
        console.log('  ports:', lease.allocations.map(a => a.port).join(', '));
    } finally {
        child.kill('SIGTERM');
        await new Promise(resolve => child.once('exit', resolve));
        console.log('Test Orchestrator stopped.');
    }

    const check = new DatabaseSync(bootDbPath, { readOnly: true });
    console.log('Boot bugbase.db active allocations pair 2:',
        check.prepare("SELECT COUNT(*) AS count FROM port_allocations WHERE lease_state='active' AND pair_index=2").get().count);
    check.close();

    fs.rmSync(root, { recursive: true, force: true });
    fs.rmSync(bootRoot, { recursive: true, force: true });
    console.log('Throwaway databases and directories removed.');
}

main().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
