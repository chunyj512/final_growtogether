"use strict";
/**
 * 랜덤 변주 및 다양성 보장 유틸리티
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.randomizeTime = randomizeTime;
exports.chooseVariantByTag = chooseVariantByTag;
exports.ensureDiversity = ensureDiversity;
const time_1 = require("./time");
const VARIANTS = {
    play: ['감각 놀이', '도형 맞추기', '음악 흔들기', '블록 쌓기', '퍼즐 맞추기'],
    practical_life: ['컵 따르기', '쌀 옮기기', '장난감 정리', '옷 접기 도움'],
    language: ['책 읽기', '그림 이야기하기', '사물 이름 맞추기', '동요 부르기'],
    outdoor: ['동네 산책', '놀이터 짧은 방문', '마당 관찰', '바깥 공기 쐬기'],
    bonding: ['하루 이야기 나누기', '포옹 20초', '사진 함께 보기', '눈 맞춤 인사'],
    sleep: ['낮잠 준비', '조용한 시간', '조명 낮추기', '편안한 자세'],
    meal: ['아침 식사', '점심 식사', '간식 정리 도움', '함께 식사 준비'],
};
function randomizeTime(time, variance = 15) {
    const minutes = (0, time_1.timeToMin)(time);
    const varianceMinutes = Math.floor(Math.random() * (variance * 2 + 1)) - variance;
    const newMinutes = Math.max(0, Math.min(1439, minutes + varianceMinutes));
    return (0, time_1.minToTime)(newMinutes);
}
function chooseVariantByTag(originalActivity, tags) {
    if (!tags || tags.length === 0)
        return originalActivity;
    for (const tag of tags) {
        if (VARIANTS[tag] && VARIANTS[tag].length > 0) {
            const variants = VARIANTS[tag];
            const randomVariant = variants[Math.floor(Math.random() * variants.length)];
            if (originalActivity.includes('놀이') || originalActivity.includes('활동')) {
                return randomVariant;
            }
            return `${originalActivity} (${randomVariant})`;
        }
    }
    return originalActivity;
}
function ensureDiversity(slots) {
    const result = [];
    let consecutiveTagCount = 0;
    let lastTag = null;
    for (const slot of slots) {
        const tags = slot.tags || [];
        const primaryTag = tags[0] || 'other';
        if (primaryTag === lastTag) {
            consecutiveTagCount++;
            if (consecutiveTagCount >= 2) {
                const insertTag = Math.random() > 0.5 ? 'bonding' : 'language';
                const insertTime = slot.time || slot.slot || '12:00';
                const insertMinutes = (0, time_1.timeToMin)(insertTime) - 30;
                if (insertMinutes >= 0) {
                    result.push({
                        time: (0, time_1.minToTime)(insertMinutes),
                        activity: insertTag === 'bonding' ? '하루 이야기 나누기' : '책 읽기',
                        tags: [insertTag],
                        weight: 1.0,
                    });
                }
                consecutiveTagCount = 0;
            }
        }
        else {
            consecutiveTagCount = 0;
        }
        lastTag = primaryTag;
        result.push(slot);
    }
    return result;
}
//# sourceMappingURL=randomize.js.map