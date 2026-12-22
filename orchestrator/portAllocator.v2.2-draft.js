'use strict';

/*
 * DRAFT v2.2 -- pre-foundation -- Bugworld 2026 -- NOT LOCKED.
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
 *   with tens digit 5-9 may be leased (endings 50-99): five cells (Douglas ruling 2026-12-18; ending 49 reserved for Orchestrator year-port to 5049 in 2049)
 *   maximum, because the years 2026-2031 are reserved (the Bugworld
 *   2026...2031 organisations exist; in Bugworld 2027 the ending
 *   becomes 27, not 26 -- hence working down, away from the years).
 *   Worked example, pair 2 (5105/5126): cells 5190-5199, 5180-5189,
 *   5170-5179, 5160-5169, 5150-5159, 5140-5149, in that order.
 *   That's it; don't give any more.
 * - Five cells = 50 ports, 45 usable once the five reserved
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
 *
 * Hierarchy (Dbug, 2026-12-16): one central hub manages bindings.
 * A .bughub at the root has priority -- top, most senior dominant,
 * "number one boss". Otherwise the bugworld_project_0 (or
 * user-renamed top folder) Orchestrator is most senior dominant.
 * Subsidiary, less-dominant Orchestrators defer directly to the dominant: they
 * answer their own allocations but check up the line, and the
 * dominant leases ports and releases them to avoid collision. A
 * renamed top folder is determined by looking UP (is there a root
 * .bughub / parent pair above?) and INSIDE (are flat
 * bugworld_project_1..9 siblings inside?).
 *
 * Redraft (Dbug, 2026-12-16): scenario two forces a minimum of TWO
 * embedded instances (2-10) -- outer folder renameable, inner exactly
 * bugworld_project_1, the findable marker. Before install and
 * before delete the scripts scan the whole machine (bounded;
 * system dirs excluded; permission errors tolerated; contents
 * verified, never outer name) for the top / port-leasing authority:
 * verified root pair outranks, else the verified scenario-two
 * outer. scanMachineHierarchy below is the same scan for the
 * Orchestrator; it is NOT run on every startup (install/delete run
 * it), so a running Orchestrator never rescans the machine.
 *
 * DESIGN DECISION, FLAGGED, NOT CONFIRMED BY DBUG: seniority
 * declared at install (config/bughub.json port_doctrine, mirrored
 * in bugbase.db) was Muse's proposal. This draft implements it as
 * a declaration that is VERIFIED by the look-up/down filesystem
 * check; the filesystem wins. On a declared-vs-verified mismatch
 * the allocator fails closed (409, no lease) and records the
 * mismatch in bugbase.db, rather than self-promoting to dominant
 * or leasing under a stale declaration. A subsidiary whose
 * dominant is unreachable also fails closed (503, no local lease).
 * Both behaviours need Dbug's ruling before lock.
 */

const crypto = require('node:crypto');
const fs = require('node:fs');
const http = require('node:http');
const https = require('node:https');
const path = require('node:path');

const CELL_SIZE = 10;
const USABLE_PORTS_PER_CELL = 9; // the 0-ending port is emergency reserve
const MAX_PAIRS = 10;
const SCENARIO_TWO_MIN_INSTANCES = 2; // outer + bugworld_project_1 marker
const SCENARIO_TWO_MAX_INSTANCES = 10;
const SERIES_START = 5000;
const SERIES_END = 5999;
const UBI_BASE_PORT = 5005;
const ORCHESTRATOR_BASE_PORT = 5026;
const PAIR_STEP = 100;
const CELL_TENS_DIGITS_DOWNWARD = [9, 8, 7, 6, 5]; // five cells, endings 90-99 down to 50-59
const MAX_CELLS_PER_INSTANCE = CELL_TENS_DIGITS_DOWNWARD.length; // five
const MAX_SERVICES_PER_INSTANCE = MAX_CELLS_PER_INSTANCE * USABLE_PORTS_PER_CELL; // 45
const DBPA_BUMP = 10000;
const MAX_TCP_PORT = 65535;
const ALLOCATION_STRATEGY = 'sibling_pair_cellular_downward_v2_2';
const ALLOCATION_MODE = '5x9';
// Bugworld year drives the Orchestrator port ending (5026 in 2026,
// 5027 in 2027, ...). It is NOT derived from the calendar date:
// Bugworld years turn at the Chinese New Year new moon, so the
// year is declared in config (port_doctrine.bugworld_year).
const DEFAULT_BUGWORLD_YEAR = 2026;

/*
 * Canonical root services (Dbug, 2026-12-16). 2000/2010/2020 are
 * emergency-reserved. The Orchestrator port follows the Bugworld
 * year (2026, then 2027, ...); every other allocation is fixed.
 * Scenario-two instances mirror the same offsets in their pair
 * hundred-block (5000-5040, 5100-5140, ... 5900-5940), so e.g.
 * tiangan-core is 5001 in pair 1 and 5101 in pair 2, UBI is
 * 5005/5105, and the Orchestrator is 5026/5126 in Bugworld 2026.
 */
const CANONICAL_SERVICES = [
    { name: 'emergency-reserve-2000', root_port: 2000, emergency_reserve: true },
    { name: 'tiangan-core', root_port: 2001 },
    { name: 'agent-dashboard', root_port: 2002 },
    { name: 'alias-monitor', root_port: 2003 },
    { name: 'uci', root_port: 2004 },
    { name: 'ubi', root_port: 2005 },
    { name: 'script-writer', root_port: 2006 },
    { name: 'peer-api', root_port: 2007 },
    { name: 'bug-switch-control', root_port: 2008 },
    { name: 'first-foundation', root_port: 2009 },
    { name: 'emergency-reserve-2010', root_port: 2010, emergency_reserve: true },
    { name: 'theia-blueprint', root_port: 2011 },
    { name: 'gaia-machine', root_port: 2012 },
    { name: 'operations-report', root_port: 2013 },
    { name: 'encoder-model', root_port: 2014 },
    { name: 'secret-moon', root_port: 2015 },
    { name: 'bbc-book-editor', root_port: 2016 },
    { name: 'multiplayer-api', root_port: 2017 },
    { name: 'bank-account-manager', root_port: 2018 },
    { name: 'second-foundation', root_port: 2019 },
    { name: 'emergency-reserve-2020', root_port: 2020, emergency_reserve: true },
    { name: 'dsa1', root_port: 2021 },
    { name: 'bughub-orchestrator', root_port: 2026, follows_bugworld_year: true }
];

