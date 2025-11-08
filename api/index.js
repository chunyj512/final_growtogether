/**
 * Firebase Functions 엔트리 포인트
 * 각 기능별 핸들러를 모듈로 분리하여 관리
 */

// 루틴 관련 핸들러
const routineHandlers = require('./handlers/routineHandler');
exports.recommendRoutine = routineHandlers.recommendRoutine;
exports.checkRoutine = routineHandlers.checkRoutine;

// 일기 관련 핸들러
const diaryHandlers = require('./handlers/diaryHandler');
exports.generateDiary = diaryHandlers.generateDiary;

// OpenAI 프록시 핸들러
const openaiHandlers = require('./handlers/openaiHandler');
exports.openaiChat = openaiHandlers.openaiChat;
