module.exports = {
  "id": "separation_anxiety",
  "name": "분리 불안 팩",
  "category": "문제 해결",
  "ageRange": {
    "min": 8,
    "max": 36
  },
  "philosophy": "예고·의식·재회 루틴의 일관성.",
  "description": "부모와 떨어지는 순간을 안전하게 연습하는 루틴. 예측 가능한 분리와 따뜻한 재회를 돕습니다.",
  "goals": [
    "예측 가능성",
    "안심",
    "점진적 분리"
  ],
  "contraindications": [
    "갑작스런 이별",
    "시간 거짓말"
  ],
  "contextHints": {
    "preferMorningGoodbyeRitual": true
  },
  "tagMapping": {
    "add": [
      "goodbye_ritual",
      "reunion_bonding"
    ],
    "remove": []
  },
  "weights": {
    "bonding": 1.2,
    "goodbye_ritual": 1.5,
    "reunion_bonding": 1.4
  },
  "timeBias": {
    "morning": 1.2,
    "evening": 1.15
  },
  "overrides": [
    {
      "when": {
        "time": "06:30~07:00",
        "ifTagsAny": ["care"]
      },
      "action": "insert",
      "item": {
        "time": "06:45",
        "activity": "\"오늘 하루 예고\" 대화하기",
        "tags": ["bonding", "language"],
        "tip": "\"오늘은 엄마가 일 갔다가 저녁에 돌아올 거야.\"처럼 미리 이야기하세요."
      }
    },
    {
      "when": {
        "time": "07:00~08:00",
        "ifTagsAny": ["meal"]
      },
      "action": "insert",
      "item": {
        "time": "07:40",
        "activity": "아침 루틴을 함께 마무리하기",
        "tags": ["bonding", "meal"],
        "tip": "식사 후 \"오늘도 잘 놀고 있을 거지?\"라고 미리 기대감을 심어주세요."
      }
    },
    {
      "when": {
        "time": "08:00~09:00",
        "ifTagsAny": ["play"]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "08:30",
        "activity": "짧은 분리 예행연습(2~3분)",
        "tags": ["bonding", "sensory"],
        "tip": "\"엄마가 잠깐 부엌 다녀올게.\"라고 말하고 돌아오세요."
      }
    },
    {
      "when": {
        "time": "09:00~10:00",
        "ifTagsAny": ["play"]
      },
      "action": "insert",
      "item": {
        "time": "09:20",
        "activity": "돌아온 후 포옹하기",
        "tags": ["bonding"],
        "tip": "\"엄마 돌아왔지!\"라고 안아주며 안전감을 심어주세요."
      }
    },
    {
      "when": {
        "time": "10:00~11:00",
        "ifTagsAny": ["language"]
      },
      "action": "insert",
      "item": {
        "time": "10:30",
        "activity": "'다시 만남' 동화 읽기",
        "tags": ["language", "bonding"],
        "tip": "\"엄마는 항상 돌아와요\" 같은 내용을 담은 그림책을 읽어주세요."
      }
    },
    {
      "when": {
        "time": "11:30~12:30",
        "ifTagsAny": ["meal"]
      },
      "action": "insert",
      "item": {
        "time": "11:45",
        "activity": "식사 전 포옹 약속",
        "tags": ["bonding", "meal"],
        "tip": "\"점심 먹고 엄마 사진 보여줄게~\" 같은 예측 가능한 약속을 해주세요."
      }
    },
    {
      "when": {
        "time": "13:00~14:00",
        "ifTagsAny": ["sleep"]
      },
      "action": "insert",
      "item": {
        "time": "13:15",
        "activity": "낮잠 전 사진 보기",
        "tags": ["bonding", "sleep"],
        "tip": "부모 사진이나 함께 찍은 사진을 보여주며 안정을 돕습니다."
      }
    },
    {
      "when": {
        "time": "14:00~15:00",
        "ifTagsAny": ["play"]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "14:20",
        "activity": "조용한 혼자 놀이 연습",
        "tags": ["play", "sensory"],
        "tip": "책상 위 작은 장난감이나 블록으로 5분 정도 혼자 놀게 두세요."
      }
    },
    {
      "when": {
        "time": "15:00~16:00",
        "ifTagsAny": ["language"]
      },
      "action": "insert",
      "item": {
        "time": "15:10",
        "activity": "\"엄마 어디 갔을까?\" 놀이",
        "tags": ["language", "bonding"],
        "tip": "인형을 숨기고 \"찾아볼까?\" 하며 \"엄마도 금방 돌아와요.\"라고 연결하세요."
      }
    },
    {
      "when": {
        "time": "17:00~18:00",
        "ifTagsAny": ["bonding"]
      },
      "action": "insert",
      "item": {
        "time": "17:30",
        "activity": "퇴근 알림 공유하기",
        "tags": ["bonding", "language"],
        "tip": "\"이제 엄마가 오는 중이래요!\"라고 말하며 기대감을 주세요."
      }
    },
    {
      "when": {
        "time": "18:00~19:00",
        "ifTagsAny": ["care"]
      },
      "action": "insert",
      "item": {
        "time": "18:30",
        "activity": "재회 포옹 루틴",
        "tags": ["bonding", "care"],
        "tip": "부모가 집에 오면 바로 눈 맞추고 안아주세요."
      }
    },
    {
      "when": {
        "time": "19:30~20:00",
        "ifTagsAny": ["sleep"]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "19:45",
        "activity": "하루 마무리 \"다시 만났지\" 대화",
        "tags": ["bonding", "sleep"],
        "tip": "\"오늘도 엄마가 돌아왔네~ 내일도 꼭 올 거야.\"라고 속삭여주세요."
      }
    },
    {
      "when": {
        "time": "18:00~19:00",
        "ifTagsAny": ["bonding"]
      },
      "action": "insert",
      "item": {
        "time": "18:15",
        "activity": "재회 순간 사진 남기기",
        "tags": ["bonding", "language"],
        "tip": "재회 직후 함께 사진을 찍고 \"다시 만나서 반가워\"라고 말해 주세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "schoolStartSoon",
      "then": "addShortPhotoCharm"
    }
  ],
  "scheduleExamples": [
    {
      "time": "08:00",
      "activity": "작별 의식",
      "tip": "짧고 확실하게."
    },
    {
      "time": "18:00",
      "activity": "재회 루틴",
      "tip": "안정감 회복."
    }
  ],
  "gptHints": {
    "style": "안심·일관",
    "do": [
      "예고",
      "재회 강조"
    ],
    "dont": [
      "질질 끌기"
    ],
    "lexicon": [
      "다시 만날 시간",
      "기다림"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.3,
    "eveningBondingPresence": true,
    "outdoorPerDayMax": 1
  },
  "localization": {
    "tone": "따뜻하고 안심",
    "honorific": true
  }
};
