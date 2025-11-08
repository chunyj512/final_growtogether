module.exports = {
  "id": "development_delay",
  "name": "발달 지연 케어 팩",
  "category": "문제 해결",
  "ageRange": {
    "min": 6,
    "max": 48
  },
  "philosophy": "영역별(언어·인지·운동·감각) 맞춤 자극, 과제 난이도 조절.",
  "description": "언어·운동·감각 발달이 느린 아이를 위한 맞춤 루틴. 작은 성공을 반복하며 성장을 돕습니다.",
  "goals": [
    "영역별 점진 향상",
    "성취 경험"
  ],
  "contraindications": [
    "과도한 난이도 상승",
    "비교/비난"
  ],
  "contextHints": {
    "preferMorningTherapyLike": true
  },
  "tagMapping": {
    "add": [
      "lang_dev",
      "cog_dev",
      "motor_dev",
      "sensory_dev"
    ],
    "remove": []
  },
  "weights": {
    "lang_dev": 1.3,
    "cog_dev": 1.25,
    "motor_dev": 1.25,
    "sensory_dev": 1.2
  },
  "timeBias": {
    "morning": 1.15,
    "afternoon": 1.1,
    "evening": 0.95
  },
  "overrides": [
    {
      "when": {
        "time": "06:30~07:30",
        "ifTagsAny": ["care"]
      },
      "action": "insert",
      "item": {
        "time": "06:50",
        "activity": "아침 눈맞춤 + 이름 불러주기",
        "tags": ["bonding", "language"],
        "tip": "아이의 이름을 부드럽게 여러 번 불러주세요. 반응이 없더라도 웃으며 기다립니다."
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
        "activity": "식사 전 손 동작 유도",
        "tags": ["fine_motor", "practical_life"],
        "tip": "\"이 손으로 젓가락 잡아볼까?\"처럼 손 움직임을 유도하세요."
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
        "activity": "감각 자극 놀이(비누 거품, 쌀놀이)",
        "tags": ["play", "sensory"],
        "tip": "비누 거품을 손끝으로 터뜨리게 하며 촉각 반응을 자극하세요."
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
        "activity": "소리 탐색 놀이",
        "tags": ["sensory", "language"],
        "tip": "종이 부스럭, 종소리 등 다양한 소리를 들려주세요. \"이건 어떤 소리일까?\" 묻기."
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
        "activity": "단어 반복 듣기",
        "tags": ["language", "bonding"],
        "tip": "짧은 단어(예: \"엄마\", \"공\")를 천천히 반복해서 말해줍니다."
      }
    },
    {
      "when": {
        "time": "11:30~12:30",
        "ifTagsAny": ["meal"]
      },
      "action": "insert",
      "item": {
        "time": "11:50",
        "activity": "손으로 먹기 유도",
        "tags": ["fine_motor", "meal"],
        "tip": "손가락으로 음식 조각을 집어 먹게 하세요. 감각 통합 훈련에 도움됩니다."
      }
    },
    {
      "when": {
        "time": "13:00~14:00",
        "ifTagsAny": ["outdoor"]
      },
      "action": "insert",
      "item": {
        "time": "13:20",
        "activity": "균형 감각 훈련(걷기·기기)",
        "tags": ["gross_motor", "outdoor"],
        "tip": "잔디 위에서 맨발로 걷기나 낮은 계단 오르내리기를 시도하세요."
      }
    },
    {
      "when": {
        "time": "14:00~15:00",
        "ifTagsAny": ["play"]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "14:30",
        "activity": "손-눈 협응 놀이(공 굴리기)",
        "tags": ["fine_motor", "bonding"],
        "tip": "공을 굴리고 받는 반복 동작으로 시각·운동 협응을 강화합니다."
      }
    },
    {
      "when": {
        "time": "15:00~16:00",
        "ifTagsAny": ["language"]
      },
      "action": "insert",
      "item": {
        "time": "15:20",
        "activity": "그림 속 사물 가리키기",
        "tags": ["language", "sensory"],
        "tip": "책 속 그림을 가리키며 \"이건 뭐야?\" 대신 \"이건 ○○야\"라고 명명해 주세요."
      }
    },
    {
      "when": {
        "time": "16:00~17:00",
        "ifTagsAny": ["play"]
      },
      "action": "insert",
      "item": {
        "time": "16:30",
        "activity": "리듬감 자극(박수 맞추기)",
        "tags": ["play", "sensory"],
        "tip": "\"짝짝짝\" 리듬에 맞춰 박수를 함께 치세요."
      }
    },
    {
      "when": {
        "time": "17:00~18:00",
        "ifTagsAny": ["meal"]
      },
      "action": "insert",
      "item": {
        "time": "17:40",
        "activity": "냄새로 음식 맞추기",
        "tags": ["sensory", "meal"],
        "tip": "과일, 반찬 냄새를 맡게 하며 \"이건 무슨 냄새일까?\" 질문하세요."
      }
    },
    {
      "when": {
        "time": "18:30~19:30",
        "ifTagsAny": ["care"]
      },
      "action": "insert",
      "item": {
        "time": "18:45",
        "activity": "목욕 중 물 감각 자극",
        "tags": ["care", "sensory"],
        "tip": "물줄기를 손으로 만지게 하며 따뜻함을 느끼게 해주세요."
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
        "activity": "하루 감각 피드백 대화",
        "tags": ["bonding", "sleep"],
        "tip": "\"오늘 물놀이 했었지?\", \"따뜻했지?\"처럼 감각 경험을 말로 되짚어주세요."
      }
    },
    {
      "when": {
        "time": "18:00~19:00",
        "ifTagsAny": ["care"]
      },
      "action": "insert",
      "item": {
        "time": "18:10",
        "activity": "저녁 전 스트레칭 놀이",
        "tags": ["motor_dev", "sensory"],
        "tip": "벽을 짚고 까치발 올리기 같은 간단한 신체 늘이기를 천천히 따라 하게 하세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "fatigueHigh",
      "then": "reduceIntensityAndAddRest"
    }
  ],
  "scheduleExamples": [
    {
      "time": "09:30",
      "activity": "언어 활동",
      "tip": "반복·칭찬."
    },
    {
      "time": "14:30",
      "activity": "운동 활동",
      "tip": "작은 성공 축하."
    }
  ],
  "gptHints": {
    "style": "구체·격려",
    "do": [
      "짧은 과제",
      "난이도 단계"
    ],
    "dont": [
      "비교"
    ],
    "lexicon": [
      "작은 성공",
      "단계적"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.4,
    "eveningBondingPresence": true,
    "outdoorPerDayMax": 1
  },
  "localization": {
    "tone": "따뜻하고 격려",
    "honorific": true
  }
};
