"use strict";
/**
 * 가중치 및 배열 병합 유틸리티
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.mergeMultiply = mergeMultiply;
exports.union = union;
function mergeMultiply(objs) {
    const result = {};
    for (const obj of objs) {
        for (const [key, value] of Object.entries(obj)) {
            result[key] = (result[key] ?? 1.0) * value;
        }
    }
    return result;
}
function union(arrA, arrB) {
    return [...new Set([...arrA, ...arrB])];
}
//# sourceMappingURL=merge.js.map