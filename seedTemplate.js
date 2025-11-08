import admin from "firebase-admin";

admin.initializeApp();

const db = admin.firestore();

async function seedRoutineTemplate() {
  const docRef = db.collection("routine_templates").doc("12_18m");
  await docRef.set({
    ageMin: 12,
    ageMax: 18,
    baseRoutine: [
      { slot: "07:00", activity: "기상", tags: ["care"] },
      { slot: "08:00", activity: "아침 식사", tags: ["meal"] },
      { slot: "09:00", activity: "놀이", tags: ["play"] },
      { slot: "10:00", activity: "낮잠", tags: ["sleep"] },
      { slot: "12:00", activity: "점심", tags: ["meal"] },
      { slot: "13:00", activity: "산책", tags: ["outdoor"] },
      { slot: "15:00", activity: "책 읽기", tags: ["language"] },
      { slot: "19:30", activity: "취침 준비", tags: ["sleep"] }
    ]
  });
  console.log("✅ routine_templates/12_18m 생성 완료!");
  process.exit(0);
}

seedRoutineTemplate();
