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

    if (recDoc.exists) {
      const recData = recDoc.data();
      items = (recData.items || []).filter((i) =>
        selectedTimes ? selectedTimes.includes(i.time) : true
      );
    } else {
      // routine_recommendations가 없으면 빈 배열로 처리
      items = [];
    }
  }

  // 일정과 메모가 모두 없으면 에러
  if (items.length === 0 && !userNote) {
    throw new Error('일정이나 메모 중 하나는 필요합니다.');
  }

  // 프롬프트 생성
  let prompt = '';
  
  // 일정이 있으면 루틴 섹션 추가
  if (items.length > 0) {
    prompt += `[오늘의 루틴]\n${items.map((i) => `${i.time} ${i.activity}${i.tip ? ` - ${i.tip}` : ''}`).join('\n')}\n\n`;
  }
  
  prompt += `[부모의 메모]\n${userNote || '없음'}\n\n위 정보를 바탕으로 아이의 하루를 부모의 시선으로 따뜻하게 기록한 일기를 작성해주세요.

중요한 규칙:
- 절대로 날짜를 포함하지 마세요 (예: "2023년 10월 1일", "오늘은", "10월 1일" 등)
- 절대로 요일을 포함하지 마세요 (예: "월요일", "화요일", "수요일" 등)
- 절대로 제목이나 인사말을 포함하지 마세요
- 일기 본문만 작성하세요. 첫 문장부터 바로 일기 내용이 시작되어야 합니다
- 부모가 직접 쓴 것처럼 자연스럽고 따뜻한 톤으로 작성
- 아이의 성장과 변화, 특별한 순간들을 감성적으로 표현
- 각 활동에서 느낀 감정과 생각을 포함
- 3-4개의 문단으로 구성하여 읽기 쉽게 작성
- 한글로만 작성
`;

  const diary = await callGpt('너는 따뜻한 육아 일기 작가야.', prompt);
  
  // 날짜 제거 후처리 (혹시 모를 경우를 대비)
  let cleanedDiary = diary.trim();
  
  // 날짜 패턴 제거 (예: "2023년 10월 1일", "2023.10.1", "10월 1일", "오늘은 2023년" 등)
  cleanedDiary = cleanedDiary.replace(/^\d{4}년\s*\d{1,2}월\s*\d{1,2}일[,\s]*/g, '');
  cleanedDiary = cleanedDiary.replace(/^\d{4}\.\d{1,2}\.\d{1,2}[,\s]*/g, '');
  cleanedDiary = cleanedDiary.replace(/^\d{1,2}월\s*\d{1,2}일[,\s]*/g, '');
  cleanedDiary = cleanedDiary.replace(/^오늘은\s*\d{4}년[,\s]*/gi, '');
  cleanedDiary = cleanedDiary.replace(/^오늘은[,\s]*/gi, '');
  
  // 요일 제거 (예: "월요일", "화요일", "수요일", "목요일", "금요일", "토요일", "일요일")
  cleanedDiary = cleanedDiary.replace(/^(월|화|수|목|금|토|일)요일[,\s]*/g, '');
  
  // 제목 패턴 제거 (예: "오늘의 일기", "일기" 등으로 시작하는 경우)
  cleanedDiary = cleanedDiary.replace(/^(오늘의\s*일기|일기)[:：\s]*/gi, '');
  
  return {
    preview: cleanedDiary.trim(),
    pointsToUse: 30,
  };
}

module.exports = {
  generateDiary,
};

