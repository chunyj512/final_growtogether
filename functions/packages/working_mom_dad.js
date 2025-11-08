module.exports = {
  "id": "working_mom_dad",
  "name": "워킹맘&대디 팩",
  "category": "생활 & 상황 맞춤",
  "ageRange": {
    "min": 12,
    "max": 48
  },
  "philosophy": "퇴근 후 짧은 시간의 고밀도 교감.",
  "goals": [
    "고품질 집중 시간",
    "취침 전 안정"
  ],
  "contraindications": [
    "늦은 강도 높은 활동"
  ],
  "contextHints": {
    "preferEveningBonding": true
  },
  "tagMapping": {
    "add": [
      "focus_play",
      "bonding"
    ],
    "remove": []
  },
  "weights": {
    "focus_play": 1.5,
    "bonding": 1.4,
    "sleep": 1.1
  },
  "timeBias": {
    "evening": 1.25,
    "morning": 1,
    "afternoon": 0.9
  },
  "overrides": [
    {
      "when": {
        "time": "18:00~20:30"
      },
      "action": "replace_or_insert",
      "item": {
        "time": "19:40",
        "activity": "집중 놀이(책/블록)",
        "tags": [
          "focus_play",
          "bonding"
        ],
        "tip": "화면 치우고 집중."
      }
    },
    {
      "when": {
        "time": "20:00~21:00"
      },
      "action": "insert",
      "item": {
        "time": "20:30",
        "activity": "수면 준비(조명 낮추기)",
        "tags": [
          "sleep"
        ],
        "tip": "동일한 절차 유지."
      }
    },
    {
      "when": {
        "time": "07:00~08:00",
        "ifTagsAny": [
          "bonding"
        ]
      },
      "action": "insert",
      "item": {
        "time": "07:20",
        "activity": "출근 전 미니 사진 타임",
        "tags": [
          "bonding",
          "focus_play"
        ],
        "tip": "출근 전에 아이와 함께 셀카를 찍으며 오늘 떠날 때도 연결감을 남겨두세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "eveningWindowShort",
      "then": "skipOutdoorAfter18"
    }
  ],
  "scheduleExamples": [
    {
      "time": "19:40",
      "activity": "집중 놀이",
      "tip": "짧아도 깊게."
    },
    {
      "time": "20:30",
      "activity": "수면 준비",
      "tip": "규칙 유지."
    }
  ],
  "gptHints": {
    "style": "간결·집중",
    "do": [
      "화면 배제",
      "짧은 활동"
    ],
    "dont": [
      "장거리 외출"
    ],
    "lexicon": [
      "집중",
      "짧고 깊게"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.3,
    "eveningBondingPresence": true,
    "outdoorPerDayMax": 0
  },
  "localization": {
    "tone": "따뜻하고 실용적",
    "honorific": true
  }
};
