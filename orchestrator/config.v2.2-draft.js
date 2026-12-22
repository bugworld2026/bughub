'use strict';

/*
 * DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
 * Hard-lock date: 2026-12-22. Companion draft to
 * portAllocator.v2.2-draft.js; do not deploy over the running
 * .bughub/src/config.js without Dbug Pro's approval.
 *
 * Changes from the current config.js:
 * - The Orchestrator listen port is derived from this pair's index
 *   and the Bugworld year: pair 1 is 5026 in Bugworld 2026, 5027
 *   in Bugworld 2027, stepping by 100 per pair. Port 2026 is
 *   forgotten at this stage (it returns at First Foundation
 *   stabilisation). The Bugworld year is declared in
 *   port_doctrine.bugworld_year (default 2026), never derived from
 *   the calendar date, because Bugworld years turn at the Chinese
 *   New Year new moon.
 * - Hierarchy (Dbug, 2026-12-16): one central hub manages
 *   bindings. A .bughub at the root is top, most senior dominant
 *   ("number one boss"); otherwise bugworld_project_0 (or the
 *   user-renamed top folder) is most senior dominant; subsidiary
 *   Orchestrators defer directly to the dominant and the dominant leases and
 *   releases ports. This config determines the hierarchy by
 *   looking up (root .bughub / parent pair) and inside (flat
 *   bugworld_project_1), via portAllocator's determineHierarchy.
 * - DESIGN DECISION, FLAGGED, NOT CONFIRMED BY DBUG: seniority
 *   declared at install in port_doctrine (seniority, and the
 *   optional hierarchy object: role, depth, parent_bughub_root,
 *   dominant_bughub_root) was Muse's proposal. It is treated as a
 *   claim verified by look-up/down; config.seniority reports the
 *   verified role when determined, config.declaredSeniority keeps
 *   the declaration, and a mismatch is surfaced in
 *   config.hierarchy.mismatch (the allocator then fails closed).
 * - A subsidiary's dominant endpoint comes from
 *   port_doctrine.dominant_orchestrator_url, else
 *   dominant_orchestrator_port, else — when the dominant is a
 *   project top folder — pair 1's Orchestrator port for the
 *   Bugworld year. When the dominant is a root .bughub no port is
 *   guessed (2026 canonical vs 5026 pre-foundation is an open
 *   question); declare the URL/port at install.
 * - The secondary lease range (5000-5999) is removed: that whole
 *   range is reserved for the ten sibling pairs and their cells.
 *   secondaryLeaseRangeStart/End are returned as null so any old
 *   code still reading them fails loudly instead of allocating
 *   freely across the reserved series.
 * - BUGHUB_LISTEN_PORT may override the derived port. That is how a
 *   DBPA bump (5026 -> 15026) or a test boot is expressed until the
 *   bump-recording question is settled.
 */

const fs = require('node:fs');
const path = require('node:path');

// In the repo the allocator draft keeps its draft suffix; deployed
// beside this file it is portAllocator.js. Support both names.
let allocatorModule = null;

try {
    allocatorModule = require('./portAllocator.v2.2-draft');
} catch {
    allocatorModule = require('./portAllocator');
}

const { determineHierarchy, siblingPairPorts, DEFAULT_BUGWORLD_YEAR } = allocatorModule;

const MAX_PAIRS = 10;
const UBI_BASE_PORT = 5005;
const PAIR_STEP = 100;

function readJsonFile(filePath) {
    if (!fs.existsSync(filePath)) {
        return null;
    }

    return JSON.parse(fs.readFileSync(filePath, 'utf8'));
}

function orchestratorPortForPair(pairIndex, bugworldYear = DEFAULT_BUGWORLD_YEAR) {
    return siblingPairPorts(pairIndex, bugworldYear).orchestrator_port;
}

function ubiPortForPair(pairIndex) {
    return UBI_BASE_PORT + (pairIndex - 1) * PAIR_STEP;
}

