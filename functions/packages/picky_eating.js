module.exports = {
  "id": "picky_eating",
  "name": "편식 해결 팩",
  "category": "문제 해결",
  "ageRange": {
    "min": 18,
    "max": 48
  },
  "philosophy": "먹이기보다 탐색·노출·참여.",
  "description": "음식을 친숙하게 만드는 루틴. 강요보다 놀이와 탐색으로 새로운 음식에 익숙해지게 합니다.",
  "goals": [
    "음식 탐색",
    "긍정 경험",
    "참여감"
  ],
  "contraindications": [
    "강압",
    "협박 보상"
  ],
  "contextHints": {},
  "tagMapping": {
    "add": [
      "food_exposure",
      "participation"
    ],
    "remove": [
      "pressure_eat"
    ]
  },
  "weights": {
    "meal": 1,
    "food_exposure": 1.5,
    "participation": 1.4
  },
  "timeBias": {
    "morning": 1,
    "afternoon": 1.1,
    "evening": 1
  },
  "overrides": [
    {
      "when": {
        "time": "07:00~07:30",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "07:15",
        "activity": "색깔 고르기 아침",
        "tags": [
          "meal",
          "sensory"
        ],
        "tip": "\"오늘은 빨간색 음식(토마토, 딸기) 중 뭐 먹을까?\" 질문해 보세요."
      }
    },
    {
      "when": {
        "time": "08:00~09:00",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "insert",
      "item": {
        "time": "08:40",
        "activity": "가짜 요리놀이(야채 모형 사용)",
        "tags": [
          "play",
          "practical_life"
        ],
        "tip": "야채 모형을 썰고 \"이건 무슨 맛일까?\" 이야기해 보세요."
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
        "time": "10:20",
        "activity": "맛 표현 배우기",
        "tags": [
          "language",
          "meal"
        ],
        "tip": "\"달아요, 새콤해요, 씁쓸해요\" 등 표현을 함께 연습하세요."
      }
    },
    {
      "when": {
        "time": "11:30~12:30",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "11:50",
        "activity": "한 입 도전! 새로운 음식 한 가지",
        "tags": [
          "meal",
          "bonding"
        ],
        "tip": "\"딱 한 입만!\" 규칙으로 부담 없이 시도하게 해주세요."
      }
    },
    {
      "when": {
        "time": "12:30~13:30",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "12:40",
        "activity": "칭찬 타임",
        "tags": [
          "bonding"
        ],
        "tip": "새로운 음식 시도 후 \"너무 잘했어!\" 즉시 칭찬하기."
      }
    },
    {
      "when": {
        "time": "14:00~15:00",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "insert",
      "item": {
        "time": "14:30",
        "activity": "식재료 색 맞추기 게임",
        "tags": [
          "play",
          "sensory"
        ],
        "tip": "당근=주황, 오이=초록, 사과=빨강 매칭 놀이."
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
        "activity": "음식 그림책 읽기",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "먹는 장면이 나오는 책을 읽으며 거부감 완화."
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
        "time": "17:30",
        "activity": "저녁 준비 도와주기",
        "tags": [
          "practical_life"
        ],
        "tip": "당근 썰기 시늉이나 채소 씻기 같은 참여 기회를 주세요."
      }
    },
    {
      "when": {
        "time": "18:00~19:00",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "18:20",
        "activity": "새로운 반찬 소개하기",
        "tags": [
          "meal"
        ],
        "tip": "\"이건 새로운 친구야~ 한 번 냄새만 맡아볼까?\" 식으로 접근."
      }
    },
    {
      "when": {
        "time": "19:00~19:30",
        "ifTagsAny": [
          "bonding"
        ]
      },
      "action": "insert",
      "item": {
        "time": "19:10",
        "activity": "식사 스티커 보상 붙이기",
        "tags": [
          "bonding"
        ],
        "tip": "새 음식 한 입 먹으면 스티커를 붙이며 성취감을 줍니다."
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
        "activity": "\"오늘 뭐 먹었지?\" 대화",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "오늘 도전한 음식 이름을 반복하며 기억을 강화하세요."
      }
    },
    {
      "when": {
        "time": "08:30~09:30",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "insert",
      "item": {
        "time": "08:55",
        "activity": "식재료 촉감 상자 만들기",
        "tags": [
          "sensory",
          "play"
        ],
        "tip": "씨앗과 껍질을 상자에 담아 손으로 만지며 느낌을 이야기해 주세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "mealRefusalToday",
      "then": "addNonPressuredChatAt19"
    }
  ],
  "scheduleExamples": [
    {
      "time": "10:00",
      "activity": "재료 탐색",
      "tip": "관찰·만지기."
    },
    {
      "time": "15:30",
      "activity": "간식 만들기",
      "tip": "참여 강조."
    }
  ],
  "gptHints": {
    "style": "긍정·비강압",
    "do": [
      "탐색",
      "참여"
    ],
    "dont": [
      "강요"
    ],
    "lexicon": [
      "경험",
      "탐색",
      "함께 만들기"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.45,
    "eveningBondingPresence": true,
    "outdoorPerDayMax": 1
  },
  "localization": {
    "tone": "따뜻하고 긍정적",
    "honorific": true
  }
};
