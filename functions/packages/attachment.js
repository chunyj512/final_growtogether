module.exports = {
  "id": "attachment",
  "name": "애착 육아 팩",
  "category": "양육 철학",
  "ageRange": {
    "min": 0,
    "max": 24
  },
  "philosophy": "안정적 애착 형성: 예측 가능한 교감 루틴과 충분한 스킨십.",
  "description": "스킨십과 교감을 중심으로 부모-아이 정서 안정 강화. 하루의 여러 순간에 따뜻한 접촉을 녹여냅니다.",
  "goals": [
    "정서 안정",
    "신뢰감 형성"
  ],
  "contraindications": [
    "잦은 스케줄 변경",
    "성급한 분리"
  ],
  "contextHints": {
    "preferEveningBonding": true
  },
  "tagMapping": {
    "add": [
      "bonding",
      "soothing"
    ],
    "remove": []
  },
  "weights": {
    "care": 1.2,
    "sleep": 1.15,
    "bonding": 1.4,
    "play": 1
  },
  "timeBias": {
    "morning": 1,
    "afternoon": 1,
    "evening": 1.2
  },
  "overrides": [
    {
      "when": {
        "time": "06:30~07:30",
        "ifTagsAny": [
          "care"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "06:45",
        "activity": "눈 맞추기 & 포옹 인사",
        "tags": [
          "bonding",
          "care"
        ],
        "tip": "아이가 눈을 바라볼 때, 5초간 미소로 응답해 주세요."
      }
    },
    {
      "when": {
        "time": "07:00~08:00",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "07:40",
        "activity": "함께 먹기(스푼 함께 잡기)",
        "tags": [
          "bonding",
          "meal"
        ],
        "tip": "아이 손 위에 손을 포개어 숟가락을 함께 들어보세요."
      }
    },
    {
      "when": {
        "time": "08:00~09:00",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "08:30",
        "activity": "까꿍 놀이",
        "tags": [
          "play",
          "bonding"
        ],
        "tip": "표정 변화와 목소리로 아이의 반응을 기다리세요."
      }
    },
    {
      "when": {
        "time": "09:00~10:00",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "insert",
      "item": {
        "time": "09:20",
        "activity": "따라 하기 놀이",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "박수, 손 흔들기, \"안녕\" 같은 행동을 따라 하게 하세요."
      }
    },
    {
      "when": {
        "time": "10:00~11:00",
        "ifTagsAny": [
          "sleep"
        ]
      },
      "action": "insert",
      "item": {
        "time": "10:30",
        "activity": "자장가 들려주기",
        "tags": [
          "bonding",
          "sleep"
        ],
        "tip": "가볍게 등을 토닥이며 낮은 목소리로 자장가를 불러주세요."
      }
    },
    {
      "when": {
        "time": "11:30~12:30",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "11:50",
        "activity": "함께 손 닦기",
        "tags": [
          "bonding",
          "practical_life"
        ],
        "tip": "물티슈로 서로의 손을 닦으며 \"고마워~\"라고 말해 주세요."
      }
    },
    {
      "when": {
        "time": "13:00~14:00",
        "ifTagsAny": [
          "outdoor"
        ]
      },
      "action": "insert",
      "item": {
        "time": "13:30",
        "activity": "산책 중 대화",
        "tags": [
          "outdoor",
          "bonding"
        ],
        "tip": "\"꽃 예쁘지?\"처럼 짧은 말로 감정을 표현해 주세요."
      }
    },
    {
      "when": {
        "time": "14:00~15:00",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "14:20",
        "activity": "피부 접촉 놀이(손 마주치기)",
        "tags": [
          "bonding",
          "sensory"
        ],
        "tip": "손바닥을 맞대며 \"톡톡\" 소리 내기."
      }
    },
    {
      "when": {
        "time": "15:00~16:00",
        "ifTagsAny": [
          "language"
        ]
      },
      "action": "insert",
      "item": {
        "time": "15:10",
        "activity": "책 읽기 중 감정 표현",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "책 속 인물의 감정을 말로 표현해 주세요. (\"이 친구는 기분이 어땠을까?\")"
      }
    },
    {
      "when": {
        "time": "16:00~17:00",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "insert",
      "item": {
        "time": "16:30",
        "activity": "노래 부르기",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "짧은 동요를 반복해서 불러주며 리듬을 느끼게 하세요."
      }
    },
    {
      "when": {
        "time": "17:00~18:00",
        "ifTagsAny": [
          "outdoor"
        ]
      },
      "action": "insert",
      "item": {
        "time": "17:15",
        "activity": "하늘 보기",
        "tags": [
          "bonding",
          "outdoor"
        ],
        "tip": "함께 누워 하늘을 보고 구름 모양을 이야기해 보세요."
      }
    },
    {
      "when": {
        "time": "18:00~19:00",
        "ifTagsAny": [
          "care"
        ]
      },
      "action": "insert",
      "item": {
        "time": "18:40",
        "activity": "목욕 중 스킨십 강화",
        "tags": [
          "care",
          "bonding"
        ],
        "tip": "등을 살살 문지르며 아이 이름을 불러주세요."
      }
    },
    {
      "when": {
        "time": "19:30~20:00",
        "ifTagsAny": [
          "sleep"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "19:45",
        "activity": "취침 전 포옹 타임",
        "tags": [
          "bonding",
          "sleep"
        ],
        "tip": "조명을 줄이고 포근하게 안으며 \"오늘 하루 수고했어\"라고 말해 주세요."
      }
    },
    {
      "when": {
        "time": "20:00~21:00",
        "ifTagsAny": [
          "bonding"
        ]
      },
      "action": "insert",
      "item": {
        "time": "20:10",
        "activity": "하루 감정 편지 속삭이기",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "오늘 느낀 따뜻한 순간을 짧게 속삭이며 아이 반응을 기다려 주세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "hasSeparationAnxiety",
      "then": "prependGoodbyeRitual"
    }
  ],
  "scheduleExamples": [
    {
      "time": "08:00",
      "activity": "아침 포옹",
      "tip": "하루 시작 인사."
    },
    {
      "time": "19:30",
      "activity": "취침 전 교감",
      "tip": "조용한 시간 확보."
    }
  ],
  "gptHints": {
    "style": "안심주는 톤",
    "do": [
      "예측 가능성",
      "감정 명명"
    ],
    "dont": [
      "과한 활동"
    ],
    "lexicon": [
      "포옹",
      "눈맞춤",
      "안심"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.3,
    "eveningBondingPresence": true,
    "outdoorPerDayMax": 1
  },
  "localization": {
    "tone": "따뜻하고 차분",
    "honorific": true
  }
};
