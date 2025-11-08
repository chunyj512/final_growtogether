"use strict";
/**
 * 오버라이드 및 동적 규칙 적용 (Template → Tag Pool 구조)
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.applyOverrides = applyOverrides;
exports.fillFallbacks = fillFallbacks;
const time_js_1 = require("./time.js");
function applyOverrides(slots, overrides) {
    for (const ov of overrides) {
        const { when, item, action } = ov;
        for (const slot of slots) {
            const timeOk = when.time ? (0, time_js_1.within)(slot.time, when.time) : true;
            const tagOk = when.ifTagsAny ? when.ifTagsAny.some(t => slot.tags.includes(t)) : true;
            if (timeOk && tagOk) {
                if (action === 'replace_or_insert') {
                    slot.activity = item.activity;
                    slot.tags = item.tags;
                    slot.tip = item.tip;
                    slot.__source = 'package';
                }
                else if (action === 'insert') {
                    if (!slot.activity) {
                        slot.activity = item.activity;
                        slot.tags = item.tags;
                        slot.tip = item.tip;
                        slot.__source = 'package';
                    }
                }
            }
        }
    }
}
function fillFallbacks(slots, fallbackActivities) {
    for (const slot of slots) {
        if (slot.activity)
            continue;
        for (const tag of slot.tags) {
            const list = fallbackActivities[tag];
            if (list && list.length) {
                const pick = list[Math.floor(Math.random() * list.length)];
                slot.activity = pick.activity;
                slot.tip = pick.tip;
                slot.__source = 'template';
                break;
            }
        }
    }
}
//# sourceMappingURL=overrides.js.map