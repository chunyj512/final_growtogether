"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.assertTemplateV2 = assertTemplateV2;
function assertTemplateV2(t) {
    if (!t || t.schemaVersion !== 2)
        throw new Error('Invalid schemaVersion');
    if (!Array.isArray(t.timeBlocks))
        throw new Error('timeBlocks missing');
    if (typeof t.fallbackActivities !== 'object')
        throw new Error('fallbackActivities missing');
}
//# sourceMappingURL=validators.js.map