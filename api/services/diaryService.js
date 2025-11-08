/**
 * 일기 생성 서비스
 */
const {db} = require('../config/db');
const {callGpt} = require('./openaiService');
const admin = require('firebase-admin');

/**
 * 하루 일기 생성
 */
async function generateDiary(childId, date, selectedTimes, userNote, activities) {
  let items = [];

  // 일정 데이터가 직접 전달된 경우 사용
  if (activities && Array.isArray(activities) && activities.length > 0) {
    items = activities.map((activity) => ({
      time: activity.time || '',
      activity: activity.title || activity.activity || '',
      tip: activity.description || activity.tip || '',
    }));

    // 선택된 시간이 있으면 필터링
    if (selectedTimes && selectedTimes.length > 0) {
      items = items.filter((i) => selectedTimes.includes(i.time));
    }
  } else {
    // 기존 방식: routine_recommendations에서 가져오기
    const recDoc = await db
      .collection('routine_recommendations')
      .doc(`${date}_${childId}`)
      .get();

    if (!recDoc.exists) {
      throw new Error('routine recommendation not found');
    }

    const recData = recDoc.data();
    items = (recData.items || []).filter((i) =>
      selectedTimes ? selectedTimes.includes(i.time) : true
    );
  }

  if (items.length === 0) {
    throw new Error('선택된 활동이 없습니다.');
  }

  const prompt = `
[루틴 요약]
${items.map((i) => `${i.time} ${i.activity} (${i.tip || ''})`).join('\n')}
[부모 메모]
${userNote || '없음'}
아이의 하루를 부모 시점의 짧은 일기로 써줘. 따뜻하게, 한글로.
`;

  const diary = await callGpt('너는 따뜻한 육아 일기 작가야.', prompt);
  
  return {
    preview: diary,
    pointsToUse: 50,
  };
}

module.exports = {
  generateDiary,
};

