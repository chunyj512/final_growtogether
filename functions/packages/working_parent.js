module.exports = {
  "id": "working_parent",
  "name": "맞벌이 부모 팩",
  "category": "생활 & 상황 맞춤",
  "ageRange": {
    "min": 12,
    "max": 48
  },
  "philosophy": "아침·저녁 집중 교감, 낮엔 가이드/케어 중심.",
  "description": "출퇴근 중심으로 설계된 효율적 루틴. 아침과 저녁의 짧은 교감 시간을 강조합니다.",
  "goals": [
    "짧지만 질 높은 교감",
    "일관된 루틴"
  ],
  "contraindications": [
    "저녁 과한 외출 계획"
  ],
  "contextHints": {
    "preferEveningBonding": true,
    "schoolHours": {
      "start": "08:30",
      "end": "17:30"
    }
  },
  "tagMapping": {
    "add": [
      "bonding",
      "structured_day"
    ],
    "remove": []
  },
  "weights": {
    "bonding": 1.4,
    "eveningBonding": 1.5,
    "play": 1,
    "outdoor": 0.9
  },
  "timeBias": {
    "morning": 1.1,
    "afternoon": 0.95,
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
        "activity": "빠른 아침 준비 루틴",
        "tags": [
          "care"
        ],
        "tip": "기저귀 갈기, 옷 입히기 순서를 간소화하세요."
      }
    },
    {
      "when": {
        "time": "07:00~07:30",
        "ifTagsAny": [
          "bonding"
        ]
      },
      "action": "insert",
      "item": {
        "time": "07:10",
        "activity": "아침 포옹 10초",
        "tags": [
          "bonding",
          "care"
        ],
        "tip": "하루의 시작에 짧은 포옹만으로도 안정감을 줍니다."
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
        "activity": "간단 아침(바나나·토스트)",
        "tags": [
          "meal"
        ],
        "tip": "출근 전 10분 식사라도 아이와 함께 하세요."
      }
    },
    {
      "when": {
        "time": "08:00~09:00",
        "ifTagsAny": [
          "bonding"
        ]
      },
      "action": "insert",
      "item": {
        "time": "08:10",
        "activity": "출근 전 5분 교감 놀이",
        "tags": [
          "bonding",
          "play"
        ],
        "tip": "출근 직전 포옹·책 읽기 한 편."
      }
    },
    {
      "when": {
        "time": "09:00~12:00"
      },
      "action": "insert",
      "item": {
        "time": "09:30",
        "activity": "돌봄 전환(조부모/보육교사 인계)",
        "tags": [
          "care"
        ],
        "tip": "간단한 메모나 사진으로 전달하세요."
      }
    },
    {
      "when": {
        "time": "12:00~13:00",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "12:20",
        "activity": "보육 상황 확인 메시지",
        "tags": [
          "care"
        ],
        "tip": "메신저로 아이 식사 여부를 간단히 확인."
      }
    },
    {
      "when": {
        "time": "17:00~18:00",
        "ifTagsAny": [
          "care"
        ]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "17:30",
        "activity": "퇴근길 영상통화 인사",
        "tags": [
          "bonding"
        ],
        "tip": "\"곧 엄마/아빠가 간다~!\"로 아이 안심시키기."
      }
    },
    {
      "when": {
        "time": "18:00~19:00",
        "ifTagsAny": [
          "meal"
        ]
      },
      "action": "insert",
      "item": {
        "time": "18:30",
        "activity": "가족 저녁 식사",
        "tags": [
          "meal",
          "bonding"
        ],
        "tip": "짧더라도 함께 식탁에 앉기."
      }
    },
    {
      "when": {
        "time": "19:00~20:00",
        "ifTagsAny": [
          "play"
        ]
      },
      "action": "insert",
      "item": {
        "time": "19:10",
        "activity": "퇴근 후 20분 집중 놀이",
        "tags": [
          "play",
          "bonding"
        ],
        "tip": "짧은 시간, 집중 100%의 교감 시간을 확보하세요."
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
        "activity": "책 한 권 읽고 잠들기",
        "tags": [
          "language",
          "bonding"
        ],
        "tip": "부모가 번갈아가며 하루를 마무리하세요."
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
        "activity": "영상으로 취침 인사하기",
        "tags": [
          "bonding"
        ],
        "tip": "야근 시 영상통화나 음성메시지로 \"잘 자\" 전달."
      }
    },
    {
      "when": {
        "time": "21:00~22:00"
      },
      "action": "insert",
      "item": {
        "time": "21:10",
        "activity": "내일 루틴 공유/체크",
        "tags": [
          "practical_life"
        ],
        "tip": "보호자 간 내일 일정·돌봄 계획 점검."
      }
    },
    {
      "when": {
        "time": "12:30~13:30"
      },
      "action": "insert",
      "item": {
        "time": "12:45",
        "activity": "점심 중간 안심 메시지 보내기",
        "tags": [
          "bonding",
          "language"
        ],
        "tip": "짧은 음성 또는 사진으로 \"지금 생각나\" 메시지를 전해보세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "eveningWindowShort",
      "then": "preferShortStoryAndHug"
    }
  ],
  "scheduleExamples": [
    {
      "time": "07:15",
      "activity": "아침 포옹",
      "tip": "매일 작은 연결."
    },
    {
      "time": "19:00",
      "activity": "가족 시간",
      "tip": "하루 나눔."
    }
  ],
  "gptHints": {
    "style": "실용·시간제약 고려",
    "do": [
      "짧고 질 높은 활동"
    ],
    "dont": [
      "복잡한 준비물"
    ],
    "lexicon": [
      "짧지만 꾸준히",
      "하루 나눔"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.35,
    "eveningBondingPresence": true,
    "outdoorPerDayMax": 1
  },
  "localization": {
    "tone": "따뜻하고 실용적",
    "honorific": true
  }
};
