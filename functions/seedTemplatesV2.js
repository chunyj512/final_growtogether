const admin = require('firebase-admin');

admin.initializeApp({
  projectId: 'growtogether-32133',
});

const db = admin.firestore();

async function seedTemplatesV2() {
  console.log('🌱 V2 템플릿 (rhythmType 포함) 생성 시작...\n');

  const templates = [
    // =========================
    // 0–3개월 (신생아)
    // =========================
    {
      id: '0_3m_active_morning',
      data: {
        ageMin: 0,
        ageMax: 3,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 & 기저귀 갈기', tags: ['care', 'bonding'], context: '부드러운 목소리', purpose: '안정감'},
          {slot: '07:00', activity: '아침 수유', tags: ['meal']},
          {slot: '08:00', activity: '짧은 깨어있기(눈맞춤/소리)', tags: ['bonding', 'sensory']},
          {slot: '08:30', activity: '수면(1)', tags: ['sleep']},
          {slot: '10:30', activity: '수유', tags: ['meal']},
          {slot: '11:00', activity: '짧은 터미타임(등받침)', tags: ['sensory', 'play'], context: '1–3분', purpose: '목·몸통 조절'},
          {slot: '11:30', activity: '수면(2)', tags: ['sleep']},
          {slot: '13:30', activity: '수유', tags: ['meal']},
          {slot: '14:00', activity: '가벼운 교감(자장가)', tags: ['language', 'bonding']},
          {slot: '14:30', activity: '수면(3)', tags: ['sleep']},
          {slot: '16:30', activity: '수유', tags: ['meal']},
          {slot: '17:00', activity: '기저귀/가벼운 마사지', tags: ['care']},
          {slot: '17:30', activity: '수면(4)', tags: ['sleep']},
          {slot: '19:00', activity: '저녁 수유', tags: ['meal']},
          {slot: '19:30', activity: '목욕/취침 준비', tags: ['care', 'sleep', 'bonding']},
          {slot: '20:00', activity: '취침 + 야간수유(수요 시)', tags: ['sleep', 'meal']}
        ],
      },
    },
    {
      id: '0_3m_balanced',
      data: {
        ageMin: 0,
        ageMax: 3,
        rhythmType: 'balanced',
        baseRoutine: [
          {slot: '07:00', activity: '기상 & 기저귀 갈기', tags: ['care', 'bonding']},
          {slot: '07:30', activity: '수유', tags: ['meal']},
          {slot: '08:15', activity: '눈맞춤/저자극 교감', tags: ['bonding']},
          {slot: '08:45', activity: '수면(1)', tags: ['sleep']},
          {slot: '10:45', activity: '수유', tags: ['meal']},
          {slot: '11:15', activity: '짧은 터미타임', tags: ['sensory', 'play']},
          {slot: '11:45', activity: '수면(2)', tags: ['sleep']},
          {slot: '13:45', activity: '수유', tags: ['meal']},
          {slot: '14:15', activity: '자장가/말걸기', tags: ['language', 'bonding']},
          {slot: '14:45', activity: '수면(3)', tags: ['sleep']},
          {slot: '16:45', activity: '수유', tags: ['meal']},
          {slot: '17:15', activity: '기저귀/마사지', tags: ['care']},
          {slot: '18:00', activity: '짧은 수면(저녁)', tags: ['sleep']},
          {slot: '19:00', activity: '수유', tags: ['meal']},
          {slot: '19:30', activity: '목욕/취침 준비', tags: ['care', 'sleep', 'bonding']},
          {slot: '20:00', activity: '취침 + 야간수유(수요 시)', tags: ['sleep', 'meal']}
        ],
      },
    },
    {
      id: '0_3m_evening_gentle',
      data: {
        ageMin: 0,
        ageMax: 3,
        rhythmType: 'evening_gentle',
        baseRoutine: [
          {slot: '08:00', activity: '기상 & 기저귀 갈기', tags: ['care', 'bonding']},
          {slot: '08:30', activity: '아침 수유', tags: ['meal']},
          {slot: '09:15', activity: '조용한 교감', tags: ['bonding']},
          {slot: '09:45', activity: '수면(1)', tags: ['sleep']},
          {slot: '11:45', activity: '수유', tags: ['meal']},
          {slot: '12:15', activity: '짧은 터미타임', tags: ['sensory', 'play']},
          {slot: '12:45', activity: '수면(2)', tags: ['sleep']},
          {slot: '14:45', activity: '수유', tags: ['meal']},
          {slot: '15:15', activity: '자장가/말걸기', tags: ['language', 'bonding']},
          {slot: '15:45', activity: '수면(3)', tags: ['sleep']},
          {slot: '17:45', activity: '수유', tags: ['meal']},
          {slot: '18:15', activity: '기저귀/목욕', tags: ['care']},
          {slot: '19:30', activity: '취침 준비(조명 낮추기)', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침 + 야간수유(수요 시)', tags: ['sleep', 'meal']}
        ],
      },
    },
    // =========================
    // 4–6개월
    // =========================
    {
      id: '4_6m_active_morning',
      data: {
        ageMin: 4,
        ageMax: 6,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '07:00', activity: '수유/초기 이유식(시작 시)', tags: ['meal'], context: '신호 따라 제공', purpose: '영양'},
          {slot: '08:00', activity: '터미타임/잡기놀이', tags: ['sensory', 'play']},
          {slot: '09:00', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '11:00', activity: '수유', tags: ['meal']},
          {slot: '11:30', activity: '책 읽기(짧게)', tags: ['language', 'bonding']},
          {slot: '12:00', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '14:00', activity: '수유', tags: ['meal']},
          {slot: '14:30', activity: '야외 산책(짧게)', tags: ['outdoor', 'sensory']},
          {slot: '15:30', activity: '낮잠(3)', tags: ['sleep']},
          {slot: '17:00', activity: '수유', tags: ['meal']},
          {slot: '18:30', activity: '목욕', tags: ['care']},
          {slot: '19:00', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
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
          {slot: '07:00', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '07:30', activity: '수유/초기 이유식', tags: ['meal']},
          {slot: '08:30', activity: '잡기/소리 탐색', tags: ['sensory', 'play']},
          {slot: '09:30', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '11:30', activity: '수유', tags: ['meal']},
          {slot: '12:00', activity: '책 읽기/동요', tags: ['language', 'bonding']},
          {slot: '12:30', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '14:30', activity: '수유', tags: ['meal']},
          {slot: '15:00', activity: '감각놀이(촉감)', tags: ['sensory', 'play']},
          {slot: '16:00', activity: '낮잠(3, 짧게)', tags: ['sleep']},
          {slot: '17:30', activity: '수유', tags: ['meal']},
          {slot: '18:30', activity: '목욕', tags: ['care']},
          {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침', tags: ['sleep']}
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
          {slot: '08:00', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '08:30', activity: '수유/초기 이유식', tags: ['meal']},
          {slot: '09:30', activity: '조용한 놀이(뒤집기 보조)', tags: ['play', 'sensory']},
          {slot: '10:30', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '12:30', activity: '수유', tags: ['meal']},
          {slot: '13:00', activity: '책 읽기/자장가', tags: ['language', 'bonding']},
          {slot: '13:30', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '15:30', activity: '수유', tags: ['meal']},
          {slot: '16:00', activity: '산책 또는 실내 감각놀이', tags: ['outdoor', 'sensory']},
          {slot: '17:00', activity: '짧은 낮잠(3)', tags: ['sleep']},
          {slot: '18:00', activity: '수유', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    // =========================
    // 7–9개월
    // =========================
    {
      id: '7_9m_active_morning',
      data: {
        ageMin: 7,
        ageMax: 9,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '07:00', activity: '아침 수유/이유식', tags: ['meal']},
          {slot: '08:00', activity: '활동(앉기/기기 보조)', tags: ['play', 'sensory'], purpose: '대근육'},
          {slot: '09:30', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '11:00', activity: '수유/이유식', tags: ['meal']},
          {slot: '11:30', activity: '야외 산책', tags: ['outdoor', 'sensory']},
          {slot: '12:30', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '14:00', activity: '간단 놀이(쌓기/까꿍)', tags: ['play', 'bonding']},
          {slot: '15:00', activity: '책 읽기(짧게)', tags: ['language', 'bonding']},
          {slot: '16:00', activity: '수유/간식', tags: ['meal']},
          {slot: '18:00', activity: '저녁 이유식', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 루틴', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '7_9m_balanced',
      data: {
        ageMin: 7,
        ageMax: 9,
        rhythmType: 'balanced',
        baseRoutine: [
          {slot: '07:00', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '07:30', activity: '아침 수유/이유식', tags: ['meal']},
          {slot: '08:30', activity: '기기/잡기 놀이', tags: ['play', 'sensory']},
          {slot: '10:00', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '11:30', activity: '수유/이유식', tags: ['meal']},
          {slot: '12:00', activity: '산책/실내 감각놀이', tags: ['outdoor', 'sensory']},
          {slot: '13:00', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '14:30', activity: '책 읽기/손유희', tags: ['language', 'bonding']},
          {slot: '15:30', activity: '수유/간식', tags: ['meal']},
          {slot: '17:30', activity: '저녁 이유식', tags: ['meal']},
          {slot: '18:30', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '7_9m_evening_gentle',
      data: {
        ageMin: 7,
        ageMax: 9,
        rhythmType: 'evening_gentle',
        baseRoutine: [
          {slot: '08:00', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '08:30', activity: '아침 수유/이유식', tags: ['meal']},
          {slot: '09:30', activity: '조용한 놀이(손수건/보드북)', tags: ['play', 'language']},
          {slot: '10:30', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '12:00', activity: '수유/이유식', tags: ['meal']},
          {slot: '12:30', activity: '실내 감각놀이', tags: ['sensory', 'play']},
          {slot: '13:30', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '15:00', activity: '책 읽기/손유희', tags: ['language', 'bonding']},
          {slot: '16:00', activity: '수유/간식', tags: ['meal']},
          {slot: '18:00', activity: '저녁 이유식', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    // =========================
    // 10–12개월
    // =========================
    {
      id: '10_12m_active_morning',
      data: {
        ageMin: 10,
        ageMax: 12,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '07:00', activity: '아침 식사(이유식/손가락 음식)', tags: ['meal']},
          {slot: '08:00', activity: '활동(서기/보행 보조)', tags: ['play', 'sensory'], purpose: '대근육'},
          {slot: '09:30', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '11:00', activity: '점심(이유식/손가락 음식)', tags: ['meal']},
          {slot: '12:00', activity: '야외 산책', tags: ['outdoor', 'sensory']},
          {slot: '13:00', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '14:30', activity: '책 읽기/모방 놀이', tags: ['language', 'play']},
          {slot: '16:00', activity: '간식/수유', tags: ['meal']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '18:30', activity: '목욕/취침 루틴', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '10_12m_balanced',
      data: {
        ageMin: 10,
        ageMax: 12,
        rhythmType: 'balanced',
        baseRoutine: [
          {slot: '07:00', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '07:30', activity: '아침 식사', tags: ['meal']},
          {slot: '08:30', activity: '탐색 놀이(상자/블록)', tags: ['play', 'sensory']},
          {slot: '10:00', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '11:30', activity: '점심', tags: ['meal']},
          {slot: '12:30', activity: '산책 또는 실내 바닥놀이', tags: ['outdoor', 'play']},
          {slot: '13:30', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '15:00', activity: '책 읽기/그림 지칭', tags: ['language', 'bonding']},
          {slot: '16:00', activity: '간식/수유', tags: ['meal']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '10_12m_evening_gentle',
      data: {
        ageMin: 10,
        ageMax: 12,
        rhythmType: 'evening_gentle',
        baseRoutine: [
          {slot: '08:00', activity: '기상 & 기저귀', tags: ['care']},
          {slot: '08:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:30', activity: '조용한 놀이(끼우기/쌓기)', tags: ['play']},
          {slot: '10:30', activity: '낮잠(1)', tags: ['sleep']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '13:00', activity: '실내 산책/음악놀이', tags: ['sensory', 'play']},
          {slot: '14:00', activity: '낮잠(2)', tags: ['sleep']},
          {slot: '15:30', activity: '책 읽기/단어 따라하기', tags: ['language', 'bonding']},
          {slot: '16:30', activity: '간식/수유', tags: ['meal']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    // =========================
    // 12–18개월 (요청서 기준과 호환, 약간 보강)
    // =========================
    {
      id: '12_18m_active_morning',
      data: {
        ageMin: 12,
        ageMax: 18,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 및 아침 인사', tags: ['care', 'bonding'], context: '햇살/눈맞춤', purpose: '안정감 형성'},
          {slot: '07:00', activity: '아침 식사', tags: ['meal']},
          {slot: '08:00', activity: '활발한 놀이', tags: ['play', 'sensory'], context: '감각 중심', purpose: '탐색/집중'},
          {slot: '10:00', activity: '낮잠', tags: ['sleep']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '13:00', activity: '산책', tags: ['outdoor', 'sensory']},
          {slot: '15:00', activity: '책 읽기', tags: ['language', 'bonding']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']}
        ],
      },
    },
    {
      id: '12_18m_balanced',
      data: {
        ageMin: 12,
        ageMax: 18,
        rhythmType: 'balanced',
        baseRoutine: [
          {slot: '07:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
          {slot: '08:00', activity: '아침 식사', tags: ['meal']},
          {slot: '09:30', activity: '놀이', tags: ['play', 'sensory'], context: '감각 중심', purpose: '탐색/집중'},
          {slot: '10:30', activity: '낮잠', tags: ['sleep']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '15:00', activity: '책 읽기', tags: ['language', 'bonding']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']}
        ],
      },
    },
    {
      id: '12_18m_evening_gentle',
      data: {
        ageMin: 12,
        ageMax: 18,
        rhythmType: 'evening_gentle',
        baseRoutine: [
          {slot: '08:00', activity: '기상 및 아침 인사', tags: ['care', 'bonding']},
          {slot: '08:30', activity: '아침 식사', tags: ['meal']},
          {slot: '10:00', activity: '조용한 놀이', tags: ['play']},
          {slot: '11:00', activity: '낮잠', tags: ['sleep']},
          {slot: '12:30', activity: '점심', tags: ['meal']},
          {slot: '14:00', activity: '책 읽기', tags: ['language', 'bonding']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕', tags: ['care']},
          {slot: '20:00', activity: '취침 준비', tags: ['care', 'sleep', 'bonding']}
        ],
      },
    },
    // =========================
    // 19–24개월
    // =========================
    {
      id: '19_24m_active_morning',
      data: {
        ageMin: 19,
        ageMax: 24,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 & 가벼운 스트레칭', tags: ['care', 'bonding']},
          {slot: '07:00', activity: '아침 식사', tags: ['meal']},
          {slot: '08:00', activity: '활동(달리기/공 굴리기)', tags: ['play', 'sensory'], purpose: '대근육'},
          {slot: '09:30', activity: '간식', tags: ['meal']},
          {slot: '11:30', activity: '점심', tags: ['meal']},
          {slot: '12:30', activity: '낮잠(1회)', tags: ['sleep']},
          {slot: '14:00', activity: '책 읽기/단어 놀이', tags: ['language', 'bonding']},
          {slot: '15:30', activity: '야외 산책/놀이터', tags: ['outdoor', 'play']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 루틴', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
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
          {slot: '07:00', activity: '기상 & 인사', tags: ['care', 'bonding']},
          {slot: '07:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:00', activity: '역할놀이/블록', tags: ['play']},
          {slot: '10:00', activity: '간식', tags: ['meal']},
          {slot: '11:30', activity: '점심', tags: ['meal']},
          {slot: '12:30', activity: '낮잠(1회)', tags: ['sleep']},
          {slot: '14:00', activity: '언어 놀이(그림 지칭/노래)', tags: ['language', 'bonding']},
          {slot: '15:30', activity: '실내·외 감각놀이', tags: ['sensory', 'play']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '취침 준비', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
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
          {slot: '08:00', activity: '기상 & 인사', tags: ['care', 'bonding']},
          {slot: '08:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:30', activity: '조용한 역할놀이', tags: ['play']},
          {slot: '10:30', activity: '간식', tags: ['meal']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '13:00', activity: '낮잠(1회)', tags: ['sleep']},
          {slot: '14:30', activity: '책 읽기/그림 맞추기', tags: ['language']},
          {slot: '16:00', activity: '실내 산책/가벼운 체조', tags: ['play', 'sensory']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    // =========================
    // 25–30개월
    // =========================
    {
      id: '25_30m_active_morning',
      data: {
        ageMin: 25,
        ageMax: 30,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 & 아침 인사', tags: ['care', 'bonding']},
          {slot: '07:00', activity: '아침 식사', tags: ['meal']},
          {slot: '08:00', activity: '활동(균형놀이/쫓기놀이)', tags: ['play', 'sensory']},
          {slot: '09:30', activity: '간식', tags: ['meal']},
          {slot: '11:30', activity: '점심', tags: ['meal']},
          {slot: '12:30', activity: '낮잠 또는 휴식', tags: ['sleep']},
          {slot: '14:00', activity: '언어/상상놀이(소꿉/의성어)', tags: ['language', 'play']},
          {slot: '15:30', activity: '야외 활동/놀이터', tags: ['outdoor', 'play']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '18:30', activity: '목욕/정리 놀이', tags: ['care', 'practical_life']},
          {slot: '19:30', activity: '취침 준비', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '25_30m_balanced',
      data: {
        ageMin: 25,
        ageMax: 30,
        rhythmType: 'balanced',
        baseRoutine: [
          {slot: '07:00', activity: '기상 & 아침 인사', tags: ['care', 'bonding']},
          {slot: '07:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:00', activity: '역할놀이/퍼즐', tags: ['play']},
          {slot: '10:00', activity: '간식', tags: ['meal']},
          {slot: '11:30', activity: '점심', tags: ['meal']},
          {slot: '12:30', activity: '낮잠 또는 휴식', tags: ['sleep']},
          {slot: '14:00', activity: '책 읽기/동요부르기', tags: ['language', 'bonding']},
          {slot: '15:30', activity: '정리/도와주기(수건 접기)', tags: ['practical_life']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '25_30m_evening_gentle',
      data: {
        ageMin: 25,
        ageMax: 30,
        rhythmType: 'evening_gentle',
        baseRoutine: [
          {slot: '08:00', activity: '기상 & 아침 인사', tags: ['care', 'bonding']},
          {slot: '08:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:30', activity: '조용한 상상놀이/색칠', tags: ['play']},
          {slot: '10:30', activity: '간식', tags: ['meal']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '13:00', activity: '낮잠 또는 휴식', tags: ['sleep']},
          {slot: '14:30', activity: '책 읽기/이야기 나누기', tags: ['language', 'bonding']},
          {slot: '16:00', activity: '가벼운 실내 체조/균형놀이', tags: ['play', 'sensory']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕/정리', tags: ['care', 'practical_life']},
          {slot: '20:00', activity: '취침 준비 및 취침', tags: ['care', 'sleep']}
        ],
      },
    },
    // =========================
    // 31–36개월
    // =========================
    {
      id: '31_36m_active_morning',
      data: {
        ageMin: 31,
        ageMax: 36,
        rhythmType: 'active_morning',
        baseRoutine: [
          {slot: '06:30', activity: '기상 & 간단 정리', tags: ['care', 'practical_life']},
          {slot: '07:00', activity: '아침 식사', tags: ['meal']},
          {slot: '08:00', activity: '활동(체조/공놀이)', tags: ['play', 'sensory']},
          {slot: '09:30', activity: '간식', tags: ['meal']},
          {slot: '11:30', activity: '점심', tags: ['meal']},
          {slot: '12:30', activity: '조용한 시간(낮잠/휴식)', tags: ['sleep']},
          {slot: '14:00', activity: '책 읽기/말놀이', tags: ['language', 'bonding']},
          {slot: '15:30', activity: '역할놀이/정리 도와주기', tags: ['play', 'practical_life']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '18:30', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '31_36m_balanced',
      data: {
        ageMin: 31,
        ageMax: 36,
        rhythmType: 'balanced',
        baseRoutine: [
          {slot: '07:00', activity: '기상 & 아침 인사', tags: ['care', 'bonding']},
          {slot: '07:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:00', activity: '상상놀이/블록', tags: ['play']},
          {slot: '10:00', activity: '간식', tags: ['meal']},
          {slot: '11:30', activity: '점심', tags: ['meal']},
          {slot: '12:30', activity: '조용한 시간(낮잠/휴식)', tags: ['sleep']},
          {slot: '14:00', activity: '언어 활동(그림 설명/동화)', tags: ['language', 'bonding']},
          {slot: '15:30', activity: '실내·외 활동(균형/달리기)', tags: ['play', 'outdoor']},
          {slot: '17:30', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '취침 준비', tags: ['care', 'sleep']},
          {slot: '19:30', activity: '취침', tags: ['sleep']}
        ],
      },
    },
    {
      id: '31_36m_evening_gentle',
      data: {
        ageMin: 31,
        ageMax: 36,
        rhythmType: 'evening_gentle',
        baseRoutine: [
          {slot: '08:00', activity: '기상 & 아침 인사', tags: ['care', 'bonding']},
          {slot: '08:30', activity: '아침 식사', tags: ['meal']},
          {slot: '09:30', activity: '조용한 상상놀이/퍼즐', tags: ['play']},
          {slot: '10:30', activity: '간식', tags: ['meal']},
          {slot: '12:00', activity: '점심', tags: ['meal']},
          {slot: '13:00', activity: '조용한 시간(낮잠/휴식)', tags: ['sleep']},
          {slot: '14:30', activity: '책 읽기/대화 놀이', tags: ['language', 'bonding']},
          {slot: '16:00', activity: '실내 체조/정리 도움', tags: ['play', 'practical_life']},
          {slot: '18:00', activity: '저녁 식사', tags: ['meal']},
          {slot: '19:00', activity: '목욕/취침 준비', tags: ['care', 'sleep']},
          {slot: '20:00', activity: '취침', tags: ['sleep']}
        ],
      },
    },
  ];

  for (const template of templates) {
    const docRef = db.collection('routine_templates').doc(template.id);
    const doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set(template.data);
      console.log(`✅ routine_templates/${template.id} 생성 완료!`);
    } else {
      await docRef.update(template.data);
      console.log(`✅ routine_templates/${template.id} 업데이트 완료!`);
    }
  }

  console.log('\n🎉 V2 템플릿 생성 완료!');
  process.exit(0);
}

seedTemplatesV2().catch((err) => {
  console.error('❌ 에러:', err);
  process.exit(1);
});
