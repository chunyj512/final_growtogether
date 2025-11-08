/**
 * 시간 관련 유틸리티 함수들
 */

/**
 * 시간 문자열을 분 단위로 변환
 */
function timeToMinutes(timeStr) {
  const [hour, min] = timeStr.split(':').map(Number);
  return (hour || 0) * 60 + (min || 0);
}

/**
 * 시간대 구분 (morning/afternoon/evening)
 */
function getTimePeriod(hour) {
  if (hour >= 6 && hour < 12) return 'morning';
  if (hour >= 12 && hour < 18) return 'afternoon';
  return 'evening';
}

/**
 * 슬롯을 시간순으로 정렬
 */
function sortSlotsByTime(slots) {
  return slots.sort((a, b) => {
    const aTime = a.slot || a.time || '00:00';
    const bTime = b.slot || b.time || '00:00';
    return timeToMinutes(aTime) - timeToMinutes(bTime);
  });
}

module.exports = {
  timeToMinutes,
  getTimePeriod,
  sortSlotsByTime,
};

