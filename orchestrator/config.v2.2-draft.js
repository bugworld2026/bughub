'use strict';

/*
 * DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
 * Hard-lock date: 2026-12-22. Companion draft to
 * portAllocator.v2.2-draft.js; do not deploy over the running
 * .bughub/src/config.js without Dbug Pro's approval.
 *
 * Changes from the current config.js:
 * - The Orchestrator listen port is derived from this pair's index:
 *   5026+(pair-1)*100 pre-foundation. Port 2026 is forgotten at this
 *   stage (it returns at First Foundation stabilisation).
 * - config.pairIndex and config.seniority are read from
 *   port_doctrine in config/bughub.json (pair_index, seniority).
 *   The root/home pair has top seniority.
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

const MAX_PAIRS = 10;
const ORCHESTRATOR_BASE_PORT = 5026;
const UBI_BASE_PORT = 5005;
const PAIR_STEP = 100;

function readJsonFile(filePath) {
    if (!fs.existsSync(filePath)) {
        return null;
    }

    return JSON.parse(fs.readFileSync(filePath, 'utf8'));
}

function orchestratorPortForPair(pairIndex) {
    return ORCHESTRATOR_BASE_PORT + (pairIndex - 1) * PAIR_STEP;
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
    const pairIndex = doctrine.pair_index === undefined ? 1 : doctrine.pair_index;

    if (!Number.isInteger(pairIndex) || pairIndex < 1 || pairIndex > MAX_PAIRS) {
        throw new Error(
            `port_doctrine.pair_index must be an integer between 1 and ${MAX_PAIRS}: ${pairIndex}`
        );
    }

    const derivedListenPort = orchestratorPortForPair(pairIndex);
    const listenPortOverride = process.env.BUGHUB_LISTEN_PORT
        ? Number(process.env.BUGHUB_LISTEN_PORT)
        : null;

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
        seniority: doctrine.seniority === undefined ? null : doctrine.seniority,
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
