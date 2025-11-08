/**
 * 루틴 관련 HTTP 핸들러
 */
const {onRequest} = require('firebase-functions/v2/https');
const {db} = require('../config/db');
const admin = require('firebase-admin');

/**
 * CORS 헤더 설정 헬퍼
 */
function setCorsHeaders(res) {
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

/**
 * 루틴 체크 + 포인트 적립 핸들러
 */
exports.checkRoutine = onRequest(
  {
    cors: true,
    region: 'asia-northeast3',
  },
  async (req, res) => {
    setCorsHeaders(res);

    if (req.method === 'OPTIONS') return res.status(204).send('');

    try {
      const {recId, time, completed, userId} = req.body;
      if (!recId || !userId) {
        return res.status(400).json({error: 'recId and userId are required'});
      }

      const userRef = db.collection('users').doc(userId);
      const userDoc = await userRef.get();

      if (!userDoc.exists) {
        return res.status(404).json({error: 'user not found'});
      }

      const user = userDoc.data();
      const newPoints = (user.points || 0) + (completed ? 10 : 0);

      await userRef.update({points: newPoints});
      await db.collection('routine_logs').add({
        recId,
        time,
        completed,
        userId,
        completedAt: admin.firestore.FieldValue.serverTimestamp(),
        point: completed ? 10 : 0,
      });

      res.json({ok: true, addedPoint: completed ? 10 : 0, totalPoints: newPoints});
    } catch (err) {
      console.error('🔥 checkRoutine error:', err);
      res.status(500).json({error: err.message});
    }
  }
);

