// 템플릿 추가 예시 코드
// functions/seedTemplatesV2.js에 추가하거나 새 파일로 만들어서 사용하세요

const templatesToAdd = [
  // 예시: 4-6개월 템플릿들
  {
    id: '4_6m_active_morning',
    data: {
      ageMin: 4,
      ageMax: 6,
      rhythmType: 'active_morning',
      baseRoutine: [
        {slot: '06:30', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
        {slot: '07:00', activity: '수유', tags: ['meal']},
        {slot: '08:00', activity: '감각 놀이', tags: ['play', 'sensory']},
        {slot: '09:00', activity: '낮잠 1', tags: ['sleep']},
        {slot: '11:00', activity: '수유', tags: ['meal']},
        {slot: '12:00', activity: '이유식 시작', tags: ['meal']},
        {slot: '13:00', activity: '낮잠 2', tags: ['sleep']},
        {slot: '15:00', activity: '수유', tags: ['meal']},
        {slot: '16:00', activity: '책 읽기', tags: ['language', 'bonding']},
        {slot: '18:00', activity: '수유', tags: ['meal']},
        {slot: '19:00', activity: '목욕', tags: ['care']},
        {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
      ],
    },
  },
  {
    id: '4_6m_balanced',
    data: {
      ageMin: 4,
      ageMax: 6,
      rhythmType: 'balanced',
      baseRoutine: [
        {slot: '07:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
        {slot: '07:30', activity: '수유', tags: ['meal']},
        {slot: '09:00', activity: '감각 놀이', tags: ['play', 'sensory']},
        {slot: '10:00', activity: '낮잠 1', tags: ['sleep']},
        {slot: '12:00', activity: '수유 및 이유식', tags: ['meal']},
        {slot: '13:30', activity: '낮잠 2', tags: ['sleep']},
        {slot: '15:30', activity: '수유', tags: ['meal']},
        {slot: '16:00', activity: '책 읽기', tags: ['language', 'bonding']},
        {slot: '18:30', activity: '수유', tags: ['meal']},
        {slot: '19:30', activity: '목욕', tags: ['care']},
        {slot: '20:00', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
      ],
    },
  },
  {
    id: '4_6m_evening_gentle',
    data: {
      ageMin: 4,
      ageMax: 6,
      rhythmType: 'evening_gentle',
      baseRoutine: [
        {slot: '08:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
        {slot: '08:30', activity: '수유', tags: ['meal']},
        {slot: '10:00', activity: '조용한 놀이', tags: ['play']},
        {slot: '11:00', activity: '낮잠 1', tags: ['sleep']},
        {slot: '13:00', activity: '수유 및 이유식', tags: ['meal']},
        {slot: '14:30', activity: '낮잠 2', tags: ['sleep']},
        {slot: '16:30', activity: '수유', tags: ['meal']},
        {slot: '17:00', activity: '책 읽기', tags: ['language', 'bonding']},
        {slot: '19:00', activity: '수유', tags: ['meal']},
        {slot: '19:30', activity: '목욕', tags: ['care']},
        {slot: '20:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
      ],
    },
  },

  // 예시: 19-24개월 템플릿들
  {
    id: '19_24m_active_morning',
    data: {
      ageMin: 19,
      ageMax: 24,
      rhythmType: 'active_morning',
      baseRoutine: [
        {slot: '06:30', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
        {slot: '07:00', activity: '아침 식사', tags: ['meal']},
        {slot: '08:00', activity: '활발한 놀이', tags: ['play', 'sensory']},
        {slot: '10:00', activity: '간식', tags: ['meal']},
        {slot: '12:00', activity: '점심', tags: ['meal']},
        {slot: '13:00', activity: '낮잠', tags: ['sleep']},
        {slot: '15:00', activity: '산책', tags: ['outdoor']},
        {slot: '16:00', activity: '책 읽기', tags: ['language', 'bonding']},
        {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
        {slot: '19:00', activity: '목욕', tags: ['care']},
        {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
      ],
    },
  },
  {
    id: '19_24m_balanced',
    data: {
      ageMin: 19,
      ageMax: 24,
      rhythmType: 'balanced',
      baseRoutine: [
        {slot: '07:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
        {slot: '08:00', activity: '아침 식사', tags: ['meal']},
        {slot: '09:30', activity: '놀이', tags: ['play', 'sensory']},
        {slot: '10:30', activity: '간식', tags: ['meal']},
        {slot: '12:00', activity: '점심', tags: ['meal']},
        {slot: '13:00', activity: '낮잠', tags: ['sleep']},
        {slot: '15:00', activity: '책 읽기', tags: ['language', 'bonding']},
        {slot: '16:00', activity: '산책', tags: ['outdoor']},
        {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
        {slot: '19:00', activity: '목욕', tags: ['care']},
        {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
      ],
    },
  },
  {
    id: '19_24m_evening_gentle',
    data: {
      ageMin: 19,
      ageMax: 24,
      rhythmType: 'evening_gentle',
      baseRoutine: [
        {slot: '08:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
        {slot: '08:30', activity: '아침 식사', tags: ['meal']},
        {slot: '10:00', activity: '조용한 놀이', tags: ['play']},
        {slot: '11:00', activity: '간식', tags: ['meal']},
        {slot: '12:30', activity: '점심', tags: ['meal']},
        {slot: '13:30', activity: '낮잠', tags: ['sleep']},
        {slot: '15:00', activity: '책 읽기', tags: ['language', 'bonding']},
        {slot: '16:00', activity: '실내 놀이', tags: ['play']},
        {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
        {slot: '19:00', activity: '목욕', tags: ['care']},
        {slot: '20:00', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
      ],
    },
  },
];

// 사용법:
// 1. seedTemplatesV2.js의 templates 배열에 위 배열을 추가하거나
// 2. 별도 파일로 만들어서 실행

module.exports = { templatesToAdd };