function orchestratorEndingForYear(bugworldYear) {
    const year = bugworldYear === undefined || bugworldYear === null
        ? DEFAULT_BUGWORLD_YEAR
        : bugworldYear;

    if (!Number.isInteger(year) || year < 2026 || year > 2031) {
        throw new RangeError(
            `bugworld_year must be an integer between 2026 and 2031: ${year}`
        );
    }

    return year % 100;
}

function canonicalRootServices(bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const ending = orchestratorEndingForYear(bugworldYear);

    return CANONICAL_SERVICES.map(service => ({
        name: service.name,
        port: service.follows_bugworld_year ? 2000 + ending : service.root_port,
        emergency_reserve: service.emergency_reserve === true,
        follows_bugworld_year: service.follows_bugworld_year === true
    }));
}

function canonicalServicesForPair(pairIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const pair = siblingPairPorts(pairIndex, bugworldYear);

    return canonicalRootServices(bugworldYear).map(service => ({
        name: service.name,
        // Mirror the root offset (2001 -> +1) into the pair block
        // (5001, 5101, ...). The Orchestrator offset is the year
        // ending, which siblingPairPorts already applied.
        port: pair.block_start + (service.port - 2000),
        emergency_reserve: service.emergency_reserve,
        follows_bugworld_year: service.follows_bugworld_year
    }));
}

function isValidPairIndex(pairIndex) {
    return Number.isInteger(pairIndex) && pairIndex >= 1 && pairIndex <= MAX_PAIRS;
}

function siblingPairPorts(pairIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    if (!isValidPairIndex(pairIndex)) {
        throw new RangeError(`pair_index must be an integer between 1 and ${MAX_PAIRS}`);
    }

    const offset = (pairIndex - 1) * PAIR_STEP;
    const blockStart = SERIES_START + offset;

    return {
        pair_index: pairIndex,
        bugworld_year: bugworldYear,
        block_start: blockStart,
        block_end: blockStart + 99,
        unelevated_ubi_port: UBI_BASE_PORT + offset,
        // Orchestrator ending follows the Bugworld year:
        // 5026/5126/.../5926 in 2026, 5027/5127/... in 2027.
        orchestrator_port: blockStart + orchestratorEndingForYear(bugworldYear)
    };
}

function siblingPairTable(bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const table = [];

    for (let pairIndex = 1; pairIndex <= MAX_PAIRS; pairIndex++) {
        table.push(siblingPairPorts(pairIndex, bugworldYear));
    }

    return table;
}

function reservedSiblingPorts(bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const ports = [];

    for (const pair of siblingPairTable(bugworldYear)) {
        ports.push(pair.unelevated_ubi_port, pair.orchestrator_port);
    }

    return ports.sort((a, b) => a - b);
}

function isReservedSiblingPort(port, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    return reservedSiblingPorts(bugworldYear).includes(port);
}

function isEmergencyReservePort(port) {
    return Number.isInteger(port) && port % CELL_SIZE === 0;
}

/*
 * The six leasable cells of a pair's hundred-block, in lease order:
 * working down from the top, tens digit 9 first, 4 last. Cells with
 * tens digit 0-3 are never leased; the year endings 26-31 live there.
 */
