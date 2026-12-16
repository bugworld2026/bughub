'use strict';

/*
 * DRAFT v2.2 — pre-foundation — Bugworld 2026 — NOT LOCKED.
 * Hard-lock date: 2026-12-22. Companion draft to
 * portAllocator.v2.2-draft.js.
 *
 * Only change from the current leaseRoutes.js: the lease request
 * passes pair_index through to the allocator, because cells are
 * leased inside one sibling pair's hundred-block and nowhere else.
 */

function registerLeaseRoutes(router, config, portAllocator) {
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
            { pair_index: body.pair_index }
        );
    });

    router.post(`${config.apiPrefix}/port-leases/:blockId/verify`, (body, parameters) => {
        return portAllocator.verifyLease(parameters.blockId);
    });

    router.post(`${config.apiPrefix}/port-leases/:blockId/release`, (body, parameters) => {
        return portAllocator.releaseLease(parameters.blockId);
    });
}

module.exports = {
    registerLeaseRoutes
};
