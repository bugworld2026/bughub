'use strict';

/*
 * Test harness for the v2.2 draft allocator — DRAFT, pre-foundation,
 * Bugworld 2026, not locked. Run:
 *   node run-portAllocator-v2.2-draft-harness.js
 *
 * Everything runs against a throwaway bugbase.db in /tmp. The
 * running services on 2026/5005 and the running bugbase.db are
 * never touched; pair 1's UBI port 5005 is only observed (it is
 * occupied by the running tenancy, so describePair shows the DBPA
 * bump to 15005 and records it in the throwaway database).
 * A test Orchestrator is booted on port 15026 and killed after.
 */

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawn } = require('node:child_process');
const { DatabaseSync } = require('node:sqlite');
const { createPortAllocator } = require('./portAllocator.v2.2-draft');

const logger = {
    info: (message, meta) => console.log(`[info] ${message}`, meta || ''),
    warn: (message, meta) => console.log(`[warn] ${message}`, meta || ''),
    error: (message, meta) => console.log(`[error] ${message}`, meta || '')
};

function showLease(label, result) {
    console.log(`\n${label}: HTTP ${result.status}`);

    if (result.body.cells) {
        console.log('  cells:', result.body.cells
            .map(cell => `${cell.cell_start}-${cell.cell_end}`).join(', '));
        console.log('  ports:', result.body.allocations.map(a => a.port).join(', '));
    } else {
        console.log(' ', JSON.stringify(result.body));
    }
}

async function main() {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-harness-'));
    const databasePath = path.join(root, 'bugbase.db');
    const database = new DatabaseSync(databasePath);

    database.exec(fs.readFileSync(
        '/home/hatch/.bughub/runtime/bugbase-schema.sql', 'utf8'));

    const now = new Date().toISOString();
    const insert = database.prepare(`
        INSERT INTO bugworld_instances
            (instance_id, instance_name, root_path, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?)
    `);
    insert.run('instance-pair-1', 'pair-one', path.join(root, 'pair-one'), now, now);
    insert.run('instance-pair-2', 'pair-two', path.join(root, 'pair-two'), now, now);

    const allocator = createPortAllocator(
        database, { pairIndex: 1, seniority: 'root' }, logger);

    console.log(`Throwaway bugbase.db: ${databasePath}`);

    console.log('\nPair 1 as observed today (5005 is held by the running tenancy):');
    const pair1 = await allocator.describePair(1, { instance_id: 'instance-pair-1' });
    console.log('  UBI:', JSON.stringify(pair1.unelevated_ubi));
    console.log('  Orchestrator:', JSON.stringify(pair1.orchestrator));

    console.log('\nPair 2 as observed today:');
    const pair2 = await allocator.describePair(2, { instance_id: 'instance-pair-2' });
    console.log('  UBI:', JSON.stringify(pair2.unelevated_ubi));
    console.log('  Orchestrator:', JSON.stringify(pair2.orchestrator));

    showLease('Pair 2 requests 9 services',
        await allocator.requestLease('instance-pair-2', 9, false, { pair_index: 2 }));
    showLease('Pair 2 requests 45 more (six cells total)',
        await allocator.requestLease('instance-pair-2', 45, false, { pair_index: 2 }));
    showLease('Pair 2 requests 1 more (must refuse)',
        await allocator.requestLease('instance-pair-2', 1, false, { pair_index: 2 }));
    showLease('Pair 1 requests 54 services',
        await allocator.requestLease('instance-pair-1', 54, false, { pair_index: 1 }));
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
    console.log('  lifecycle event types:',
        JSON.stringify(database.prepare(
            'SELECT event_type, COUNT(*) AS count FROM lifecycle_events GROUP BY event_type'
        ).all()));

    database.close();

    // Boot a test Orchestrator from the companion drafts on 15026.
    const here = __dirname;
    const runningSrc = '/home/hatch/.bughub/src';
    const bootRoot = fs.mkdtempSync(path.join(os.tmpdir(), 'bughub-v22-boot-'));
    const src = path.join(bootRoot, 'src');
    fs.mkdirSync(path.join(src, 'routes'), { recursive: true });
    fs.mkdirSync(path.join(src, 'config'), { recursive: true });
    fs.mkdirSync(path.join(bootRoot, 'config'), { recursive: true });
    fs.mkdirSync(path.join(bootRoot, 'db'), { recursive: true });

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
        copies.push([path.join(runningSrc, 'routes', `${route}.js`),
            path.join(src, 'routes', `${route}.js`)]);
    }

    for (const [from, to] of copies) {
        fs.copyFileSync(from, to);
    }

    fs.writeFileSync(path.join(bootRoot, 'config', 'bughub.json'), JSON.stringify({
        schema_version: 1,
        machine_name: 'v22-harness',
        database: { driver: 'node:sqlite' },
        control: { listen_host: '127.0.0.1', listen_port: 2026, api_prefix: '/bughub/v1' },
        port_doctrine: { pair_index: 2, seniority: 'pair-2' }
    }, null, 2));

    const bootDbPath = path.join(bootRoot, 'db', 'bugbase.db');
    const setup = new DatabaseSync(bootDbPath);
    setup.exec(fs.readFileSync('/home/hatch/.bughub/runtime/bugbase-schema.sql', 'utf8'));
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
    console.log('Throwaway databases removed.');
}

main().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
