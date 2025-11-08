import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  /// 현재 로그인한 유저 UID 가져오기
  String? get currentUserUid {
    return _auth.currentUser?.uid;
  }

  // ---------- utils ----------
  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }
  String _sanitizeCode(String raw) => raw.trim().toUpperCase();

  // ---------- sign up ----------
  // 성공: null, 실패: 에러 메시지
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    DateTime? dday,
    required String childName,
    required DateTime childBirthDate,
    String? childGender,
  }) async {
    UserCredential? cred;
    try {
      print('Firebase Auth 회원가입 시작: $email');
      
      // Firebase Auth 인스턴스 확인
      try {
        final authCheck = FirebaseAuth.instance;
        print('Firebase Auth 인스턴스 확인: ${authCheck.app.name}');
      } catch (e) {
        print('⚠️ Firebase Auth 인스턴스 확인 실패: $e');
        return 'Firebase Auth가 초기화되지 않았습니다.';
      }
      
      cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;
      print('Firebase Auth 회원가입 성공, UID: $uid');

      final code = _generateInviteCode();
      print('생성된 초대코드: $code');

      // 아이 나이 계산 (개월)
      final now = DateTime.now();
      int ageMonth = 0;
      if (childBirthDate.isBefore(now)) {
        ageMonth = ((now.year - childBirthDate.year) * 12) + 
                   (now.month - childBirthDate.month);
        if (now.day < childBirthDate.day) {
          ageMonth--;
        }
      }
      print('아이 나이: ${ageMonth}개월');

      // Firestore 작업을 batch로 묶어서 원자적으로 처리
      final batch = _db.batch();

      // users/{uid}
      final userRef = _db.collection('users').doc(uid);
      batch.set(userRef, {
        'name': name,
        'email': email,
        if (dday != null) 'dday': Timestamp.fromDate(dday),
        'spouseUid': null,
        'fatigue': 0,
        'inviteCode': code,
        'points': 100, // 회원가입 시 기본 포인트 100P 지급
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // codes/{code} -> { uid }
      final codeRef = _db.collection('codes').doc(code);
      batch.set(codeRef, {'uid': uid});

      // children/{uid} - 아이 정보 저장
      final childRef = _db.collection('children').doc(uid);
      batch.set(childRef, {
        'name': childName,
        'ageMonth': ageMonth,
        'birthDate': Timestamp.fromDate(childBirthDate),
        if (childGender != null) 'gender': childGender,
        'activeTags': [], // 초기 태그는 빈 배열
        'selectedPackages': [], // 초기 패키지는 빈 배열
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 모든 Firestore 작업을 한 번에 커밋
      await batch.commit();
      print('Firestore 모든 문서 생성 완료');

      print('회원가입 전체 프로세스 완료');
      return null;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      if (e.code == 'configuration-not-found') {
        return 'Firebase Authentication이 활성화되지 않았습니다. Firebase 콘솔에서 Authentication을 활성화하고 Email/Password 인증 방법을 활성화해주세요.';
      }
      if (e.code == 'email-already-in-use') return '이미 사용 중인 이메일입니다.';
      if (e.code == 'invalid-email') return '유효하지 않은 이메일 형식입니다.';
      if (e.code == 'weak-password') return '비밀번호가 너무 약합니다.';
      return '회원가입 실패: ${e.message}';
    } on FirebaseException catch (e) {
      print('FirebaseException: ${e.code} - ${e.message}');
      
      // Firestore 오류 발생 시 생성된 Auth 계정 삭제 시도
      if (cred != null && cred.user != null) {
        try {
          await cred.user!.delete();
          print('Firestore 오류로 인해 생성된 Auth 계정 삭제 완료');
        } catch (deleteError) {
          print('Auth 계정 삭제 실패 (무시): $deleteError');
        }
      }
      
      return 'Firestore 오류: ${e.message}';
    } catch (e, stackTrace) {
      print('예외 발생: $e');
      print('스택 트레이스: $stackTrace');
      
      // 예외 발생 시 생성된 Auth 계정 삭제 시도
      if (cred != null && cred.user != null) {
        try {
          await cred.user!.delete();
          print('예외 발생으로 인해 생성된 Auth 계정 삭제 완료');
        } catch (deleteError) {
          print('Auth 계정 삭제 실패 (무시): $deleteError');
        }
      }
      
      return '알 수 없는 오류가 발생했습니다: $e';
    }

  }

  // ---------- login ----------
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return '해당 이메일의 사용자가 존재하지 않습니다.';
      if (e.code == 'wrong-password') return '비밀번호가 올바르지 않습니다.';
      return '로그인 실패: ${e.message}';
    } catch (_) {
      return '알 수 없는 오류가 발생했습니다.';
    }
  }

  // ---------- link spouse by invite code ----------
  // 성공: null, 실패: 에러 메시지
  Future<String?> linkSpouseByInviteCode(String inviteCode) async {
    try {
      final me = _auth.currentUser;
      if (me == null) return '로그인이 필요합니다.';
      final myUid = me.uid;

      final code = _sanitizeCode(inviteCode);

      // 1) codes/{code} 에서 partnerUid 조회
      final snap = await _db.collection('codes').doc(code).get();
      if (!snap.exists) return '해당 초대코드를 가진 사용자가 없습니다.';

      final partnerUid = (snap.data()!['uid'] as String);
      if (partnerUid == myUid) return '본인 초대코드는 사용할 수 없습니다.';

      final myRef = _db.collection('users').doc(myUid);
      final partnerRef = _db.collection('users').doc(partnerUid);

      // 2) 규칙 요구: partner 문서에 spouseUid 최초 설정 + inviteCodeAttempt 포함
      final batch = _db.batch();
      batch.update(partnerRef, {
        'spouseUid': myUid,
        'inviteCodeAttempt': code,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // 3) 내 문서는 내가 쓰기 가능
      batch.update(myRef, {
        'spouseUid': partnerUid,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
      return null;
    } on FirebaseException catch (e) {
      return '연결 실패(${e.code})';
    } catch (e) {
      return '알 수 없는 오류가 발생했습니다: $e';
    }
  }

  // ---------- (옵션) 기존 유저 백필 ----------
  Future<void> backfillCodesOnce() async {
    final qs = await _db.collection('users').get();
    final batch = _db.batch();
    for (final d in qs.docs) {
      final code = (d.data()['inviteCode'] as String?)?.trim();
      if (code != null && code.isNotEmpty) {
        batch.set(_db.collection('codes').doc(code.toUpperCase()), {'uid': d.id});
      }
    }
    await batch.commit();
  }

  Future<void> updateEmotion(String emotion) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).update({
      'emotion': emotion,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateFatigue(int fatigue) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).update({
      'fatigue': fatigue,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateDday(DateTime? dday) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).update({
      'dday': dday != null ? Timestamp.fromDate(dday) : null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
