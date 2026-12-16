'use strict';

/*
 * DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
 * Hard-lock date: 2026-12-22. Companion draft to
 * portAllocator.v2.2-draft.js; do not deploy over the running
 * .bughub/src/serviceFactory.js without Dbug Pro's approval.
 *
 * Changes from the current serviceFactory.js are deliberately small:
 * main.js needs no change at all, and the route wiring here is
 * unchanged. What changes is start(): the listen port comes from
 * the pair-derived config (5026-series pre-foundation, not 2026),
 * pair index and seniority are logged, and if the derived port is
 * occupied the DBPA strategy bumps by 10,000 (5026 -> 15026) with
 * each bump logged. Whether/how a bump is recorded durably is an
 * open question for Dbug Pro. createService() also returns
 * { server, config } alongside start() so tests can inspect the
 * bound port; that is backward compatible.
 */

const http = require('node:http');
const { resolveConfig } = require('./config');
const { openDatabase } = require('./database');
const { createLogger } = require('./logger');
const { createPortAllocator } = require('./portAllocator');
const { registerHealthRoutes } = require('./routes/healthRoutes');
const { registerMachineRoutes } = require('./routes/machineRoutes');
const { registerReservationRoutes } = require('./routes/reservationRoutes');
const { registerInstanceRoutes } = require('./routes/instanceRoutes');
const { registerLeaseRoutes } = require('./routes/leaseRoutes');


function createRouter() {
    const routes = [];


    return {
        get(path, handler) {
            routes.push({
                method: 'GET',
                path,
                handler
            });
        },
        post(path, handler) {
            routes.push({
                method: 'POST',
                path,
                handler
            });
        },
        routes
    };
}


function createService() {
    const config = resolveConfig();
    const logger = createLogger();
    const startedAt = Date.now();


    if (config.dryRun) {
        logger.info('BUGHUB orchestrator dry-run validation started', {
            bughub_root: config.bughubRoot,
            database_path: config.databasePath,
            listen_host: config.listenHost,
            listen_port: config.listenPort
        });


        const database = openDatabase(config.databasePath);


        const reservationCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM port_reservations
        `).get().count;


        const instanceCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM bugworld_instances
        `).get().count;


        const allocationCount = database.prepare(`
            SELECT COUNT(*) AS count
            FROM port_allocations
        `).get().count;


        database.close();


        logger.info('BUGHUB orchestrator dry-run validation passed', {
            reservation_count: reservationCount,
            instance_count: instanceCount,
            allocation_count: allocationCount
        });


        return {
            start() {
                logger.info('Dry-run complete. Service was not started.');
            }
        };
    }


    const database = openDatabase(config.databasePath);
    const router = createRouter();
    const portAllocator = createPortAllocator(database, config, logger);


    registerHealthRoutes(router, config, startedAt);
    registerMachineRoutes(router, config);
    registerReservationRoutes(router, database, config);
    registerInstanceRoutes(router, database, config, logger, portAllocator);
    registerLeaseRoutes(router, config, portAllocator);


    const server = http.createServer((request, response) => {
        const url = new URL(request.url, `http://${request.headers.host || '127.0.0.1'}`);
        const pathName = url.pathname;


        for (const route of router.routes) {
            if (route.method !== request.method) {
                continue;
            }


            const parameterNames = [];
            const routePattern = route.path
                .replace(/:([A-Za-z0-9_]+)/g, (match, name) => {
                    parameterNames.push(name);
                    return '([^/]+)';
                });


            const match = pathName.match(new RegExp(`^${routePattern}$`));


            if (!match) {
                continue;
            }


            const parameters = {};


            parameterNames.forEach((name, index) => {
                parameters[name] = decodeURIComponent(match[index + 1]);
            });


            if (request.method === 'POST') {
                let rawBody = '';


                request.on('data', chunk => {
                    rawBody += chunk;
                });


                request.on('end', async () => {
                    try {
                        const requestBody = rawBody
                            ? JSON.parse(rawBody)
                            : {};


                        const result = await route.handler(requestBody, parameters);


                        if (!result || typeof result.status !== 'number' || !result.body) {
                            throw new Error('Route handler returned an invalid response');
                        }


                        response.writeHead(result.status, {
                            'Content-Type': 'application/json'
                        });


                        response.end(JSON.stringify(result.body));
                    }
                    catch (error) {
                        logger.error('Request handling failed', {
                            path: pathName,
                            error: error.message
                        });


                        response.writeHead(500, {
                            'Content-Type': 'application/json'
                        });


                        response.end(JSON.stringify({
                            error: 'Request handling failed',
                            detail: error.message
                        }));
                    }
                });


                return;
            }


            Promise.resolve(route.handler({}, parameters))
                .then(result => {
                    if (!result || typeof result.status !== 'number' || !result.body) {
                        throw new Error('Route handler returned an invalid response');
                    }


                    response.writeHead(result.status, {
                        'Content-Type': 'application/json'
                    });


                    response.end(JSON.stringify(result.body));
                })
                .catch(error => {
                    logger.error('Request handling failed', {
                        path: pathName,
                        error: error.message
                    });


                    response.writeHead(500, {
                        'Content-Type': 'application/json'
                    });


                    response.end(JSON.stringify({
                        error: 'Request handling failed',
                        detail: error.message
                    }));
                });


            return;
        }


        response.writeHead(404, {
            'Content-Type': 'application/json'
        });


        response.end(JSON.stringify({
            error: 'Endpoint not found'
        }));
    });


    return {
        server,
        config,
        start() {
            const DBPA_BUMP = 10000;
            const MAX_TCP_PORT = 65535;
            let candidatePort = config.listenPort;

            const attemptListen = () => {
                const onError = (error) => {
                    if (error.code === 'EADDRINUSE' && candidatePort + DBPA_BUMP <= MAX_TCP_PORT) {
                        logger.warn('BUGHUB orchestrator port occupied; applying DBPA strategy', {
                            occupied_port: candidatePort,
                            bumped_port: candidatePort + DBPA_BUMP,
                            pair_index: config.pairIndex,
                            seniority: config.seniority
                        });
                        candidatePort += DBPA_BUMP;
                        attemptListen();
                        return;
                    }

                    logger.error('BUGHUB orchestrator failed to listen', {
                        listen_host: config.listenHost,
                        listen_port: candidatePort,
                        error: error.message
                    });
                    throw error;
                };

                server.once('error', onError);
                server.listen(candidatePort, config.listenHost, () => {
                    server.removeListener('error', onError);
                    logger.info('BUGHUB orchestrator listening', {
                        listen_host: config.listenHost,
                        listen_port: candidatePort,
                        derived_listen_port: config.derivedListenPort,
                        dbpa_bumps: (candidatePort - config.listenPort) / DBPA_BUMP,
                        pair_index: config.pairIndex,
                        seniority: config.seniority,
                        health_path: `${config.apiPrefix}/health`
                    });
                });
            };

            attemptListen();
        }
    };
}


module.exports = {
    createService
};
