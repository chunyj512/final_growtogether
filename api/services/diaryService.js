/**
 * 일기 생성 서비스
 */
const {db} = require('../config/db');
const {callGpt} = require('./openaiService');
const admin = require('firebase-admin');

/**
 * 하루 일기 생성
 */
async function generateDiary(childId, date, selectedTimes, userNote) {
  const recDoc = await db
    .collection('routine_recommendations')
    .doc(`${date}_${childId}`)
    .get();

  if (!recDoc.exists) {
    throw new Error('routine recommendation not found');
  }

  const recData = recDoc.data();
  const items = (recData.items || []).filter((i) =>
    selectedTimes ? selectedTimes.includes(i.time) : true
  );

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

