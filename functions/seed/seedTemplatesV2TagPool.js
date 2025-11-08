/**
 * Template V2 (Tag Pool 구조) 시드 스크립트
 * 
 * 사용법: node seed/seedTemplatesV2TagPool.js
 * 
 * 0-36개월 전체 연령대 + 3가지 리듬 타입 템플릿 포함
 */

const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

const FALLBACK_DEFAULTS = {
  care: [
    { activity: '옷 갈아입기 도와주기', tip: '계절에 맞는 옷을 고르게 도와주세요.' },
    { activity: '손 씻기 연습', tip: '놀이처럼 비누 거품을 만들어 보세요.' },
  ],
  meal: [
    { activity: '식탁 차리기 돕기', tip: '수저/냅킨을 가져오게 하세요.' },
    { activity: '색깔 찾기', tip: '"빨간 음식 뭐가 있을까?"' },
  ],
  play: [
    { activity: '블록 쌓기', tip: '낮은 탑부터 시작하세요.' },
    { activity: '공 굴리기', tip: '주고받기 규칙을 알려주세요.' },
  ],
  sensory: [
    { activity: '쌀놀이', tip: '다양한 용기로 옮겨 담아보세요.' },
    { activity: '천 질감 탐색', tip: '수건/스카프로 촉감 비교.' },
  ],
  language: [
    { activity: '그림책 읽기', tip: '같은 책을 반복하면 효과적입니다.' },
    { activity: '사물 이름 말하기', tip: '짧은 단어로 또박또박.' },
  ],
  outdoor: [
    { activity: '짧은 산책', tip: '주변 냄새/바람을 언어로 표현.' },
  ],
  bonding: [
    { activity: '포옹하며 아침 인사', tip: '눈맞춤으로 안정감 제공.' },
    { activity: '잠자리 대화', tip: '좋았던 일을 떠올리게 하세요.' },
  ],
  sleep: [
    { activity: '자장가', tip: '조도를 낮추고 반복 멜로디.' },
  ],
  practical_life: [
    { activity: '장난감 정리', tip: '색/종류별로 분류해 보세요.' },
  ],
};