function resolveConfig() {
    const bughubRoot = process.env.BUGHUB_ROOT || '/home/hatch/.bughub';
    const configPath = path.join(bughubRoot, 'config', 'bughub.json');
    const machineConfig = readJsonFile(configPath);

    if (!machineConfig) {
        throw new Error(`BUGHUB machine configuration not found: ${configPath}`);
    }

    const serviceRoot = path.join(bughubRoot, 'src');
    const defaultsPath = path.join(serviceRoot, 'config', 'defaults.json');
    const serviceDefaults = readJsonFile(defaultsPath) || {};

    const databasePath = path.join(bughubRoot, 'db', 'bugbase.db');

    if (!fs.existsSync(databasePath)) {
        throw new Error(`BUGHUB machine database not found: ${databasePath}`);
    }

    const doctrine = machineConfig.port_doctrine || {};
    const bugworldYear = doctrine.bugworld_year === undefined
        ? DEFAULT_BUGWORLD_YEAR
        : doctrine.bugworld_year;

    // Throws on an out-of-range declared year.
    orchestratorPortForPair(1, bugworldYear);

    const declaredSeniority = doctrine.seniority === undefined
        ? null
        : doctrine.seniority;
    const hierarchyDeclaration = {
        ...(doctrine.hierarchy || {}),
        seniority: declaredSeniority,
        pair_index: doctrine.pair_index === undefined ? null : doctrine.pair_index
    };

    const hierarchy = determineHierarchy({
        bughubRoot,
        declared: hierarchyDeclaration
    });

    const pairIndex = doctrine.pair_index === undefined
        ? (hierarchy.inferred_pair_index || 1)
        : doctrine.pair_index;

    if (!Number.isInteger(pairIndex) || pairIndex < 1 || pairIndex > MAX_PAIRS) {
        throw new Error(
            `port_doctrine.pair_index must be an integer between 1 and ${MAX_PAIRS}: ${pairIndex}`
        );
    }

    const derivedListenPort = orchestratorPortForPair(pairIndex, bugworldYear);
    const listenPortOverride = process.env.BUGHUB_LISTEN_PORT
        ? Number(process.env.BUGHUB_LISTEN_PORT)
        : null;

    let dominantOrchestratorUrl = doctrine.dominant_orchestrator_url || null;

    if (!dominantOrchestratorUrl && doctrine.dominant_orchestrator_port) {
        dominantOrchestratorUrl =
            `http://127.0.0.1:${doctrine.dominant_orchestrator_port}`;
    }

    if (!dominantOrchestratorUrl
        && hierarchy.determined
        && hierarchy.is_dominant === false
        && ['bugworld_project_0_top', 'renamed_top_folder', 'project_top']
            .includes(hierarchy.dominant_kind)) {
        // Dominant is the top project folder: pair 1's Orchestrator.
        dominantOrchestratorUrl =
            `http://127.0.0.1:${orchestratorPortForPair(1, bugworldYear)}`;
    }

    return {
        schemaVersion: 1,
        serviceName: 'bughub-orchestrator',
        scope: 'machine',
        bughubRoot,
        configPath,
        machineName: machineConfig.machine_name,
        databasePath,
        databaseDriver: machineConfig.database.driver,
        listenHost: machineConfig.control.listen_host,
        listenPort: listenPortOverride || derivedListenPort,
        derivedListenPort,
        listenPortOverridden: listenPortOverride !== null,
        apiPrefix: machineConfig.control.api_prefix,
        pairIndex,
        bugworldYear,
        // Verified role wins; the declaration is kept alongside.
        seniority: hierarchy.determined ? hierarchy.role : declaredSeniority,
        declaredSeniority,
        hierarchy,
        hierarchyDeclaration,
        dominantOrchestratorUrl,
        unelevatedUbiPort: ubiPortForPair(pairIndex),
        orchestratorPort: derivedListenPort,
        maxPairs: MAX_PAIRS,
        // Deprecated in v2.2: no free allocation across 5000-5999.
        secondaryLeaseRangeStart: null,
        secondaryLeaseRangeEnd: null,
        allocationModes: serviceDefaults.allocation_modes || {},
        dryRun: process.argv.includes('--dry-run')
    };
}

module.exports = {
    resolveConfig,
    orchestratorPortForPair,
    ubiPortForPair
};
