module.exports = {
  "id": "montessori",
  "name": "몬테소리 팩",
  "category": "양육 철학",
  "ageRange": {
    "min": 10,
    "max": 36
  },
  "philosophy": "아이가 스스로 선택·집중하도록 환경을 준비하고 기다린다.",
  "description": "감각 탐색과 실생활 기술 중심 루틴. 손으로 배우고, 스스로 해보는 하루.",
  "goals": [
    "자기주도성",
    "집중 지속",
    "생활기술 습득"
  ],
  "contraindications": [
    "과도한 개입",
    "지시형 놀이 강요"
  ],
  "contextHints": {
    "preferMorningSelfPlay": true
  },
  "tagMapping": {
    "add": [
      "self_play",
      "practical_life"
    ],
    "remove": []
  },
  "weights": {
    "play": 1.2,
    "practical_life": 1.4,
    "language": 1.1,
    "eveningBonding": 0.95
  },
  "timeBias": {
    "morning": 1.15,
    "afternoon": 1,
    "evening": 0.95
  },
  "overrides": [
    {
      "when": {
        "time": "06:30~07:00",
        "ifTagsAny": [
          "care"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "06:45",
        "activity": "아침 자기 옷 고르기",
        "tags": [
          "practical_life"
        ],
        "tip": "두 가지 중 직접 선택하게 하세요."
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
        "time": "07:30",
        "activity": "식탁 정리 돕기",
        "tags": [
          "practical_life"
        ],
        "tip": "숟가락과 컵을 직접 올려보게 하세요."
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
        "activity": "물따르기 놀이",
        "tags": [
          "play",
          "sensory"
        ],
        "tip": "컵 두 개로 물을 옮기게 해보세요."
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
        "time": "09:15",
        "activity": "집게로 콩 옮기기",
        "tags": [
          "play",
          "fine_motor"
        ],
        "tip": "큰 콩을 집게로 옮기게 해보세요."
      }
    },
    {
      "when": {
        "time": "10:00~11:00",
        "ifTagsAny": [
          "language"
        ]
      },
      "action": "insert",
      "item": {
        "time": "10:30",
        "activity": "사물 이름 맞추기",
        "tags": [
          "language",
          "sensory"
        ],
        "tip": "실물로 \"컵 어디 있지?\"라고 물어보세요."
      }
    },
    {
      "when": {
        "time": "11:00~12:00",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "11:45",
        "activity": "손 닦기 연습",
        "tags": [
          "practical_life"
        ],
        "tip": "젖은 수건으로 손을 직접 닦게 해보세요."
      }
    },
    {
      "when": {
        "time": "12:00~13:00",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "12:20",
        "activity": "식기 정리",
        "tags": [
          "practical_life"
        ],
        "tip": "식사 후 컵을 싱크대로 가져가게 하세요."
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
        "activity": "바깥 자연 관찰",
        "tags": [
          "outdoor",
          "sensory"
        ],
        "tip": "나뭇잎·꽃의 색과 질감을 만지게 하세요."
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
        "time": "14:30",
        "activity": "쌀놀이/촉감놀이",
        "tags": [
          "play",
          "sensory"
        ],
        "tip": "다양한 질감을 경험하게 하세요."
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
        "time": "15:20",
        "activity": "책 속 물건 찾아보기",
        "tags": [
          "language",
          "practical_life"
        ],
        "tip": "\"이건 실제로 어디에 있을까?\" 질문하기."
      }
    },
    {
      "when": {
        "time": "17:00~18:00",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "17:40",
        "activity": "간단한 식탁 차리기",
        "tags": [
          "practical_life"
        ],
        "tip": "물티슈로 식탁을 직접 닦게 해보세요."
      }
    },
    {
      "when": {
        "time": "18:30~19:30",
        "ifTagsAny": [
          "care"
        ]
      },
      "action": "insert",
      "item": {
        "time": "18:45",
        "activity": "정리 정돈 시간",
        "tags": [
          "practical_life"
        ],
        "tip": "사용한 장난감을 상자에 직접 넣게 하세요."
      }
    },
    {
      "when": {
        "time": "19:30~20:00",
        "ifTagsAny": [
          "sleep"
        ]
      },
      "action": "insert",
      "item": {
        "time": "19:45",
        "activity": "오늘의 활동 이야기하기",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "\"오늘 뭐가 제일 재미있었어?\" 물어보기."
      }
    },
    {
      "when": {
        "time": "20:00~21:00",
        "ifTagsAny": [
          "care"
        ]
      },
      "action": "insert",
      "item": {
        "time": "20:15",
        "activity": "밤 환경 정돈 함께하기",
        "tags": [
          "practical_life",
          "bonding"
        ],
        "tip": "조명 낮추고 내일 사용할 준비물을 함께 정리해 주세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "eveningWindowShort",
      "then": "preferShortFocusPlay"
    }
  ],
  "scheduleExamples": [
    {
      "time": "09:30",
      "activity": "감각 놀이",
      "tip": "탐색 주도권을 아이에게."
    },
    {
      "time": "12:40",
      "activity": "생활 기술",
      "tip": "완벽보다 시도."
    }
  ],
  "gptHints": {
    "style": "간결·따뜻·지시형",
    "do": [
      "자기 선택 존중",
      "1줄 팁"
    ],
    "dont": [
      "지나친 설명"
    ],
    "lexicon": [
      "스스로",
      "관찰",
      "환경 준비"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.4,
    "eveningBondingPresence": true,
    "outdoorPerDayMax": 1
  },
  "localization": {
    "tone": "따뜻하고 실용적",
    "honorific": true
  }
};