function cellsForPair(pairIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    const pair = siblingPairPorts(pairIndex, bugworldYear);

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

function isLeasableCellPort(pairIndex, port, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    if (!isValidPairIndex(pairIndex) || !Number.isInteger(port)) {
        return false;
    }

    if (isEmergencyReservePort(port) || isReservedSiblingPort(port, bugworldYear)) {
        return false;
    }

    return cellsForPair(pairIndex, bugworldYear).some(cell =>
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


/*
 * ------------------------------------------------------------------
 * Port-allocation hierarchy determination (Dbug, 2026-12-16).
 *
 * One central hub manages bindings. Dominance, most senior first:
 *   1. a .bughub at the root ("number one boss");
 *   2. otherwise the bugworld_project_0 Orchestrator, or the
 *      user-renamed top folder's Orchestrator;
 *   3. subsidiary Orchestrators flat inside the top folder
 *      (bugworld_project_1 .. bugworld_project_9 side by side, NOT
 *      nested inside each other), each deferring directly to the
 *      dominant.
 *
 * Determination is by looking UP and DOWN the filesystem from this
 * pair's .bughub directory. Only directory existence is checked;
 * no ancestor config, database or vault contents are read.
 *   - Look up: every ancestor folder that itself contains a
 *     .bughub is a senior pair folder. The nearest is the parent,
 *     the topmost is the dominant. This finds a root .bughub above
 *     a bugworld_project_0, and the top folder above a subsidiary.
 *   - Look inside: a bugworld_project_1/.bughub inside this
 *     pair folder confirms this folder is the top of a scenario-two
 *     flat layout -- which is how a renamed top folder (not literally
 *     called bugworld_project_0) is recognised as top.
 *
 * DESIGN DECISION, FLAGGED, NOT CONFIRMED BY DBUG: seniority
 * declared at install in config/bughub.json port_doctrine (and
 * mirrored in bugbase.db) was Muse's proposal. Here the
 * declaration is treated as a claim to be verified by look-up/down;
 * the filesystem wins, and a mismatch is reported (and, in the
 * allocator, fails closed) instead of being silently obeyed.
 * ------------------------------------------------------------------
 */

const PROJECT_FOLDER_PATTERN = /^bugworld_project_([0-9])$/;

function projectIndexForFolderName(folderName) {
    const match = PROJECT_FOLDER_PATTERN.exec(folderName || '');

    return match ? Number(match[1]) : null;
}

function normalizeDeclaredHierarchy(declared) {
    if (!declared) {
        return null;
    }

    if (typeof declared === 'string') {
        return { seniority: declared };
    }

    return {
        role: declared.role || null,
        seniority: declared.seniority === undefined ? null : declared.seniority,
        depth: declared.depth === undefined ? null : declared.depth,
        pair_index: declared.pair_index === undefined ? null : declared.pair_index,
        parent_bughub_root: declared.parent_bughub_root || null,
        dominant_bughub_root: declared.dominant_bughub_root || null
    };
}

function declaredDominanceClaim(declared) {
    if (!declared) {
        return null;
    }

    const words = [declared.role, declared.seniority]
        .filter(value => typeof value === 'string')
        .map(value => value.toLowerCase());

    if (words.some(word =>
        ['dominant', 'root', 'top', 'most_senior', 'number_one_boss'].includes(word))) {
        return 'dominant';
    }

    if (words.some(word =>
        ['subsidiary', 'junior', 'less_dominant', 'deferring'].includes(word))) {
        return 'subsidiary';
    }

    // Legacy labels such as 'pair-2' name a pair, not a dominance
    // claim, so they neither confirm nor contradict verification.
    return null;
}


/*
 * Whole-machine scan (Dbug, 2026-12-16), mirroring machine_scan in
 * the install/delete shell drafts exactly in semantics:
 *   1. verified root pair at a scan root outranks everything;
 *   2. else verified scenario-two outer (any name; contents prove
 *      it: .bughub + dbug markers AND child exactly
 *      bugworld_project_1 holding its own verified pair);
 *   3. a pair without the bugworld_project_1 marker is a legacy
 *      single pair (pre-minimum-two), never a scenario-two top.
 * Bounded: roots (default ['/']; BUGWORLD_SCAN_ROOTS colon-list or
 * options.roots for tests), maxSeconds 30, maxEntries 200000,
 * maxDepth 12. Excluded: /proc /sys /dev /run /usr /bin /sbin /lib
 * /lib64 /etc /snap /boot, any node_modules/.git/target/.cache/
 * __pycache__/.secrets (secret vault never read or descended into),
 * symlinks not followed, verified pair interiors not descended
 * into. Permission errors counted and tolerated. Truncation is
 * reported, never silently treated as absence.
 */
const SCAN_EXCLUDED_ABS = new Set(['/proc', '/sys', '/dev', '/run',
    '/usr', '/bin', '/sbin', '/lib', '/lib64', '/etc', '/snap', '/boot']);
const SCAN_EXCLUDED_NAMES = new Set(['node_modules', '.git', 'target',
    '.cache', '__pycache__', '.secrets', '.bughub', 'dbug']);
const SCAN_NODE_TYPES = ['agent', 'alias', 'id', 'openid', 'superid'];

function scanIsDir(candidate) {
    try {
        return fs.lstatSync(candidate).isDirectory();
    } catch {
        return false;
    }
}

function verifiedPair(folder) {
    const hub = path.join(folder, '.bughub');
    const tenancy = path.join(folder, 'dbug');
    if (!scanIsDir(hub) || !scanIsDir(tenancy)) return false;
    const hubOk = ['config/bughub.json', 'config.json',
        'db/bugbase.db', 'src/main.js']
        .some(marker => fs.existsSync(path.join(hub, marker)));
    const tenancyOk = scanIsDir(path.join(tenancy, 'workspace'))
        || SCAN_NODE_TYPES.some(t => scanIsDir(path.join(tenancy, t)));
    return hubOk && tenancyOk;
}

function scanMachineHierarchy(options = {}) {
    const roots = (options.roots
        || (process.env.BUGWORLD_SCAN_ROOTS
            ? process.env.BUGWORLD_SCAN_ROOTS.split(':').filter(Boolean)
            : ['/'])).map(r => path.resolve(r));
    const maxSeconds = options.maxSeconds ?? 30;
    const maxEntries = options.maxEntries ?? 200000;
    const maxDepth = options.maxDepth ?? 12;
    const started = Date.now();
    let visited = 0;
    let permissionErrors = 0;
    let excluded = 0;
    let truncated = false;
    const candidates = [];

    for (const root of roots) {
        const stack = [[root, 0, false]];
        while (stack.length > 0) {
            if (visited >= maxEntries
                || (Date.now() - started) / 1000 > maxSeconds) {
                truncated = true;
                break;
            }
            let [folder, depth, suppressed] = stack.pop();
            visited += 1;
            if (verifiedPair(folder)) {
                const inner = path.join(folder, 'bugworld_project_1');
                const hasMarker = scanIsDir(inner) && verifiedPair(inner);
                const kind = folder === root
                    ? 'root_pair'
                    : hasMarker ? 'scenario_two_outer' : 'legacy_single_pair';
                if (!suppressed) candidates.push({ kind, path: folder });
                // Pair interiors never scanned (.bughub/dbug
                // excluded below); outer descendants are the
                // subsidiary chain, root descendants still count.
                if (kind !== 'root_pair') suppressed = true;
            }
            if (depth >= maxDepth) continue;
            let entries;
            try {
                entries = fs.readdirSync(folder, { withFileTypes: true });
            } catch {
                permissionErrors += 1;
                continue;
            }
            for (const entry of entries) {
                if (entry.isSymbolicLink() || !entry.isDirectory()) continue;
                const child = path.join(folder, entry.name);
                if (SCAN_EXCLUDED_ABS.has(child)
                    || SCAN_EXCLUDED_NAMES.has(entry.name)) {
                    excluded += 1;
                    continue;
                }
                stack.push([child, depth + 1, suppressed]);
            }
        }
    }

    const unique = [...new Map(candidates.map(c => [c.path, c])).values()];
    const rootPairs = unique.filter(c => c.kind === 'root_pair');
    const outers = unique.filter(c => c.kind === 'scenario_two_outer');
    let topKind = 'none';
    let topPath = null;
    if (rootPairs.length > 0) {
        topKind = 'root_pair'; topPath = rootPairs[0].path;
    } else if (outers.length === 1) {
        topKind = 'scenario_two_outer'; topPath = outers[0].path;
    } else if (outers.length > 1) {
        topKind = 'ambiguous_multiple';
    }
    return {
        top_kind: topKind,
        top_path: topPath,
        candidates: unique,
        stats: {
            visited,
            permission_errors: permissionErrors,
            excluded,
            truncated,
            elapsed_seconds: (Date.now() - started) / 1000,
            roots,
            bounds: { max_seconds: maxSeconds, max_entries: maxEntries,
                max_depth: maxDepth }
        },
        scenario_two_min_instances: SCENARIO_TWO_MIN_INSTANCES,
        scenario_two_max_instances: SCENARIO_TWO_MAX_INSTANCES
    };
}

function isValidScenarioTwoInstanceCount(count) {
    return Number.isInteger(count)
        && count >= SCENARIO_TWO_MIN_INSTANCES
        && count <= SCENARIO_TWO_MAX_INSTANCES;
}

function determineHierarchy(options = {}) {
    const exists = options.existsSync || fs.existsSync;
    const declared = normalizeDeclaredHierarchy(options.declared);

    if (!options.bughubRoot) {
        return {
            determined: false,
            verification: 'unverified_no_bughub_root',
            role: null,
            is_dominant: null,
            depth: null,
            declared,
            mismatch: null,
            evidence: {}
        };
    }

    const bughubRoot = path.resolve(options.bughubRoot);

    if (path.basename(bughubRoot) !== '.bughub') {
        // BUGHUB_ROOT is expected to be the .bughub directory
        // itself. Anything else (e.g. a test boot root mimicking
        // .bughub contents) cannot be placed in the hierarchy by
        // look-up/down, so say so rather than guessing dominance.
        return {
            determined: false,
            verification: 'unverified_bughub_root_not_dot_bughub',
            bughub_root: bughubRoot,
            role: null,
            is_dominant: null,
            depth: null,
            declared,
            mismatch: null,
            evidence: { bughub_root_basename: path.basename(bughubRoot) }
        };
    }

    const pairFolder = path.dirname(bughubRoot);
    const pairFolderName = path.basename(pairFolder);
    const projectIndex = projectIndexForFolderName(pairFolderName);

    // Flat layout (corrected 2026-12-17): bugworld_project_1..9 are
    // siblings inside the top folder, NOT nested inside each other.
    // Look inside: a top folder holds bugworld_project_1; a subsidiary
    // bugworld_project_N looks sideways for bugworld_project_{N+1}
    // beside it in the same top folder.
    const nestedProject1 = exists(path.join(pairFolder, 'bugworld_project_1', '.bughub'));
    const nestedNextProject = projectIndex === null || projectIndex === 0
        ? nestedProject1
        : exists(path.join(
            path.dirname(pairFolder),
            `bugworld_project_${projectIndex + 1}`, '.bughub'));
    const siblingDbug = exists(path.join(pairFolder, 'dbug'));

    // Look up: senior pair folders above us, nearest first. An
    // ancestor containing a .bughub is a senior pair; the topmost
    // such ancestor is the dominant (root .bughub if there is one,
    // otherwise the top project folder).
    const seniorAncestors = [];
    let ancestor = path.dirname(pairFolder);

    while (true) {
        if (exists(path.join(ancestor, '.bughub'))) {
            seniorAncestors.push({
                pair_folder: ancestor,
                bughub_root: path.join(ancestor, '.bughub'),
                folder_name: path.basename(ancestor),
                project_index: projectIndexForFolderName(path.basename(ancestor))
            });
        }

        const parent = path.dirname(ancestor);

        if (parent === ancestor) {
            break;
        }

        ancestor = parent;
    }

    const depth = seniorAncestors.length;
    const isDominant = depth === 0;
    const parentNode = seniorAncestors[0] || null;
    const dominantNode = seniorAncestors[seniorAncestors.length - 1] || null;

    let role;
    let dominantKind = null;

    if (!isDominant) {
        role = 'subsidiary';
    } else if (projectIndex === 0) {
        role = 'dominant';
        dominantKind = 'bugworld_project_0_top';
    } else if (projectIndex !== null) {
        // Named bugworld_project_N (N>=1) but no senior ancestor:
        // the top folder above is missing (moved/orphaned install).
        role = 'dominant';
        dominantKind = 'orphaned_project_top';
    } else if (nestedProject1) {
        role = 'dominant';
        dominantKind = 'renamed_top_folder';
    } else {
        // A lone .bughub+dbug pair with nothing nested below is
        // dominant either way, but since the 2026-12-16 redraft a
        // scenario-two top MUST embed bugworld_project_1 (minimum
        // two instances), so a lone pair is either the root pair
        // or a legacy single-instance install -- never a verified
        // scenario-two top. The machine scan classifies it
        // legacy_single_pair unless it sits at a scan root.
        role = 'dominant';
        dominantKind = 'root_or_standalone_top';
    }

    if (!isDominant) {
        const dominantProjectIndex = dominantNode.project_index;

        dominantKind = dominantProjectIndex === 0
            ? 'bugworld_project_0_top'
            : dominantProjectIndex !== null
                ? 'project_top'
                : exists(path.join(dominantNode.pair_folder, 'bugworld_project_1', '.bughub'))
                    ? 'renamed_top_folder'
                    : 'root';
    }

    // Pair index inferred from position: project_N is pair N+1;
    // a renamed/standalone top is pair 1; a root .bughub is the
    // canonical root pair and is not assigned a 5000-series pair
    // index here (open question for Dbug when root and
    // bugworld_project_0 coexist).
    const inferredPairIndex = projectIndex !== null
        ? projectIndex + 1
        : dominantKind === 'renamed_top_folder'
            ? 1
            : null;

    const verification = !isDominant || projectIndex === 0 || nestedProject1
        ? 'verified_look_up_down'
        : dominantKind === 'orphaned_project_top'
            ? 'partially_verified_orphaned_project'
            : 'partially_verified_no_nested_project_1';

    const hierarchy = {
        determined: true,
        verification,
        bughub_root: bughubRoot,
        pair_folder: pairFolder,
        pair_folder_name: pairFolderName,
        project_index: projectIndex,
        inferred_pair_index: inferredPairIndex,
        role,
        is_dominant: isDominant,
        dominant_kind: dominantKind,
        depth,
        parent_bughub_root: parentNode ? parentNode.bughub_root : null,
        parent_pair_folder: parentNode ? parentNode.pair_folder : null,
        dominant_bughub_root: isDominant ? bughubRoot : dominantNode.bughub_root,
        dominant_pair_folder: isDominant ? pairFolder : dominantNode.pair_folder,
        chain_bughub_roots: [
            ...seniorAncestors.map(node => node.bughub_root).reverse(),
            bughubRoot
        ],
        declared,
        mismatch: null,
        evidence: {
            look_up_senior_ancestors: seniorAncestors.map(node => node.bughub_root),
            look_down_nested_bugworld_project_1: nestedProject1,
            bugworld_project_1_marker_present: nestedProject1,
            look_inside_flat_bugworld_project_1: nestedProject1,
            scenario_two_min_instances: SCENARIO_TWO_MIN_INSTANCES,
            scenario_two_minimum_met: nestedProject1,
            look_down_nested_next_project: nestedNextProject,
            sibling_dbug_present: siblingDbug
        }
    };

    hierarchy.mismatch = hierarchyMismatch(hierarchy, declared);

    return hierarchy;
}

function hierarchyMismatch(hierarchy, declared) {
    if (!declared || !hierarchy.determined) {
        return null;
    }

    const reasons = [];
    const claim = declaredDominanceClaim(declared);

    if (claim === 'dominant' && !hierarchy.is_dominant) {
        reasons.push('declared_dominant_but_senior_orchestrator_exists_above');
    }

    if (claim === 'subsidiary' && hierarchy.is_dominant) {
        reasons.push('declared_subsidiary_but_verified_dominant');
    }

    if (declared.depth !== null && declared.depth !== hierarchy.depth) {
        reasons.push(
            `declared_depth_${declared.depth}_but_verified_depth_${hierarchy.depth}`);
    }

    if (declared.pair_index !== null
        && hierarchy.inferred_pair_index !== null
        && declared.pair_index !== hierarchy.inferred_pair_index) {
        reasons.push(
            `declared_pair_index_${declared.pair_index}_but_inferred_${hierarchy.inferred_pair_index}`);
    }

    for (const [field, verified] of [
        ['parent_bughub_root', hierarchy.parent_bughub_root],
        ['dominant_bughub_root', hierarchy.dominant_bughub_root]
    ]) {
        if (declared[field]
            && path.resolve(declared[field]) !== (verified ? path.resolve(verified) : null)) {
            reasons.push(`declared_${field}_does_not_match_verified`);
        }
    }

    return reasons.length === 0 ? null : { reasons, declared };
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

        CREATE INDEX IF NOT EXISTS idx_sibling_pairs_instance
            ON sibling_pairs (instance_id);
        CREATE INDEX IF NOT EXISTS idx_port_bumps_instance
            ON port_bumps (instance_id);
        CREATE INDEX IF NOT EXISTS idx_port_allocations_pair
            ON port_allocations (pair_index, cell_start);

        -- Central-hub hierarchy registry: every Orchestrator this
        -- hub knows about, its verified role/depth, its parent and
        -- its dominant. The dominant's bugbase.db is the record
        -- subsidiaries defer to; a subsidiary mirrors its own chain
        -- here so its deferral is auditable locally too.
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

/*
 * Seed the reservations that make the design durable in bugbase.db:
 * ten sibling-pair hundred-blocks, and the emergency zero-reserve
 * port of every leasable cell. The old free secondary lease pool
 * reservation over 5000-5999 is marked released (deprecated), not
 * deleted, so the history stays readable.
 */
function seedReservations(database, now, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    if (!tableExists(database, 'port_reservations')) {
        return;
    }

    const insertReservation = database.prepare(`
        INSERT OR IGNORE INTO port_reservations (
            reservation_id, range_start, range_end, scope, owner,
            authority, reason, reserved_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `);

    for (const pair of siblingPairTable(bugworldYear)) {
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
            'Reserved hundred-block: sibling-pair ports plus downward cells ending 50-99 only; years 2026-2031 reserved. No free allocation in 5000-5999.',
            now
        );

        for (const cell of cellsForPair(pair.pair_index, bugworldYear)) {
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

/*
 * Record a determined hierarchy in bugbase.db: this Orchestrator,
 * its parent and its dominant in orchestrator_hierarchy, plus a
 * lifecycle audit event. Everything through the database.
 */
function recordHierarchy(database, hierarchy, now) {
    if (!hierarchy || !hierarchy.determined
        || !tableExists(database, 'orchestrator_hierarchy')) {
        return;
    }

    const upsert = database.prepare(`
        INSERT INTO orchestrator_hierarchy (
            bughub_root, pair_folder, role, dominant_kind, depth,
            pair_index, parent_bughub_root, dominant_bughub_root,
            declared_seniority, verification, mismatch_json, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(bughub_root) DO UPDATE SET
            pair_folder = excluded.pair_folder,
            role = excluded.role,
            dominant_kind = excluded.dominant_kind,
            depth = excluded.depth,
            pair_index = excluded.pair_index,
            parent_bughub_root = excluded.parent_bughub_root,
            dominant_bughub_root = excluded.dominant_bughub_root,
            declared_seniority = excluded.declared_seniority,
            verification = excluded.verification,
            mismatch_json = excluded.mismatch_json,
            updated_at = excluded.updated_at
    `);

    const declaredSeniority = hierarchy.declared
        ? (hierarchy.declared.role || hierarchy.declared.seniority || null)
        : null;

    upsert.run(
        hierarchy.bughub_root,
        hierarchy.pair_folder,
        hierarchy.role,
        hierarchy.dominant_kind,
        hierarchy.depth,
        hierarchy.inferred_pair_index,
        hierarchy.parent_bughub_root,
        hierarchy.dominant_bughub_root,
        declaredSeniority === null ? null : String(declaredSeniority),
        hierarchy.verification,
        hierarchy.mismatch ? JSON.stringify(hierarchy.mismatch) : null,
        now
    );

    // Parent and dominant stubs, so the chain is readable from any
    // one bugbase.db. Their own rows are completed when they run.
    for (const [bughubRoot, role] of [
        [hierarchy.parent_bughub_root, 'parent'],
        [hierarchy.dominant_bughub_root, 'dominant']
    ]) {
        if (bughubRoot && bughubRoot !== hierarchy.bughub_root) {
            database.prepare(`
                INSERT OR IGNORE INTO orchestrator_hierarchy (
                    bughub_root, pair_folder, role, updated_at
                ) VALUES (?, ?, ?, ?)
            `).run(bughubRoot, path.dirname(bughubRoot), role, now);
        }
    }

    recordLifecycleEvent(
        database,
        null,
        hierarchy.mismatch ? 'hierarchy_mismatch_detected' : 'hierarchy_determined',
        {
            bughub_root: hierarchy.bughub_root,
            role: hierarchy.role,
            dominant_kind: hierarchy.dominant_kind,
            depth: hierarchy.depth,
            parent_bughub_root: hierarchy.parent_bughub_root,
            dominant_bughub_root: hierarchy.dominant_bughub_root,
            verification: hierarchy.verification,
            mismatch: hierarchy.mismatch
        },
        now
    );
}

/*
 * Default deferral transport: HTTP to the dominant Orchestrator's
 * lease endpoints. Tests inject an in-process client instead, so
 * no real port is bound or contacted. The dominant is the central
 * hub: it leases and releases, the subsidiary only forwards.
 */
function createHttpDominantClient(options = {}) {
    const baseUrl = (options.baseUrl || '').replace(/\/$/, '');
    const apiPrefix = options.apiPrefix || '/bughub/v1';
    const timeoutMs = options.timeoutMs || 5000;

    function call(method, route, body) {
        return new Promise((resolve, reject) => {
            const url = new URL(`${baseUrl}${apiPrefix}${route}`);
            const transport = url.protocol === 'https:' ? https : http;
            const payload = body === undefined ? null : JSON.stringify(body);

            const request = transport.request(url, {
                method,
                timeout: timeoutMs,
                headers: payload
                    ? {
                        'Content-Type': 'application/json',
                        'Content-Length': Buffer.byteLength(payload)
                    }
                    : {}
            }, response => {
                let raw = '';

                response.on('data', chunk => { raw += chunk; });
                response.on('end', () => {
                    try {
                        resolve({
                            status: response.statusCode,
                            body: raw ? JSON.parse(raw) : {}
                        });
                    } catch (error) {
                        reject(new Error(
                            `Dominant Orchestrator returned non-JSON: ${error.message}`));
                    }
                });
            });

            request.on('timeout', () => {
                request.destroy(new Error(
                    `Dominant Orchestrator at ${baseUrl} timed out after ${timeoutMs}ms`));
            });
            request.on('error', reject);

            if (payload) {
                request.write(payload);
            }

            request.end();
        });
    }

    return {
        requestLease: payload => call('POST', '/port-leases/request', payload),
        releaseLease: blockId => call(
            'POST', `/port-leases/${encodeURIComponent(blockId)}/release`, {}),
        getLease: blockId => call(
            'GET', `/port-leases/${encodeURIComponent(blockId)}`),
        verifyLease: blockId => call(
            'POST', `/port-leases/${encodeURIComponent(blockId)}/verify`, {})
    };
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

    const bugworldYear = config && config.bugworldYear !== undefined
        ? config.bugworldYear
        : DEFAULT_BUGWORLD_YEAR;

    // Throws on an out-of-range declared year rather than leasing
    // under a wrong Orchestrator ending.
    orchestratorEndingForYear(bugworldYear);

    /*
     * Hierarchy: supplied by config (config.v2.2-draft.js determines
     * it), or determined here from config.bughubRoot. With neither,
     * this is a legacy/standalone allocator and leases locally as
     * before. Declared seniority (config.seniority /
     * config.hierarchyDeclaration) is a claim verified by
     * look-up/down -- flagged design decision, not confirmed by Dbug.
     */
    const hierarchy = config && config.hierarchy
        ? config.hierarchy
        : config && config.bughubRoot
            ? determineHierarchy({
                bughubRoot: config.bughubRoot,
                declared: config.hierarchyDeclaration
                    || (config.seniority !== undefined
                        ? { seniority: config.seniority, pair_index: config.pairIndex }
                        : null)
            })
            : null;

    const isSubsidiary = Boolean(
        hierarchy && hierarchy.determined && hierarchy.is_dominant === false);
    const hierarchyMismatchDetected = Boolean(hierarchy && hierarchy.mismatch);

    /*
     * Deferral transport to the dominant. An injected client wins
     * (tests); otherwise an HTTP client to the configured dominant
     * URL. config.dominantClient === null disables deferral, in
     * which case a subsidiary fails closed instead of leasing
     * locally behind the dominant's back.
     */
    const dominantClient = config && config.dominantClient !== undefined
        ? config.dominantClient
        : config && config.dominantOrchestratorUrl
            ? createHttpDominantClient({
                baseUrl: config.dominantOrchestratorUrl,
                apiPrefix: config.apiPrefix
            })
            : null;

    ensureAllocationSchema();
    ensureV22Schema(database);
    seedReservations(database, new Date().toISOString(), bugworldYear);
    recordHierarchy(database, hierarchy, new Date().toISOString());

    if (hierarchyMismatchDetected && logger && logger.warn) {
        logger.warn('Declared seniority does not match verified hierarchy', {
            bughub_root: hierarchy.bughub_root,
            role: hierarchy.role,
            mismatch: hierarchy.mismatch
        });
    }

    function instanceHasPairIndexColumn() {
        return database.prepare(`
            PRAGMA table_info(bugworld_instances)
        `).all().map(column => column.name).includes('pair_index');
    }

    async function isPortAvailable(port) {
        // Injectable checker (tests simulate occupation without
        // binding any real port). Production behaviour is the
        // bind-probe below.
        if (config && typeof config.isPortAvailable === 'function') {
            return Boolean(await config.isPortAvailable(port));
        }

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
     * beyond the pair's own five cells: if they are gone, the answer
     * is no, not a wander into another pair's hundred-block.
     */
    async function allocateCells(pairIndex, serviceCount, alreadyHeldCellStarts) {
        const cellsRequired = Math.ceil(serviceCount / USABLE_PORTS_PER_CELL);
        const selectedCells = [];
        const rejectedCells = [];

        for (const cell of cellsForPair(pairIndex, bugworldYear)) {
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

    function hierarchySummary() {
        if (!hierarchy) {
            return null;
        }

        return {
            determined: hierarchy.determined,
            verification: hierarchy.verification,
            role: hierarchy.role,
            is_dominant: hierarchy.is_dominant,
            dominant_kind: hierarchy.dominant_kind || null,
            depth: hierarchy.depth,
            bughub_root: hierarchy.bughub_root || null,
            parent_bughub_root: hierarchy.parent_bughub_root || null,
            dominant_bughub_root: hierarchy.dominant_bughub_root || null,
            mismatch: hierarchy.mismatch || null
        };
    }

    function jurisdiction() {
        return {
            authority: isSubsidiary
                ? 'dominant_bughub_orchestrator_via_deferral'
                : 'bughub_orchestrator',
            seniority: hierarchy && hierarchy.determined
                ? hierarchy.role
                : config && config.seniority !== undefined ? config.seniority : null,
            hierarchy: hierarchySummary(),
            guarantee: 'better_chance_not_absolute',
            on_collision: 'apply_dbpa_strategy_bump_by_10000'
        };
    }

    function describeHierarchy() {
        return {
            status: 200,
            body: {
                bugworld_year: bugworldYear,
                hierarchy: hierarchySummary(),
                chain_bughub_roots: hierarchy && hierarchy.chain_bughub_roots
                    ? hierarchy.chain_bughub_roots
                    : null,
                evidence: hierarchy ? hierarchy.evidence : null,
                deferral: {
                    required: isSubsidiary,
                    transport_configured: dominantClient !== null,
                    dominant_bughub_root: hierarchy
                        ? hierarchy.dominant_bughub_root || null
                        : null
                },
                canonical_root_services: canonicalRootServices(bugworldYear)
            }
        };
    }

    /*
     * Declared-vs-verified mismatch: fail closed. Leasing under a
     * stale declaration (e.g. still claiming dominant after a root
     * .bughub appeared above, or after the folder was moved) is
     * exactly how two hubs end up managing the same bindings.
     * FLAGGED design decision for Dbug's ruling.
     */
    function hierarchyMismatchRefusal(action) {
        recordLifecycleEvent(database, null, 'port_lease_refused', {
            reason: 'hierarchy_mismatch',
            action,
            mismatch: hierarchy.mismatch,
            verified_role: hierarchy.role,
            dominant_bughub_root: hierarchy.dominant_bughub_root
        }, new Date().toISOString());

        return {
            status: 409,
            body: {
                error: 'Declared seniority does not match verified hierarchy',
                hierarchy: hierarchySummary(),
                mismatch: hierarchy.mismatch,
                policy: 'Seniority declared at install is verified by looking up (root .bughub / parent) and down (flat bugworld_project_1); the filesystem wins and no lease is granted under a mismatched declaration.',
                workaround: 'Correct port_doctrine seniority/hierarchy in config/bughub.json to match the verified hierarchy, or move the install back, then retry.'
            }
        };
    }

    function dominantUnreachableRefusal(action, error) {
        recordLifecycleEvent(database, null, 'hierarchy_deferral_failed', {
            action,
            dominant_bughub_root: hierarchy.dominant_bughub_root,
            error: error ? error.message : 'no dominant transport configured'
        }, new Date().toISOString());

        return {
            status: 503,
            body: {
                error: 'Dominant Orchestrator unreachable; subsidiary will not lease locally',
                hierarchy: hierarchySummary(),
                detail: error ? error.message : 'No dominant transport configured',
                policy: 'A subsidiary Orchestrator defers directly to the dominant; the dominant leases and releases ports to avoid collision. If the dominant cannot be reached, the request fails closed rather than leasing behind its back.',
                workaround: 'Start the dominant Orchestrator (or fix dominant_orchestrator_url in config/bughub.json), then retry.'
            }
        };
    }

    async function deferToDominant(action, payload, invoke) {
        if (!dominantClient || typeof dominantClient[action] !== 'function') {
            return dominantUnreachableRefusal(action, null);
        }

        let result;

        try {
            result = await invoke(dominantClient);
        } catch (error) {
            return dominantUnreachableRefusal(action, error);
        }

        recordLifecycleEvent(database, payload.instance_id || null,
            'hierarchy_deferred_to_dominant', {
                action,
                dominant_bughub_root: hierarchy.dominant_bughub_root,
                dominant_status: result.status,
                block_id: result.body ? result.body.block_id || null : null
            }, new Date().toISOString());

        return {
            status: result.status,
            body: {
                ...result.body,
                deferred: true,
                answered_by: 'dominant_bughub_orchestrator',
                deferred_from_bughub_root: hierarchy.bughub_root,
                hierarchy: hierarchySummary()
            }
        };
    }

    /*
     * Where this pair would actually bind today: its reserved ports,
     * or their DBPA bumps if occupied. Observes only; binds nothing
     * permanently and records nothing (recording is an open question).
     */
    async function describePair(pairIndex, options = {}) {
        const pair = siblingPairPorts(pairIndex, bugworldYear);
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
            leasable_cells: cellsForPair(pairIndex, bugworldYear).map(cell => ({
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
                bugworld_year: bugworldYear,
                jurisdiction: jurisdiction(),
                leases: blocks.map(block => ({
                    ...block,
                    allocation_count: getLeaseAllocations(block.block_id).length
                }))
            }
        };
    }

    function getLeaseLocally(blockId) {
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

    /*
     * A subsidiary answers its own allocations, but the lease rows
     * live in the dominant's bugbase.db: a local miss defers up.
     * Returns a plain result locally (legacy shape), or a Promise
     * when deferring; route handlers already await results.
     */
    function getLease(blockId) {
        const local = getLeaseLocally(blockId);

        if (!isSubsidiary || local.status !== 404) {
            return local;
        }

        return deferToDominant('getLease', {},
            client => client.getLease(blockId));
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

        if (isSubsidiary && getLeaseLocally(blockId).status === 404) {
            return deferToDominant('verifyLease', {},
                client => client.verifyLease(blockId));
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
                    error: `service_count ${serviceCount} exceeds the maximum of ${MAX_SERVICES_PER_INSTANCE} usable ports per instance (five cells of nine usable ports; the 0-ending port of each cell is emergency reserve)`,
                    max_services_per_instance: MAX_SERVICES_PER_INSTANCE,
                    max_cells_per_instance: MAX_CELLS_PER_INSTANCE,
                    workaround: 'Request at most 45 services for one instance, or use another sibling pair.'
                }
            };
        }

        if (hierarchyMismatchDetected) {
            return hierarchyMismatchRefusal('request_lease');
        }

        /*
         * Subsidiary: defer directly to the dominant. The dominant (central
         * hub) leases the ports in its bugbase.db; this Orchestrator
         * answers its own allocation request only by forwarding it
         * and relaying the dominant's answer. No local lease rows
         * are written here, only the deferral audit event.
         */
        if (isSubsidiary) {
            const deferredPairIndex = options.pair_index !== undefined
                ? options.pair_index
                : config && config.pairIndex !== undefined
                    ? config.pairIndex
                    : hierarchy.inferred_pair_index;
            const payload = {
                instance_id: instanceId,
                service_count: serviceCount,
                contiguous: contiguous === true,
                pair_index: deferredPairIndex,
                deferred_from: options.deferred_from || {
                    bughub_root: hierarchy.bughub_root,
                    pair_folder: hierarchy.pair_folder,
                    pair_index: deferredPairIndex,
                    role: hierarchy.role,
                    depth: hierarchy.depth
                }
            };

            return deferToDominant('requestLease', payload,
                client => client.requestLease(payload));
        }

        const pairIndexColumn = instanceHasPairIndexColumn()
            ? ', pair_index'
            : '';

        let instance = database.prepare(`
            SELECT instance_id${pairIndexColumn}
            FROM bugworld_instances
            WHERE instance_id = ?
        `).get(instanceId);

        if (!instance && options.deferred_from && options.deferred_from.bughub_root) {
            /*
             * Central hub: a subsidiary instance deferring its first
             * lease is registered in the dominant's bugbase.db, so
             * the dominant's record of bindings is complete.
             * FLAGGED design decision: whether registration must
             * instead happen centrally before any lease is an open
             * question for Dbug (instanceRoutes is outside this
             * strand). Only the deferred-from path is recorded; no
             * config/vault contents are read.
             */
            const registeredAt = new Date().toISOString();
            const deferredPairIndex = isValidPairIndex(options.pair_index)
                ? options.pair_index
                : options.deferred_from.pair_index;

            try {
                database.prepare(`
                    INSERT INTO bugworld_instances (
                        instance_id, instance_name, root_path,
                        created_at, updated_at, pair_index, seniority,
                        hierarchy_role, parent_bughub_root,
                        dominant_bughub_root
                    ) VALUES (?, ?, ?, ?, ?, ?, 'subsidiary', 'subsidiary', ?, ?)
                `).run(
                    instanceId,
                    instanceId,
                    options.deferred_from.pair_folder
                        || path.dirname(options.deferred_from.bughub_root),
                    registeredAt,
                    registeredAt,
                    isValidPairIndex(deferredPairIndex) ? deferredPairIndex : null,
                    hierarchy && hierarchy.determined ? hierarchy.bughub_root : null,
                    hierarchy && hierarchy.determined ? hierarchy.dominant_bughub_root : null
                );
            } catch (error) {
                return {
                    status: 409,
                    body: {
                        error: `Could not register deferred instance in dominant bugbase.db: ${error.message}`,
                        instance_id: instanceId
                    }
                };
            }

            recordLifecycleEvent(database, instanceId,
                'hierarchy_deferred_instance_registered', {
                    deferred_from: options.deferred_from
                }, registeredAt);

            instance = database.prepare(`
                SELECT instance_id${pairIndexColumn}
                FROM bugworld_instances
                WHERE instance_id = ?
            `).get(instanceId);
        }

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
                    policy: 'At most five cells (endings 50-99) may be leased to one instance; the years 2026-2031 are reserved. That is it; do not give any more.',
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
                    pair: siblingPairPorts(pairIndex, bugworldYear),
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
        const deferredFrom = options.deferred_from || null;
        const recordedSeniority = deferredFrom
            ? 'subsidiary'
            : hierarchy && hierarchy.determined
                ? hierarchy.role
                : config && config.seniority !== undefined
                    ? String(config.seniority)
                    : null;
        const dominantBughubRoot = hierarchy && hierarchy.determined
            ? hierarchy.dominant_bughub_root
            : null;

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
                    seniority,
                    hierarchy_role,
                    dominant_bughub_root,
                    deferred_from_bughub_root
                )
                VALUES (?, ?, ?, ?, ?, ?, 'active', ?, ?, 'downward', ?, ?, ?, ?, ?)
            `).run(
                blockId,
                instanceId,
                Math.min(...cellStarts),
                Math.max(...cellEnds),
                serviceCount,
                ALLOCATION_MODE,
                now,
                pairIndex,
                deferredFrom
                    ? 'dominant_bughub_orchestrator'
                    : 'bughub_orchestrator',
                recordedSeniority,
                deferredFrom ? 'subsidiary' : recordedSeniority,
                dominantBughubRoot,
                deferredFrom ? deferredFrom.bughub_root || null : null
            );

            database.prepare(`
                UPDATE bugworld_instances
                SET pair_index = ?,
                    seniority = COALESCE(seniority, ?),
                    hierarchy_role = COALESCE(hierarchy_role, ?),
                    dominant_bughub_root = COALESCE(dominant_bughub_root, ?),
                    updated_at = ?
                WHERE instance_id = ?
            `).run(
                pairIndex,
                recordedSeniority,
                deferredFrom ? 'subsidiary' : recordedSeniority,
                dominantBughubRoot,
                now,
                instanceId
            );

            database.prepare(`
                UPDATE sibling_pairs
                SET instance_id = ?,
                    seniority = COALESCE(seniority, ?),
                    hierarchy_role = COALESCE(hierarchy_role, ?),
                    dominant_bughub_root = COALESCE(dominant_bughub_root, ?),
                    updated_at = ?
                WHERE pair_index = ?
            `).run(
                instanceId,
                recordedSeniority,
                deferredFrom ? 'subsidiary' : recordedSeniority,
                dominantBughubRoot,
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
                deferred_from: deferredFrom,
                dominant_bughub_root: dominantBughubRoot,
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
                    pair: siblingPairPorts(pairIndex, bugworldYear),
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

    function releaseLeaseLocally(blockId) {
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

    /*
     * The dominant releases ports, so a subsidiary defers release
     * directly to the dominant too. A legacy block that only exists locally
     * (leased before the hierarchy was determined) is released
     * locally only if the dominant does not know it. Release is
     * allowed even under a declared-vs-verified mismatch: freeing
     * ports through the verified path cannot create a collision.
     * Returns a plain result locally, or a Promise when deferring.
     */
    function releaseLease(blockId) {
        if (!isSubsidiary || !blockId) {
            return releaseLeaseLocally(blockId);
        }

        return (async () => {
            const deferred = await deferToDominant('releaseLease', {},
                client => client.releaseLease(blockId));

            if (deferred.status === 404
                && getLeaseLocally(blockId).status === 200) {
                const local = releaseLeaseLocally(blockId);

                return {
                    status: local.status,
                    body: {
                        ...local.body,
                        released_locally_legacy_block: true,
                        hierarchy: hierarchySummary()
                    }
                };
            }

            return deferred;
        })();
    }

    return {
        listLeases,
        getLease,
        requestLease,
        verifyLease,
        releaseLease,
        describePair,
        describeHierarchy,
        hierarchy: hierarchySummary(),
        bugworldYear,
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
    DEFAULT_BUGWORLD_YEAR,
    CANONICAL_SERVICES,
    orchestratorEndingForYear,
    canonicalRootServices,
    canonicalServicesForPair,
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
    determineHierarchy,
    scanMachineHierarchy,
    verifiedPair,
    isValidScenarioTwoInstanceCount,
    SCENARIO_TWO_MIN_INSTANCES,
    SCENARIO_TWO_MAX_INSTANCES,
    hierarchyMismatch,
    normalizeDeclaredHierarchy,
    createHttpDominantClient,
    ensureV22Schema,
    seedReservations,
    recordHierarchy,
    recordLifecycleEvent,
    recordDbpaBump
};