const templates = [
  // =========================
  // 0-3개월 (신생아기)
  // =========================
  {
    id: '0_3m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 0,
    ageMax: 3,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:00', tags: ['care', 'bonding'] },
      { time: '07:00', tags: ['meal'] },
      { time: '08:30', tags: ['sleep'] },
      { time: '10:00', tags: ['bonding'] },
      { time: '12:00', tags: ['meal'] },
      { time: '13:30', tags: ['sleep'] },
      { time: '16:00', tags: ['care', 'bonding'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:00', tags: ['sleep'] },
    ],
    fallbackActivities: {
      care: [{ activity: '기저귀 갈기', tip: '아이의 반응을 살피며 말로 표현해주세요.' }],
      meal: [{ activity: '수유', tip: '수유 전후 아이의 표정과 눈맞춤을 유지하세요.' }],
      sleep: [{ activity: '짧은 낮잠', tip: '조용한 환경에서 30분~1시간 수면을 도와주세요.' }],
      bonding: [{ activity: '부드러운 목소리로 이야기하기', tip: '눈맞춤과 미소로 교감하세요.' }],
    },
  },
  {
    id: '0_3m_balanced_v2',
    schemaVersion: 2,
    ageMin: 0,
    ageMax: 3,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '07:00', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['sleep'] },
      { time: '11:00', tags: ['bonding'] },
      { time: '12:00', tags: ['meal'] },
      { time: '14:00', tags: ['sleep'] },
      { time: '16:00', tags: ['care', 'bonding'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['sleep'] },
    ],
    fallbackActivities: {
      care: [{ activity: '기저귀 갈기', tip: '아이의 반응을 살피며 말로 표현해주세요.' }],
      meal: [{ activity: '수유', tip: '수유 전후 아이의 표정과 눈맞춤을 유지하세요.' }],
      sleep: [{ activity: '짧은 낮잠', tip: '조용한 환경에서 30분~1시간 수면을 도와주세요.' }],
      bonding: [{ activity: '부드러운 목소리로 이야기하기', tip: '눈맞춤과 미소로 교감하세요.' }],
    },
  },
  {
    id: '0_3m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 0,
    ageMax: 3,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['sleep'] },
      { time: '12:00', tags: ['bonding'] },
      { time: '13:00', tags: ['meal'] },
      { time: '15:00', tags: ['sleep'] },
      { time: '17:00', tags: ['care', 'bonding'] },
      { time: '19:00', tags: ['meal'] },
      { time: '20:00', tags: ['sleep'] },
    ],
    fallbackActivities: {
      care: [{ activity: '기저귀 갈기', tip: '아이의 반응을 살피며 말로 표현해주세요.' }],
      meal: [{ activity: '수유', tip: '수유 전후 아이의 표정과 눈맞춤을 유지하세요.' }],
      sleep: [{ activity: '짧은 낮잠', tip: '조용한 환경에서 30분~1시간 수면을 도와주세요.' }],
      bonding: [{ activity: '부드러운 목소리로 이야기하기', tip: '눈맞춤과 미소로 교감하세요.' }],
    },
  },

  // =========================
  // 4-6개월 (감각 발달기)
  // =========================
  {
    id: '4_6m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 4,
    ageMax: 6,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:00', tags: ['meal'] },
      { time: '08:30', tags: ['play', 'sensory'] },
      { time: '10:00', tags: ['sleep'] },
      { time: '12:00', tags: ['meal'] },
      { time: '13:30', tags: ['play'] },
      { time: '15:00', tags: ['sleep'] },
      { time: '17:00', tags: ['meal', 'bonding'] },
      { time: '18:30', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      care: [{ activity: '마사지', tip: '배와 다리를 부드럽게 문질러주세요.' }],
      meal: [{ activity: '모유·분유 수유', tip: '눈을 마주치며 대화하세요.' }],
      play: [{ activity: '손 흔들기 놀이', tip: '리듬감 있게 상호작용을 유도하세요.' }],
      sensory: [{ activity: '천 질감 탐색', tip: '스카프나 수건으로 감각 자극을 주세요.' }],
      bonding: [{ activity: '웃음 유도하기', tip: '아이가 웃으면 즉시 반응해 주세요.' }],
      sleep: [{ activity: '짧은 낮잠', tip: '같은 장소, 같은 소리로 루틴을 유지하세요.' }],
    },
  },
  {
    id: '4_6m_balanced_v2',
    schemaVersion: 2,
    ageMin: 4,
    ageMax: 6,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '07:00', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'sensory'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal'] },
      { time: '14:00', tags: ['play'] },
      { time: '15:30', tags: ['sleep'] },
      { time: '17:30', tags: ['meal', 'bonding'] },
      { time: '19:00', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      care: [{ activity: '마사지', tip: '배와 다리를 부드럽게 문질러주세요.' }],
      meal: [{ activity: '모유·분유 수유', tip: '눈을 마주치며 대화하세요.' }],
      play: [{ activity: '손 흔들기 놀이', tip: '리듬감 있게 상호작용을 유도하세요.' }],
      sensory: [{ activity: '천 질감 탐색', tip: '스카프나 수건으로 감각 자극을 주세요.' }],
      bonding: [{ activity: '웃음 유도하기', tip: '아이가 웃으면 즉시 반응해 주세요.' }],
      sleep: [{ activity: '짧은 낮잠', tip: '같은 장소, 같은 소리로 루틴을 유지하세요.' }],
    },
  },
  {
    id: '4_6m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 4,
    ageMax: 6,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['play', 'sensory'] },
      { time: '11:30', tags: ['sleep'] },
      { time: '13:00', tags: ['meal'] },
      { time: '15:00', tags: ['play'] },
      { time: '16:30', tags: ['sleep'] },
      { time: '18:30', tags: ['meal', 'bonding'] },
      { time: '20:00', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      care: [{ activity: '마사지', tip: '배와 다리를 부드럽게 문질러주세요.' }],
      meal: [{ activity: '모유·분유 수유', tip: '눈을 마주치며 대화하세요.' }],
      play: [{ activity: '손 흔들기 놀이', tip: '리듬감 있게 상호작용을 유도하세요.' }],
      sensory: [{ activity: '천 질감 탐색', tip: '스카프나 수건으로 감각 자극을 주세요.' }],
      bonding: [{ activity: '웃음 유도하기', tip: '아이가 웃으면 즉시 반응해 주세요.' }],
      sleep: [{ activity: '짧은 낮잠', tip: '같은 장소, 같은 소리로 루틴을 유지하세요.' }],
    },
  },

  // =========================
  // 7-9개월 (탐색기)
  // =========================
  {
    id: '7_9m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 7,
    ageMax: 9,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:00', tags: ['meal'] },
      { time: '08:30', tags: ['play', 'sensory'] },
      { time: '10:00', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '13:00', tags: ['play', 'language'] },
      { time: '14:30', tags: ['sleep'] },
      { time: '17:00', tags: ['meal'] },
      { time: '18:30', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      play: [{ activity: '딸랑이 흔들기', tip: '청각 자극으로 손-눈 협응을 유도하세요.' }],
      language: [{ activity: '옹알이 따라하기', tip: '아이가 내는 소리를 그대로 반복하세요.' }],
      sensory: [{ activity: '촉감 놀이', tip: '부드러운 천, 단단한 장난감 등 비교 탐색.' }],
      meal: [{ activity: '초기 이유식', tip: '한 번에 한 가지 식재료로 시작하세요.' }],
      bonding: [{ activity: '함께 웃기', tip: '얼굴 표정을 따라하도록 유도하세요.' }],
      sleep: [{ activity: '낮잠 유도', tip: '등을 가볍게 두드리며 안심시켜주세요.' }],
      care: [{ activity: '옷 갈아입기', tip: '팔·다리 움직임을 기다리며 천천히 진행하세요.' }],
    },
  },
  {
    id: '7_9m_balanced_v2',
    schemaVersion: 2,
    ageMin: 7,
    ageMax: 9,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '07:00', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'sensory'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '13:30', tags: ['play', 'language'] },
      { time: '15:00', tags: ['sleep'] },
      { time: '17:30', tags: ['meal'] },
      { time: '19:00', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      play: [{ activity: '딸랑이 흔들기', tip: '청각 자극으로 손-눈 협응을 유도하세요.' }],
      language: [{ activity: '옹알이 따라하기', tip: '아이가 내는 소리를 그대로 반복하세요.' }],
      sensory: [{ activity: '촉감 놀이', tip: '부드러운 천, 단단한 장난감 등 비교 탐색.' }],
      meal: [{ activity: '초기 이유식', tip: '한 번에 한 가지 식재료로 시작하세요.' }],
      bonding: [{ activity: '함께 웃기', tip: '얼굴 표정을 따라하도록 유도하세요.' }],
      sleep: [{ activity: '낮잠 유도', tip: '등을 가볍게 두드리며 안심시켜주세요.' }],
      care: [{ activity: '옷 갈아입기', tip: '팔·다리 움직임을 기다리며 천천히 진행하세요.' }],
    },
  },
  {
    id: '7_9m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 7,
    ageMax: 9,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['play', 'sensory'] },
      { time: '11:30', tags: ['sleep'] },
      { time: '13:00', tags: ['meal', 'bonding'] },
      { time: '14:30', tags: ['play', 'language'] },
      { time: '16:00', tags: ['sleep'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      play: [{ activity: '딸랑이 흔들기', tip: '청각 자극으로 손-눈 협응을 유도하세요.' }],
      language: [{ activity: '옹알이 따라하기', tip: '아이가 내는 소리를 그대로 반복하세요.' }],
      sensory: [{ activity: '촉감 놀이', tip: '부드러운 천, 단단한 장난감 등 비교 탐색.' }],
      meal: [{ activity: '초기 이유식', tip: '한 번에 한 가지 식재료로 시작하세요.' }],
      bonding: [{ activity: '함께 웃기', tip: '얼굴 표정을 따라하도록 유도하세요.' }],
      sleep: [{ activity: '낮잠 유도', tip: '등을 가볍게 두드리며 안심시켜주세요.' }],
      care: [{ activity: '옷 갈아입기', tip: '팔·다리 움직임을 기다리며 천천히 진행하세요.' }],
    },
  },

  // =========================
  // 10-12개월 (기기기)
  // =========================
  {
    id: '10_12m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 10,
    ageMax: 12,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'sensory'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'practical_life'] },
      { time: '13:30', tags: ['outdoor', 'play'] },
      { time: '15:00', tags: ['language', 'bonding'] },
      { time: '18:00', tags: ['meal', 'bonding'] },
      { time: '19:30', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: {
      play: [{ activity: '기기 놀이', tip: '장난감 쪽으로 스스로 움직이게 하세요.' }],
      language: [{ activity: '손짓 언어', tip: '"안녕~" "잘했어!" 손동작과 함께 말하세요.' }],
      meal: [{ activity: '자기 손으로 먹기', tip: '조각 크기의 음식으로 연습시켜요.' }],
      outdoor: [{ activity: '유모차 산책', tip: '소리·풍경을 언어로 설명하세요.' }],
      bonding: [{ activity: '책 읽기 시간', tip: '그림을 짚으며 단어를 말하세요.' }],
      sleep: [{ activity: '취침 전 포옹', tip: '잠자리에서 10초 포옹으로 안정감을 주세요.' }],
      care: [{ activity: '세수 돕기', tip: '물 감촉을 느끼며 스스로 시도하게 하세요.' }],
      practical_life: [{ activity: '수저 건네기', tip: '식사 전 수저를 직접 들게 하세요.' }],
    },
  },
  {
    id: '10_12m_balanced_v2',
    schemaVersion: 2,
    ageMin: 10,
    ageMax: 12,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '07:00', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'sensory'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'practical_life'] },
      { time: '13:30', tags: ['outdoor', 'play'] },
      { time: '15:00', tags: ['language', 'bonding'] },
      { time: '18:00', tags: ['meal', 'bonding'] },
      { time: '19:30', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: {
      play: [{ activity: '기기 놀이', tip: '장난감 쪽으로 스스로 움직이게 하세요.' }],
      language: [{ activity: '손짓 언어', tip: '"안녕~" "잘했어!" 손동작과 함께 말하세요.' }],
      meal: [{ activity: '자기 손으로 먹기', tip: '조각 크기의 음식으로 연습시켜요.' }],
      outdoor: [{ activity: '유모차 산책', tip: '소리·풍경을 언어로 설명하세요.' }],
      bonding: [{ activity: '책 읽기 시간', tip: '그림을 짚으며 단어를 말하세요.' }],
      sleep: [{ activity: '취침 전 포옹', tip: '잠자리에서 10초 포옹으로 안정감을 주세요.' }],
      care: [{ activity: '세수 돕기', tip: '물 감촉을 느끼며 스스로 시도하게 하세요.' }],
      practical_life: [{ activity: '수저 건네기', tip: '식사 전 수저를 직접 들게 하세요.' }],
    },
  },
  {
    id: '10_12m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 10,
    ageMax: 12,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['play', 'sensory'] },
      { time: '11:30', tags: ['sleep'] },
      { time: '13:00', tags: ['meal', 'practical_life'] },
      { time: '14:30', tags: ['outdoor', 'play'] },
      { time: '16:00', tags: ['language', 'bonding'] },
      { time: '19:00', tags: ['meal', 'bonding'] },
      { time: '20:00', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: {
      play: [{ activity: '기기 놀이', tip: '장난감 쪽으로 스스로 움직이게 하세요.' }],
      language: [{ activity: '손짓 언어', tip: '"안녕~" "잘했어!" 손동작과 함께 말하세요.' }],
      meal: [{ activity: '자기 손으로 먹기', tip: '조각 크기의 음식으로 연습시켜요.' }],
      outdoor: [{ activity: '유모차 산책', tip: '소리·풍경을 언어로 설명하세요.' }],
      bonding: [{ activity: '책 읽기 시간', tip: '그림을 짚으며 단어를 말하세요.' }],
      sleep: [{ activity: '취침 전 포옹', tip: '잠자리에서 10초 포옹으로 안정감을 주세요.' }],
      care: [{ activity: '세수 돕기', tip: '물 감촉을 느끼며 스스로 시도하게 하세요.' }],
      practical_life: [{ activity: '수저 건네기', tip: '식사 전 수저를 직접 들게 하세요.' }],
    },
  },

  // =========================
  // 12-18개월 (걷기·자립기)
  // =========================
  {
    id: '12_18m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 12,
    ageMax: 18,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'sensory'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '13:30', tags: ['outdoor', 'care'] },
      { time: '15:00', tags: ['language', 'bonding'] },
      { time: '16:30', tags: ['play'] },
      { time: '18:00', tags: ['meal', 'bonding'] },
      { time: '19:30', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: FALLBACK_DEFAULTS,
  },
  {
    id: '12_18m_balanced_v2',
    schemaVersion: 2,
    ageMin: 12,
    ageMax: 18,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'sensory'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '13:30', tags: ['outdoor', 'care'] },
      { time: '15:00', tags: ['language', 'bonding'] },
      { time: '16:30', tags: ['play'] },
      { time: '18:00', tags: ['meal', 'bonding'] },
      { time: '19:30', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: FALLBACK_DEFAULTS,
  },
  {
    id: '12_18m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 12,
    ageMax: 18,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['play', 'sensory'] },
      { time: '11:30', tags: ['sleep'] },
      { time: '13:00', tags: ['meal', 'bonding'] },
      { time: '14:30', tags: ['outdoor', 'care'] },
      { time: '16:00', tags: ['language', 'bonding'] },
      { time: '17:30', tags: ['play'] },
      { time: '19:00', tags: ['meal', 'bonding'] },
      { time: '20:00', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: FALLBACK_DEFAULTS,
  },

  // =========================
  // 19-24개월 (언어 폭발기)
  // =========================
  {
    id: '19_24m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 19,
    ageMax: 24,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'language'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '13:30', tags: ['outdoor', 'sensory'] },
      { time: '15:00', tags: ['language', 'play'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: {
      language: [
        { activity: '단어 따라 말하기', tip: '짧고 분명하게 발음하세요.' },
        { activity: '노래 부르기', tip: '단순한 가사 반복으로 언어 리듬을 강화합니다.' },
      ],
      play: [{ activity: '역할놀이 시작', tip: '인형에게 밥 먹이기 등 간단한 역할놀이를 유도하세요.' }],
      outdoor: [{ activity: '잔디밭 뛰기', tip: '균형 감각과 체력을 함께 길러요.' }],
      meal: [{ activity: '식사 대화', tip: '음식 이름과 색을 묘사하세요.' }],
      bonding: [{ activity: '칭찬 시간', tip: '"오늘 ○○ 잘했네~"라고 구체적으로 말해 주세요.' }],
      sleep: [{ activity: '하루 정리', tip: '오늘 한 일을 간단히 말하며 안정을 유도.' }],
      care: [{ activity: '손 씻기 독립', tip: '비누를 스스로 짜게 하세요.' }],
      sensory: [{ activity: '촉감 놀이', tip: '부드러운 천, 단단한 장난감 등 비교 탐색.' }],
    },
  },
  {
    id: '19_24m_balanced_v2',
    schemaVersion: 2,
    ageMin: 19,
    ageMax: 24,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '07:00', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'language'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '14:00', tags: ['outdoor', 'sensory'] },
      { time: '15:30', tags: ['language', 'play'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: {
      language: [
        { activity: '단어 따라 말하기', tip: '짧고 분명하게 발음하세요.' },
        { activity: '노래 부르기', tip: '단순한 가사 반복으로 언어 리듬을 강화합니다.' },
      ],
      play: [{ activity: '역할놀이 시작', tip: '인형에게 밥 먹이기 등 간단한 역할놀이를 유도하세요.' }],
      outdoor: [{ activity: '잔디밭 뛰기', tip: '균형 감각과 체력을 함께 길러요.' }],
      meal: [{ activity: '식사 대화', tip: '음식 이름과 색을 묘사하세요.' }],
      bonding: [{ activity: '칭찬 시간', tip: '"오늘 ○○ 잘했네~"라고 구체적으로 말해 주세요.' }],
      sleep: [{ activity: '하루 정리', tip: '오늘 한 일을 간단히 말하며 안정을 유도.' }],
      care: [{ activity: '손 씻기 독립', tip: '비누를 스스로 짜게 하세요.' }],
      sensory: [{ activity: '촉감 놀이', tip: '부드러운 천, 단단한 장난감 등 비교 탐색.' }],
    },
  },
  {
    id: '19_24m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 19,
    ageMax: 24,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['play', 'language'] },
      { time: '11:30', tags: ['sleep'] },
      { time: '13:00', tags: ['meal', 'bonding'] },
      { time: '15:00', tags: ['outdoor', 'sensory'] },
      { time: '16:30', tags: ['language', 'play'] },
      { time: '19:00', tags: ['meal'] },
      { time: '20:00', tags: ['care', 'sleep', 'bonding'] },
    ],
    fallbackActivities: {
      language: [
        { activity: '단어 따라 말하기', tip: '짧고 분명하게 발음하세요.' },
        { activity: '노래 부르기', tip: '단순한 가사 반복으로 언어 리듬을 강화합니다.' },
      ],
      play: [{ activity: '역할놀이 시작', tip: '인형에게 밥 먹이기 등 간단한 역할놀이를 유도하세요.' }],
      outdoor: [{ activity: '잔디밭 뛰기', tip: '균형 감각과 체력을 함께 길러요.' }],
      meal: [{ activity: '식사 대화', tip: '음식 이름과 색을 묘사하세요.' }],
      bonding: [{ activity: '칭찬 시간', tip: '"오늘 ○○ 잘했네~"라고 구체적으로 말해 주세요.' }],
      sleep: [{ activity: '하루 정리', tip: '오늘 한 일을 간단히 말하며 안정을 유도.' }],
      care: [{ activity: '손 씻기 독립', tip: '비누를 스스로 짜게 하세요.' }],
      sensory: [{ activity: '촉감 놀이', tip: '부드러운 천, 단단한 장난감 등 비교 탐색.' }],
    },
  },

  // =========================
  // 25-30개월 (자기표현기)
  // =========================
  {
    id: '25_30m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 25,
    ageMax: 30,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'language'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '13:30', tags: ['outdoor', 'play'] },
      { time: '15:00', tags: ['practical_life', 'bonding'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      practical_life: [{ activity: '정리 습관', tip: '놀이 후 장난감을 제자리에 두는 습관을 만들어주세요.' }],
      language: [{ activity: '문장 따라 말하기', tip: '두 단어 이상 문장을 시도해요.' }],
      play: [{ activity: '블록 탑 높이기', tip: '도전 후 칭찬으로 자신감을 키워요.' }],
      outdoor: [{ activity: '걷기·달리기 번갈아', tip: '달리기 후 숨 고르기 훈련도 함께 해요.' }],
      bonding: [{ activity: '감정 이름 말하기', tip: '"기분이 좋아요" 같이 말로 표현하게 유도하세요.' }],
      meal: [{ activity: '숟가락 사용', tip: '손가락 그립을 교정하세요.' }],
      care: [{ activity: '양치 연습', tip: '칫솔질 동작을 함께 하며 따라 하게 해요.' }],
    },
  },
  {
    id: '25_30m_balanced_v2',
    schemaVersion: 2,
    ageMin: 25,
    ageMax: 30,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '07:00', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['play', 'language'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '14:00', tags: ['outdoor', 'play'] },
      { time: '15:30', tags: ['practical_life', 'bonding'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      practical_life: [{ activity: '정리 습관', tip: '놀이 후 장난감을 제자리에 두는 습관을 만들어주세요.' }],
      language: [{ activity: '문장 따라 말하기', tip: '두 단어 이상 문장을 시도해요.' }],
      play: [{ activity: '블록 탑 높이기', tip: '도전 후 칭찬으로 자신감을 키워요.' }],
      outdoor: [{ activity: '걷기·달리기 번갈아', tip: '달리기 후 숨 고르기 훈련도 함께 해요.' }],
      bonding: [{ activity: '감정 이름 말하기', tip: '"기분이 좋아요" 같이 말로 표현하게 유도하세요.' }],
      meal: [{ activity: '숟가락 사용', tip: '손가락 그립을 교정하세요.' }],
      care: [{ activity: '양치 연습', tip: '칫솔질 동작을 함께 하며 따라 하게 해요.' }],
    },
  },
  {
    id: '25_30m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 25,
    ageMax: 30,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['play', 'language'] },
      { time: '11:30', tags: ['sleep'] },
      { time: '13:00', tags: ['meal', 'bonding'] },
      { time: '15:00', tags: ['outdoor', 'play'] },
      { time: '16:30', tags: ['practical_life', 'bonding'] },
      { time: '19:00', tags: ['meal'] },
      { time: '20:00', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      practical_life: [{ activity: '정리 습관', tip: '놀이 후 장난감을 제자리에 두는 습관을 만들어주세요.' }],
      language: [{ activity: '문장 따라 말하기', tip: '두 단어 이상 문장을 시도해요.' }],
      play: [{ activity: '블록 탑 높이기', tip: '도전 후 칭찬으로 자신감을 키워요.' }],
      outdoor: [{ activity: '걷기·달리기 번갈아', tip: '달리기 후 숨 고르기 훈련도 함께 해요.' }],
      bonding: [{ activity: '감정 이름 말하기', tip: '"기분이 좋아요" 같이 말로 표현하게 유도하세요.' }],
      meal: [{ activity: '숟가락 사용', tip: '손가락 그립을 교정하세요.' }],
      care: [{ activity: '양치 연습', tip: '칫솔질 동작을 함께 하며 따라 하게 해요.' }],
    },
  },

  // =========================
  // 31-36개월 (사회성·규칙 학습기)
  // =========================
  {
    id: '31_36m_active_morning_v2',
    schemaVersion: 2,
    ageMin: 31,
    ageMax: 36,
    rhythmType: 'active_morning',
    timeBlocks: [
      { time: '06:30', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['language', 'play'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '13:30', tags: ['outdoor', 'practical_life'] },
      { time: '15:00', tags: ['language', 'bonding'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      language: [
        { activity: '이야기 나누기', tip: '순서를 지켜 대화하는 연습을 합니다.' },
        { activity: '동화 완성하기', tip: '"그 다음엔 어떻게 됐을까?" 질문을 던지세요.' },
      ],
      play: [{ activity: '협동 놀이', tip: '순서를 기다리고 함께 하는 법을 배워요.' }],
      outdoor: [{ activity: '친구와 놀기', tip: '타인을 배려하는 행동을 칭찬하세요.' }],
      bonding: [{ activity: '감정 표현', tip: '화·기쁨 등 감정을 단어로 표현해요.' }],
      practical_life: [{ activity: '옷 정리', tip: '아침에 스스로 옷을 꺼내보게 하세요.' }],
      meal: [{ activity: '식사 예절 익히기', tip: '"고마워요", "잘 먹었습니다"를 연습하세요.' }],
      care: [{ activity: '화장실 훈련', tip: '배변 신호를 느낄 때 즉시 안내하세요.' }],
      sleep: [{ activity: '자기 전 이야기', tip: '오늘 하루의 좋은 일을 나누며 마무리하세요.' }],
    },
  },
  {
    id: '31_36m_balanced_v2',
    schemaVersion: 2,
    ageMin: 31,
    ageMax: 36,
    rhythmType: 'balanced',
    timeBlocks: [
      { time: '07:00', tags: ['care', 'bonding'] },
      { time: '07:30', tags: ['meal'] },
      { time: '09:00', tags: ['language', 'play'] },
      { time: '10:30', tags: ['sleep'] },
      { time: '12:00', tags: ['meal', 'bonding'] },
      { time: '14:00', tags: ['outdoor', 'practical_life'] },
      { time: '15:30', tags: ['language', 'bonding'] },
      { time: '18:00', tags: ['meal'] },
      { time: '19:30', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      language: [
        { activity: '이야기 나누기', tip: '순서를 지켜 대화하는 연습을 합니다.' },
        { activity: '동화 완성하기', tip: '"그 다음엔 어떻게 됐을까?" 질문을 던지세요.' },
      ],
      play: [{ activity: '협동 놀이', tip: '순서를 기다리고 함께 하는 법을 배워요.' }],
      outdoor: [{ activity: '친구와 놀기', tip: '타인을 배려하는 행동을 칭찬하세요.' }],
      bonding: [{ activity: '감정 표현', tip: '화·기쁨 등 감정을 단어로 표현해요.' }],
      practical_life: [{ activity: '옷 정리', tip: '아침에 스스로 옷을 꺼내보게 하세요.' }],
      meal: [{ activity: '식사 예절 익히기', tip: '"고마워요", "잘 먹었습니다"를 연습하세요.' }],
      care: [{ activity: '화장실 훈련', tip: '배변 신호를 느낄 때 즉시 안내하세요.' }],
      sleep: [{ activity: '자기 전 이야기', tip: '오늘 하루의 좋은 일을 나누며 마무리하세요.' }],
    },
  },
  {
    id: '31_36m_evening_gentle_v2',
    schemaVersion: 2,
    ageMin: 31,
    ageMax: 36,
    rhythmType: 'evening_gentle',
    timeBlocks: [
      { time: '08:00', tags: ['care', 'bonding'] },
      { time: '08:30', tags: ['meal'] },
      { time: '10:00', tags: ['language', 'play'] },
      { time: '11:30', tags: ['sleep'] },
      { time: '13:00', tags: ['meal', 'bonding'] },
      { time: '15:00', tags: ['outdoor', 'practical_life'] },
      { time: '16:30', tags: ['language', 'bonding'] },
      { time: '19:00', tags: ['meal'] },
      { time: '20:00', tags: ['care', 'sleep'] },
    ],
    fallbackActivities: {
      language: [
        { activity: '이야기 나누기', tip: '순서를 지켜 대화하는 연습을 합니다.' },
        { activity: '동화 완성하기', tip: '"그 다음엔 어떻게 됐을까?" 질문을 던지세요.' },
      ],
      play: [{ activity: '협동 놀이', tip: '순서를 기다리고 함께 하는 법을 배워요.' }],
      outdoor: [{ activity: '친구와 놀기', tip: '타인을 배려하는 행동을 칭찬하세요.' }],
      bonding: [{ activity: '감정 표현', tip: '화·기쁨 등 감정을 단어로 표현해요.' }],
      practical_life: [{ activity: '옷 정리', tip: '아침에 스스로 옷을 꺼내보게 하세요.' }],
      meal: [{ activity: '식사 예절 익히기', tip: '"고마워요", "잘 먹었습니다"를 연습하세요.' }],
      care: [{ activity: '화장실 훈련', tip: '배변 신호를 느낄 때 즉시 안내하세요.' }],
      sleep: [{ activity: '자기 전 이야기', tip: '오늘 하루의 좋은 일을 나누며 마무리하세요.' }],
    },
  },
];

async function seed() {
  console.log('🌱 Template V2 (Tag Pool 구조) 시드 시작...\n');
  console.log(`📋 총 ${templates.length}개 템플릿 준비됨\n`);

  for (const template of templates) {
    await db.collection('routine_templates_v2').doc(template.id).set(template, { merge: true });
    console.log(`✅ seeded ${template.id}`);
  }

  console.log(`\n🎉 시드 완료! (${templates.length}개 템플릿)`);
  process.exit(0);
}

seed().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});
