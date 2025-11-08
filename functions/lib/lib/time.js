"use strict";
/**
 * 시간 관련 유틸리티 함수들
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.timeToMin = timeToMin;
exports.minToTime = minToTime;
exports.timeInRange = timeInRange;
exports.timeToZone = timeToZone;
exports.toMinutes = toMinutes;
exports.within = within;
/**
 * 시간 문자열(HH:mm)을 분 단위로 변환
 */
function timeToMin(timeStr) {
    const [hour, min] = timeStr.split(':').map(Number);
    return (hour || 0) * 60 + (min || 0);
}
/**
 * 분 단위 숫자를 시간 문자열(HH:mm)로 변환
 */
function minToTime(minutes) {
    const hour = Math.floor(minutes / 60);
    const min = minutes % 60;
    return `${String(hour).padStart(2, '0')}:${String(min).padStart(2, '0')}`;
}
/**
 * 시간이 주어진 범위 내에 있는지 확인
 */
function timeInRange(time, range) {
    const [start, end] = range.split('~').map(s => s.trim());
    if (!start || !end)
        return false;
    const timeMin = timeToMin(time);
    const startMin = timeToMin(start);
    const endMin = timeToMin(end);
    return timeMin >= startMin && timeMin <= endMin;
}
/**
 * 시간을 시간대(zone)로 변환
 */
function timeToZone(time) {
    const hour = parseInt(time.split(':')[0]);
    if (hour >= 6 && hour < 12)
        return 'morning';
    if (hour >= 12 && hour < 18)
        return 'afternoon';
    return 'evening';
}
// Template → Tag Pool 구조용 새로운 함수들
function toMinutes(t) {
    const [h, m] = t.split(':').map(Number);
    return h * 60 + m;
}
function within(time, range) {
    const [start, end] = range.split('~');
    const x = toMinutes(time);
    const s = toMinutes(start);
    const e = toMinutes(end);
    return x >= s && x <= e;
}
//# sourceMappingURL=time.js.map