"use strict";
/**
 * 오버라이드 및 동적 규칙 적용
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.applyOverrides = applyOverrides;
exports.applyDynamicRules = applyDynamicRules;
const time_1 = require("./time");
function applyOverrides(slots, overrides, context) {
    if (!overrides || overrides.length === 0) {
        return sortSlotsByTime(slots);
    }
    const result = slots.map((s) => ({
        ...s,
        tags: s.tags || [],
        __source: s.__source || 'template',
    }));
    const inserted = new Set();
    for (const override of overrides) {
        const { when, action, item } = override;
        if (!when || !item)
            continue;
        if (when.time) {
            const itemTime = item.time || '12:00';
            if (!(0, time_1.timeInRange)(itemTime, when.time))
                continue;
        }
        if (when.ifTagsAny && when.ifTagsAny.length > 0) {
            const slotHasTag = result.some((s) => (s.tags || []).some((t) => when.ifTagsAny.includes(t)));
            if (!slotHasTag)
                continue;
        }
        if (action === 'replace_or_insert') {
            const [startTime, endTime] = (when.time || '').split('~');
            if (startTime && endTime) {
                const startMin = (0, time_1.timeToMin)(startTime.trim());
                const endMin = (0, time_1.timeToMin)(endTime.trim());
                const idx = result.findIndex((s) => {
                    const sTime = s.slot || s.time || '12:00';
                    const sMin = (0, time_1.timeToMin)(sTime);
                    return sMin >= startMin && sMin <= endMin;
                });
                if (idx >= 0) {
                    result[idx] = { ...item, tags: item.tags || [], __source: 'package' };
                }
                else if (!inserted.has(item.time)) {
                    result.push({ ...item, tags: item.tags || [], __source: 'package' });
                    inserted.add(item.time);
                }
            }
        }
        else if (action === 'insert' && !inserted.has(item.time)) {
            result.push({ ...item, tags: item.tags || [], __source: 'package' });
            inserted.add(item.time);
        }
    }
    return result.sort((a, b) => {
        const aPriority = a.__source === 'package' ? 0 : 1;
        const bPriority = b.__source === 'package' ? 0 : 1;
        if (aPriority !== bPriority)
            return aPriority - bPriority;
        const aTime = a.slot || a.time || '00:00';
        const bTime = b.slot || b.time || '00:00';
        return (0, time_1.timeToMin)(aTime) - (0, time_1.timeToMin)(bTime);
    });
}
function applyDynamicRules(slots, rules, context) {
    if (!rules || rules.length === 0)
        return slots;
    console.debug(`[applyDynamicRules] ${rules.length}개 규칙 적용 (골격만)`);
    return slots;
}
function sortSlotsByTime(slots) {
    return slots.sort((a, b) => {
        const aTime = a.slot || a.time || '00:00';
        const bTime = b.slot || b.time || '00:00';
        return (0, time_1.timeToMin)(aTime) - (0, time_1.timeToMin)(bTime);
    });
}
//# sourceMappingURL=overrides.js.map