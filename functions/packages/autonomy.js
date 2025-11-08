module.exports = {
  "id": "autonomy",
  "name": "자율 존중 팩",
  "category": "양육 철학",
  "ageRange": {
    "min": 18,
    "max": 48
  },
  "philosophy": "선택지를 제시하고 스스로 결정하도록 존중.",
  "description": "놀이, 식사, 독서 등 하루의 선택권을 아이에게 주는 루틴. 작은 결정이 자립심을 키워줍니다.",
  "goals": [
    "선택 능력",
    "독립성"
  ],
  "contraindications": [
    "선택지 과다",
    "시간 압박"
  ],
  "contextHints": {
    "preferMorningSelfPlay": true
  },
  "tagMapping": {
    "add": [
      "choice_making"
    ],
    "remove": []
  },
  "weights": {
    "play": 1.15,
    "choice_making": 1.4,
    "language": 1.05
  },
  "timeBias": {
    "morning": 1.1,
    "afternoon": 1.05,
    "evening": 1
  },
  "overrides": [
    {
      "when": {
        "time": "06:30~07:00",
        "ifTagsAny": [
          "care"
        ]
      },
      "action": "insert",
      "item": {
        "time": "06:50",
        "activity": "오늘 옷 고르기",
        "tags": [
          "practical_life"
        ],
        "tip": "두 벌 중 스스로 선택하게 하세요. 선택 후 칭찬으로 자긍심을 심어주세요."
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
        "activity": "아침 메뉴 선택하기",
        "tags": [
          "meal",
          "bonding"
        ],
        "tip": "\"바나나 먹을까? 사과 먹을까?\" 질문해보세요."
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
        "activity": "놀이 선택 시간",
        "tags": [
          "play"
        ],
        "tip": "세 가지 놀이(블록, 그림, 노래) 중 하나를 선택하게 하세요."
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
        "activity": "자율 탐색 시간",
        "tags": [
          "play",
          "sensory"
        ],
        "tip": "부모는 개입하지 않고 관찰만 하세요. 실패도 경험입니다."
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
        "activity": "책 고르기",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "두 권을 보여주고 고른 책을 함께 읽으세요."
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
        "time": "11:45",
        "activity": "숟가락 선택하기",
        "tags": [
          "practical_life"
        ],
        "tip": "자기가 좋아하는 숟가락을 고르게 하세요."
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
        "activity": "산책 경로 정하기",
        "tags": [
          "outdoor"
        ],
        "tip": "\"왼쪽 길이 좋을까 오른쪽 길이 좋을까?\" 함께 고민하게 하세요."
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
        "activity": "역할놀이 주제 선택",
        "tags": [
          "play"
        ],
        "tip": "요리사 놀이, 의사 놀이 중 스스로 골라요."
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
        "activity": "색 고르기/그림 그리기",
        "tags": [
          "language",
          "sensory"
        ],
        "tip": "색연필을 고르고, 그림 주제를 아이가 정하게 하세요."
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
        "activity": "도와줄 일 선택하기",
        "tags": [
          "practical_life"
        ],
        "tip": "정리, 물주기, 수건 접기 중 하나를 스스로 고르게 하세요."
      }
    },
    {
      "when": {
        "time": "17:30~18:30",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "17:50",
        "activity": "저녁 반찬 선택",
        "tags": [
          "meal"
        ],
        "tip": "두 가지 반찬 중 어떤 걸 먹을지 고르게 하세요."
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
        "time": "18:40",
        "activity": "목욕 장난감 선택",
        "tags": [
          "care",
          "bonding"
        ],
        "tip": "목욕 전 장난감을 아이가 직접 고르도록 하세요."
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
        "activity": "잠옷 선택하기",
        "tags": [
          "care",
          "bonding"
        ],
        "tip": "자기가 고른 잠옷을 입고 \"이건 내가 골랐어!\"라고 말하게 해주세요."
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
        "time": "20:05",
        "activity": "내일 선택 준비물 고르기",
        "tags": [
          "practical_life",
          "choice_making"
        ],
        "tip": "내일 사용할 책이나 장난감 두세 가지를 제시하고 아이가 스스로 고르게 하세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "eveningWindowShort",
      "then": "preferStoryPick"
    }
  ],
  "scheduleExamples": [
    {
      "time": "08:30",
      "activity": "옷 고르기",
      "tip": "두세 가지 중 선택."
    },
    {
      "time": "19:00",
      "activity": "책 고르기",
      "tip": "마무리는 아이 선택으로."
    }
  ],
  "gptHints": {
    "style": "간결·선택 존중",
    "do": [
      "2~3 옵션 제시"
    ],
    "dont": [
      "강요"
    ],
    "lexicon": [
      "선택",
      "직접 고르기"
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
