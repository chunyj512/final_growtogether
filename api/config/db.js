/**
 * Firebase Admin 초기화 및 DB 설정
 */
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

module.exports = { db };

