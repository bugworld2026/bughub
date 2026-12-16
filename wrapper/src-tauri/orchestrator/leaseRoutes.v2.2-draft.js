'use strict';

/*
 * DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
 * Hard-lock date: 2026-12-22. Companion draft to
 * portAllocator.v2.2-draft.js.
 *
 * Changes from the current leaseRoutes.js:
 * - The lease request passes pair_index through to the allocator,
 *   because cells are leased inside one sibling pair's
 *   hundred-block and nowhere else.
 * - It also passes deferred_from through: a subsidiary Orchestrator
 *   defers up the chain to the dominant (central hub), which leases
 *   and releases ports in its bugbase.db. The dominant records who
 *   deferred. Release/get/verify may likewise defer, so handlers
 *   return the allocator result directly (the router awaits it).
 * - GET {apiPrefix}/hierarchy reports this Orchestrator's verified
 *   place in the hierarchy (look-up/down), its dominant, and any
 *   declared-vs-verified seniority mismatch.
 */

function registerLeaseRoutes(router, config, portAllocator) {
    router.get(`${config.apiPrefix}/hierarchy`, () => {
        return portAllocator.describeHierarchy();
    });

    router.get(`${config.apiPrefix}/port-leases`, () => {
        return portAllocator.listLeases();
    });

    router.get(`${config.apiPrefix}/port-leases/:blockId`, (body, parameters) => {
        return portAllocator.getLease(parameters.blockId);
    });

    router.post(`${config.apiPrefix}/port-leases/request`, async (body) => {
        return await portAllocator.requestLease(
            body.instance_id,
            body.service_count,
            body.contiguous === true,
            {
                pair_index: body.pair_index,
                deferred_from: body.deferred_from || null
            }
        );
    });

    router.post(`${config.apiPrefix}/port-leases/:blockId/verify`, async (body, parameters) => {
        return await portAllocator.verifyLease(parameters.blockId);
    });

    router.post(`${config.apiPrefix}/port-leases/:blockId/release`, async (body, parameters) => {
        return await portAllocator.releaseLease(parameters.blockId);
    });
}

module.exports = {
    registerLeaseRoutes
};
