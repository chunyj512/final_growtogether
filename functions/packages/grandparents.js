module.exports = {
  "id": "grandparents",
  "name": "조부모 돌봄 팩",
  "category": "생활 & 상황 맞춤",
  "ageRange": {
    "min": 12,
    "max": 60
  },
  "philosophy": "세대 간 교감과 안전한 활동.",
  "description": "조부모님께 아이 돌봄 시 안전하고 따뜻하게 대화하고 놀이하실 수 있도록 안내하는 팩입니다.",
  "goals": [
    "안전",
    "느린 리듬",
    "대화·이야기 공유"
  ],
  "contraindications": [
    "복잡한 준비물",
    "빠른 이동"
  ],
  "contextHints": {
    "preferMorningSelfPlay": false
  },
  "tagMapping": {
    "add": [
      "storytelling",
      "gentle_outdoor"
    ],
    "remove": [
      "high_intensity"
    ]
  },
  "weights": {
    "gentle_outdoor": 1.2,
    "storytelling": 1.4,
    "play": 1
  },
  "timeBias": {
    "morning": 1.05,
    "afternoon": 1.1,
    "evening": 0.95
  },
  "overrides": [
    {
      "when": {
        "time": "07:00~08:00",
        "ifTagsAny": ["care"]
      },
      "action": "insert",
      "item": {
        "time": "07:15",
        "activity": "조부모님께 인사 루틴 공유하기",
        "tags": ["bonding", "care"],
        "tip": "\"아침에 일어나면 포근하게 안아주시고 따뜻한 인사를 해주세요.\"라고 말씀드리세요."
      }
    },
    {
      "when": {
        "time": "08:00~09:00",
        "ifTagsAny": ["meal"]
      },
      "action": "insert",
      "item": {
        "time": "08:30",
        "activity": "조부모님께 식사 안전 수칙 전달",
        "tags": ["meal", "care"],
        "tip": "\"뜨거운 음식은 미리 식히고, 새로운 음식은 조금씩 시도해주세요.\"라고 안내하세요."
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
        "activity": "전래 놀이 제안 공유",
        "tags": ["play", "bonding"],
        "tip": "\"산토끼\", \"곰 세 마리\" 같은 동요를 함께 불러주시면 좋다고 알려드리세요."
      }
    },
    {
      "when": {
        "time": "10:00~11:00",
        "ifTagsAny": ["language"]
      },
      "action": "insert",
      "item": {
        "time": "10:40",
        "activity": "조부모님께 대화법 안내",
        "tags": ["language", "bonding"],
        "tip": "\"부드럽게 말하고, 아이가 말할 때는 꼭 들어주세요.\"라고 전달하세요."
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
        "activity": "점심 시간 대화 안내",
        "tags": ["bonding", "meal"],
        "tip": "\"식사 중엔 '잘 먹네~' 같은 긍정적인 표현을 해주세요.\"라고 말씀드리세요."
      }
    },
    {
      "when": {
        "time": "13:00~14:00",
        "ifTagsAny": ["sleep"]
      },
      "action": "insert",
      "item": {
        "time": "13:20",
        "activity": "낮잠 루틴 설명 공유",
        "tags": ["sleep", "bonding"],
        "tip": "\"낮잠 전에는 밝은 불을 끄고 자장가를 불러주세요.\"라고 알려드리세요."
      }
    },
    {
      "when": {
        "time": "14:00~15:00",
        "ifTagsAny": ["play"]
      },
      "action": "insert",
      "item": {
        "time": "14:30",
        "activity": "놀이 안전 주의사항 전달",
        "tags": ["care", "sensory"],
        "tip": "\"작은 부품이 있는 장난감은 피해주세요.\"라고 안내하세요."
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
        "activity": "책 읽어주는 시간 안내",
        "tags": ["language"],
        "tip": "\"천천히, 익숙한 억양으로 책을 읽어주세요.\"라고 전달하세요."
      }
    },
    {
      "when": {
        "time": "16:00~17:00",
        "ifTagsAny": ["outdoor"]
      },
      "action": "insert",
      "item": {
        "time": "16:30",
        "activity": "산책 시 안전 가이드 전달",
        "tags": ["outdoor", "care"],
        "tip": "\"유모차 안전벨트를 꼭 채워주시고, 햇살이 강하면 모자를 씌워주세요.\"라고 알려드리세요."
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
        "activity": "저녁 시간 루틴 전달",
        "tags": ["meal", "bonding"],
        "tip": "\"저녁은 너무 늦지 않게, 6시 전후가 좋아요.\"라고 말씀드리세요."
      }
    },
    {
      "when": {
        "time": "18:00~19:00",
        "ifTagsAny": ["care"]
      },
      "action": "insert",
      "item": {
        "time": "18:20",
        "activity": "목욕·위생 관리 안내",
        "tags": ["care"],
        "tip": "\"미끄럽지 않게 조심하시고, 물온도는 손목으로 확인해주세요.\"라고 전달하세요."
      }
    },
    {
      "when": {
        "time": "19:00~20:00",
        "ifTagsAny": ["sleep"]
      },
      "action": "replace_or_insert",
      "item": {
        "time": "19:30",
        "activity": "취침 전 정서 안정법 공유",
        "tags": ["sleep", "bonding"],
        "tip": "\"잠자리에서는 조용히 이야기하고, 등을 살살 두드려주세요.\"라고 안내하세요."
      }
    },
    {
      "when": {
        "time": "12:30~13:30"
      },
      "action": "insert",
      "item": {
        "time": "13:05",
        "activity": "사진 앨범 함께 넘기기",
        "tags": ["storytelling", "bonding"],
        "tip": "옛날 사진을 보여주며 아이가 질문하면 짧게 답해 주세요."
      }
    }
  ],
  "dynamicRules": [
    {
      "if": "weatherBad",
      "then": "swapOutdoorToIndoorStory"
    }
  ],
  "scheduleExamples": [
    {
      "time": "09:00",
      "activity": "천천히 산책",
      "tip": "안전 우선."
    },
    {
      "time": "11:00",
      "activity": "옛날 이야기",
      "tip": "사진 함께 보기."
    }
  ],
  "gptHints": {
    "style": "안전·따뜻",
    "do": [
      "천천히",
      "쉬운 준비"
    ],
    "dont": [
      "격한 활동"
    ],
    "lexicon": [
      "옛이야기",
      "차분히"
    ]
  },
  "kpiSignals": {
    "diversityTarget": 0.35,
    "eveningBondingPresence": false,
    "outdoorPerDayMax": 1
  },
  "localization": {
    "tone": "따뜻하고 차분",
    "honorific": true
  }
};
