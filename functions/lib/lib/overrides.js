"use strict";
/**
 * 오버라이드 및 동적 규칙 적용 (Template → Tag Pool 구조)
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.applyOverrides = applyOverrides;
exports.fillFallbacks = fillFallbacks;
const time_js_1 = require("./time.js");
function applyOverrides(slots, overrides) {
    // 이미 사용된 활동 추적 (중복 방지)
    const usedActivities = new Set();
    // 먼저 이미 채워진 활동들을 수집
    for (const slot of slots) {
        if (slot.activity) {
            usedActivities.add(slot.activity);
        }
    }
    for (const ov of overrides) {
        const { when, item, action } = ov;
        // 이미 사용된 활동이면 스킵 (중복 방지)
        if (usedActivities.has(item.activity)) {
            console.debug(`[applyOverrides] 중복 활동 스킵: ${item.activity}`);
            continue;
        }
        // 기존 슬롯에 매칭되는지 확인
        let matched = false;
        for (const slot of slots) {
            const timeOk = when.time ? (0, time_js_1.within)(slot.time, when.time) : true;
            const tagOk = when.ifTagsAny ? when.ifTagsAny.some(t => slot.tags.includes(t)) : true;
            if (timeOk && tagOk) {
                matched = true;
                if (action === 'replace_or_insert') {
                    slot.activity = item.activity;
                    slot.tags = item.tags;
                    slot.tip = item.tip;
                    slot.__source = 'package';
                    usedActivities.add(item.activity);
                }
                else if (action === 'insert') {
                    if (!slot.activity) {
                        slot.activity = item.activity;
                        slot.tags = item.tags;
                        slot.tip = item.tip;
                        slot.__source = 'package';
                        usedActivities.add(item.activity);
                    }
                }
                break; // 한 슬롯에만 적용
            }
        }
        // insert 액션이고 매칭된 슬롯이 없으면 새 슬롯 추가
        if (!matched && action === 'insert' && item.time) {
            slots.push({
                time: item.time,
                tags: item.tags,
                activity: item.activity,
                tip: item.tip,
                __source: 'package',
            });
            usedActivities.add(item.activity);
        }
    }
}
function fillFallbacks(slots, fallbackActivities) {
    let filledCount = 0;
    let emptyCount = 0;
    // 이미 사용된 활동 추적 (중복 방지)
    const usedActivities = new Set();
    // 먼저 이미 채워진 활동들을 수집
    for (const slot of slots) {
        if (slot.activity) {
            usedActivities.add(slot.activity);
        }
    }
    for (const slot of slots) {
        if (slot.activity)
            continue;
        let filled = false;
        // 슬롯의 모든 태그를 순회하며 fallback 찾기
        for (const tag of slot.tags) {
            const list = fallbackActivities[tag];
            if (list && list.length) {
                // 이미 사용되지 않은 활동만 필터링
                const available = list.filter(item => !usedActivities.has(item.activity));
                if (available.length > 0) {
                    const pick = available[Math.floor(Math.random() * available.length)];
                    slot.activity = pick.activity;
                    slot.tip = pick.tip;
                    slot.__source = 'template';
                    usedActivities.add(pick.activity);
                    filled = true;
                    filledCount++;
                    break;
                }
                else {
                    // 사용 가능한 활동이 없으면 전체 목록에서 선택 (중복 허용)
                    const pick = list[Math.floor(Math.random() * list.length)];
                    slot.activity = pick.activity;
                    slot.tip = pick.tip;
                    slot.__source = 'template';
                    filled = true;
                    filledCount++;
                    break;
                }
            }
        }
        // 태그 매칭 실패 시, 기본 fallback 시도
        if (!filled) {
            // 일반적인 태그들로 fallback 시도
            const commonTags = ['play', 'care', 'meal', 'sleep', 'bonding'];
            for (const tag of commonTags) {
                const list = fallbackActivities[tag];
                if (list && list.length) {
                    // 이미 사용되지 않은 활동만 필터링
                    const available = list.filter(item => !usedActivities.has(item.activity));
                    if (available.length > 0) {
                        const pick = available[Math.floor(Math.random() * available.length)];
                        slot.activity = pick.activity;
                        slot.tip = pick.tip;
                        slot.__source = 'template';
                        usedActivities.add(pick.activity);
                        filled = true;
                        filledCount++;
                        break;
                    }
                    else {
                        // 사용 가능한 활동이 없으면 전체 목록에서 선택 (중복 허용)
                        const pick = list[Math.floor(Math.random() * list.length)];
                        slot.activity = pick.activity;
                        slot.tip = pick.tip;
                        slot.__source = 'template';
                        filled = true;
                        filledCount++;
                        break;
                    }
                }
            }
        }
        if (!filled) {
            emptyCount++;
            console.warn(`[fillFallbacks] 활동을 찾을 수 없는 슬롯: time=${slot.time}, tags=${slot.tags.join(',')}`);
        }
    }
    console.debug(`[fillFallbacks] 완료: ${filledCount}개 채움, ${emptyCount}개 빈 슬롯, 사용된 활동: ${usedActivities.size}개`);
}
//# sourceMappingURL=overrides.js.map