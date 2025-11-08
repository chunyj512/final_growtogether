"use strict";
/**
 * recommendRoutineV2 - 일정 추천 엔진 v2 (Template → Tag Pool 구조)
 */
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.recommendRoutineV2 = void 0;
const https_1 = require("firebase-functions/v2/https");
const params_1 = require("firebase-functions/params");
const admin = __importStar(require("firebase-admin"));
const overrides_js_1 = require("./lib/overrides.js");
const validators_js_1 = require("./lib/validators.js");
if (!admin.apps.length)
    admin.initializeApp();
const db = admin.firestore();
const OPENAI_API_KEY_SECRET = (0, params_1.defineSecret)('OPENAI_API_KEY');
function pickRhythm(child) {
    const sleepPattern = child.sleepPattern || 'regular';
    if (sleepPattern === 'early')
        return 'active_morning';
    if (sleepPattern === 'late')
        return 'evening_gentle';
    const rand = Math.random();
    if (rand < 0.5)
        return 'balanced';
    if (rand < 0.8)
        return 'active_morning';
    return 'evening_gentle';
}
exports.recommendRoutineV2 = (0, https_1.onRequest)({
    cors: true,
    region: 'asia-northeast3',
    secrets: [OPENAI_API_KEY_SECRET],
}, async (req, res) => {
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    if (req.method === 'OPTIONS') {
        res.status(204).send('');
        return;
    }
    try {
        const { childId, date } = req.body;
        if (!childId || !date) {
            res.status(400).json({ error: 'childId and date are required' });
            return;
        }
        console.debug(`[recommendRoutineV2] 시작: childId=${childId}, date=${date}`);
        // 1) Child 로드
        const childSnap = await db.collection('children').doc(childId).get();
        if (!childSnap.exists) {
            res.status(404).json({ error: 'child not found' });
            return;
        }
        const child = childSnap.data();
        console.debug(`[recommendRoutineV2] child 로드: ageMonth=${child.ageMonth || child.ageInMonths}, sleepPattern=${child.sleepPattern}`);
        const rhythm = child.rhythmType || pickRhythm(child);
        const age = child.ageInMonths || child.ageMonth || 12;
        const selected = child.selectedPackages || [];
        console.debug(`[recommendRoutineV2] 선택된 리듬: ${rhythm}, 나이: ${age}개월`);
        // 2) Template v2 로드
        let template = null;
        const tmplSnap = await db
            .collection('routine_templates_v2')
            .where('ageMin', '<=', age)
            .where('ageMax', '>=', age)
            .where('rhythmType', '==', rhythm)
            .limit(1)
            .get();
        if (!tmplSnap.empty) {
            template = tmplSnap.docs[0].data();
            (0, validators_js_1.assertTemplateV2)(template);
            console.debug(`[recommendRoutineV2] 템플릿 사용: ${tmplSnap.docs[0].id}`);
        }
        else {
            // Fallback: 리듬 타입 없이 검색
            const fallbackSnap = await db
                .collection('routine_templates_v2')
                .where('ageMin', '<=', age)
                .where('ageMax', '>=', age)
                .limit(1)
                .get();
            if (!fallbackSnap.empty) {
                template = fallbackSnap.docs[0].data();
                (0, validators_js_1.assertTemplateV2)(template);
                console.debug(`[recommendRoutineV2] 기본 템플릿 사용: ${fallbackSnap.docs[0].id}`);
            }
        }
        if (!template) {
            res.status(404).json({ error: 'template not found' });
            return;
        }
        // 3) Slots 초기화 (timeBlocks 기반)
        const slots = template.timeBlocks.map((b) => ({
            time: b.time,
            tags: b.tags,
            activity: null,
            __source: 'template',
        }));
        console.debug(`[recommendRoutineV2] 슬롯 초기화: ${slots.length}개`);
        // 4) Package overrides 적용
        const overrides = [];
        for (const id of selected) {
            const p = await db.collection('packages').doc(id).get();
            if (p.exists) {
                const pkgData = p.data();
                const ov = (pkgData?.overrides ?? []);
                overrides.push(...ov);
            }
        }
        console.debug(`[recommendRoutineV2] 패키지 오버라이드: ${overrides.length}개`);
        (0, overrides_js_1.applyOverrides)(slots, overrides);
        // 5) Fallbacks 채우기
        (0, overrides_js_1.fillFallbacks)(slots, template.fallbackActivities);
        console.debug(`[recommendRoutineV2] Fallback 적용 완료`);
        // 6) 정렬 (시간순, package 우선)
        slots.sort((a, b) => {
            const aPriority = a.__source === 'package' ? 0 : 1;
            const bPriority = b.__source === 'package' ? 0 : 1;
            if (aPriority !== bPriority)
                return aPriority - bPriority;
            return a.time < b.time ? -1 : a.time > b.time ? 1 : 0;
        });
        // 7) 최종 아이템 형식으로 변환
        const items = slots
            .filter(s => s.activity) // activity가 있는 것만
            .map(s => ({
            time: s.time,
            activity: s.activity,
            tip: s.tip || '',
            tags: s.tags,
        }));
        // 8) Firestore에 저장
        const recId = `${date}_${childId}`;
        await db.collection('routine_recommendations').doc(recId).set({
            childId,
            date,
            items,
            appliedPackages: selected,
            rhythm,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        console.debug(`[recommendRoutineV2] 저장 완료: ${recId}, 아이템: ${items.length}개`);
        res.json({
            recId,
            appliedPackages: selected,
            rhythm,
            age,
            generatedAt: new Date().toISOString(),
            routine: items,
        });
    }
    catch (error) {
        console.error('[recommendRoutineV2] 에러:', error);
        res.status(500).json({ error: error.message ?? 'internal error' });
    }
});
//# sourceMappingURL=recommendRoutineV2.js.map