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
      
      // 이미 연동되어 있는지 확인 (race condition 방지)
      final myDoc = await myRef.get();
      final partnerDoc = await partnerRef.get();
      
      if (myDoc.exists) {
        final mySpouseUid = myDoc.data()?['spouseUid'] as String?;
        if (mySpouseUid != null && mySpouseUid.isNotEmpty) {
          return '이미 배우자와 연동되어 있습니다.';
        }
      }
      
      if (partnerDoc.exists) {
        final partnerSpouseUid = partnerDoc.data()?['spouseUid'] as String?;
        if (partnerSpouseUid != null && partnerSpouseUid.isNotEmpty) {
          return '상대방이 이미 다른 사용자와 연동되어 있습니다.';
        }
      }

      // 배우자 정보 가져오기 (이름 저장용) - 이미 위에서 조회했으므로 재사용
      final myName = myDoc.data()?['name'] as String?;
      final partnerName = partnerDoc.data()?['name'] as String?;

      // 공유 childId 결정: 먼저 가입한 사람의 UID를 사용 (createdAt 비교)
      final myCreatedAt = myDoc.data()?['createdAt'] as Timestamp?;
      final partnerCreatedAt = partnerDoc.data()?['createdAt'] as Timestamp?;
      final sharedChildId = (myCreatedAt != null && partnerCreatedAt != null && 
                             myCreatedAt.compareTo(partnerCreatedAt) < 0)
          ? myUid  // 내가 먼저 가입
          : partnerUid;  // 상대방이 먼저 가입 또는 동시

      // 나중에 가입한 사람의 UID (루틴 마이그레이션 대상)
      final otherChildId = sharedChildId == myUid ? partnerUid : myUid;

      // 2) 규칙 요구: partner 문서에 spouseUid 최초 설정 + inviteCodeAttempt 포함
      final batch = _db.batch();
      batch.update(partnerRef, {
        'spouseUid': myUid,
        'spouseName': myName,
        'sharedChildId': sharedChildId,  // 공유 childId 저장
        'inviteCodeAttempt': code,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // 3) 내 문서는 내가 쓰기 가능
      batch.update(myRef, {
        'spouseUid': partnerUid,
        'spouseName': partnerName,
        'sharedChildId': sharedChildId,  // 공유 childId 저장
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // 4) 나중에 가입한 사람의 기존 루틴을 sharedChildId로 마이그레이션
      String? migrationError;
      try {
        await _migrateRoutines(otherChildId, sharedChildId);
      } catch (e) {
        migrationError = '루틴 마이그레이션 실패: $e';
        print('❌ [AuthService] $migrationError');
      }
      
      // 5) children 문서도 마이그레이션 (패키지 정보 등)
      try {
        await _migrateChildrenDocument(otherChildId, sharedChildId);
      } catch (e) {
        if (migrationError != null) {
          migrationError = '$migrationError, children 문서 마이그레이션 실패: $e';
        } else {
          migrationError = 'children 문서 마이그레이션 실패: $e';
        }
        print('❌ [AuthService] $migrationError');
      }

      // 마이그레이션 실패 시 경고 반환 (연동은 성공)
      if (migrationError != null) {
        return '연동은 완료되었지만 일부 데이터 마이그레이션에 실패했습니다: $migrationError';
      }

      return null;
    } on FirebaseException catch (e) {
      return '연결 실패(${e.code})';
    } catch (e) {
      return '알 수 없는 오류가 발생했습니다: $e';
    }
  }

  // ---------- 루틴 마이그레이션 (연동 시 기존 루틴 병합) ----------
  /// 나중에 가입한 사람의 루틴을 sharedChildId로 마이그레이션
  /// 같은 날짜의 루틴이 있으면 items를 병합
  Future<void> _migrateRoutines(String fromChildId, String toChildId) async {
    try {
      print('🔄 [AuthService] 루틴 마이그레이션 시작: $fromChildId → $toChildId');
      
      // fromChildId로 시작하는 모든 루틴 문서 조회
      final routinesSnapshot = await _db
          .collection('routine_recommendations')
          .where('childId', isEqualTo: fromChildId)
          .get();

      if (routinesSnapshot.docs.isEmpty) {
        print('✅ [AuthService] 마이그레이션할 루틴 없음');
        return;
      }

      print('📦 [AuthService] 마이그레이션 대상 루틴: ${routinesSnapshot.docs.length}개');

      // Firestore 배치는 최대 500개 작업까지 가능하므로 분할 처리
      const maxBatchSize = 400; // 안전 마진을 두고 400개로 제한
      final allDocs = routinesSnapshot.docs;
      int mergedCount = 0;
      int migratedCount = 0;

      for (int i = 0; i < allDocs.length; i += maxBatchSize) {
        final batch = _db.batch();
        final batchDocs = allDocs.skip(i).take(maxBatchSize).toList();
        
        for (var doc in batchDocs) {
        final data = doc.data();
        final date = data['date'] as String?;
        if (date == null) continue;

        final recId = '${date}_$toChildId';
        final targetDocRef = _db.collection('routine_recommendations').doc(recId);
        final targetDoc = await targetDocRef.get();

        final fromItems = (data['items'] as List<dynamic>?) ?? [];
        
        if (targetDoc.exists) {
          // 같은 날짜의 루틴이 이미 있으면 병합
          final targetData = targetDoc.data()!;
          final targetItems = (targetData['items'] as List<dynamic>?) ?? [];
          
          // items 병합 (중복 시간 제거, 시간순 정렬)
          final mergedItems = _mergeRoutineItems(targetItems, fromItems);
          
          // 패키지도 병합 (중복 제거)
          final targetPackages = (targetData['appliedPackages'] as List<dynamic>?) ?? [];
          final fromPackages = (data['appliedPackages'] as List<dynamic>?) ?? [];
          final mergedPackages = <String>{};
          mergedPackages.addAll(targetPackages.map((e) => e.toString()));
          mergedPackages.addAll(fromPackages.map((e) => e.toString()));
          
          batch.update(targetDocRef, {
            'items': mergedItems,
            'appliedPackages': mergedPackages.toList(),
            'selectedPackages': mergedPackages.toList(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          mergedCount++;
          print('🔄 [AuthService] 루틴 병합: $date (${targetItems.length} + ${fromItems.length} → ${mergedItems.length})');
        } else {
          // 같은 날짜의 루틴이 없으면 그대로 복사
          batch.set(targetDocRef, {
            ...data,
            'childId': toChildId,  // childId 변경
            'updatedAt': FieldValue.serverTimestamp(),
          });
          migratedCount++;
          print('📦 [AuthService] 루틴 마이그레이션: $date (${fromItems.length}개)');
        }

          // 원본 문서 삭제
          batch.delete(doc.reference);
        }

        await batch.commit();
        print('✅ [AuthService] 배치 ${(i ~/ maxBatchSize) + 1} 완료: ${batchDocs.length}개 처리');
      }
      
      print('✅ [AuthService] 루틴 마이그레이션 완료: 병합 $mergedCount개, 이동 $migratedCount개');
    } catch (e) {
      print('❌ [AuthService] 루틴 마이그레이션 실패: $e');
      // 마이그레이션 실패해도 연동은 성공으로 처리
    }
  }

  /// 루틴 items 병합 (같은 시간의 항목은 유지, 나머지는 시간순 정렬)
  List<Map<String, dynamic>> _mergeRoutineItems(
    List<dynamic> targetItems,
    List<dynamic> fromItems,
  ) {
    // 시간을 분으로 변환하는 함수
    int timeToMinutes(String timeStr) {
      final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
      if (match == null) return 0;
      final hour = int.tryParse(match.group(1) ?? '') ?? 0;
      final minute = int.tryParse(match.group(2) ?? '') ?? 0;
      return hour * 60 + minute;
    }

    // Map으로 변환 (시간을 키로 사용)
    final itemsMap = <String, Map<String, dynamic>>{};
    
    // 기존 items 추가
    for (var item in targetItems) {
      final time = (item['time'] ?? '').toString();
      if (time.isNotEmpty) {
        itemsMap[time] = Map<String, dynamic>.from(item);
      }
    }
    
    // 새로운 items 추가 (같은 시간이면 덮어쓰지 않음 - 기존 것 유지)
    for (var item in fromItems) {
      final time = (item['time'] ?? '').toString();
      if (time.isNotEmpty && !itemsMap.containsKey(time)) {
        itemsMap[time] = Map<String, dynamic>.from(item);
      }
    }
    
    // 시간순으로 정렬
    final merged = itemsMap.values.toList();
    merged.sort((a, b) {
      final aTime = timeToMinutes((a['time'] ?? '').toString());
      final bTime = timeToMinutes((b['time'] ?? '').toString());
      return aTime.compareTo(bTime);
    });
    
    return merged;
  }

  // ---------- children 문서 마이그레이션 (연동 시) ----------
  /// 나중에 가입한 사람의 children 문서 정보를 sharedChildId 문서로 병합
  Future<void> _migrateChildrenDocument(String fromChildId, String toChildId) async {
    try {
      print('🔄 [AuthService] children 문서 마이그레이션 시작: $fromChildId → $toChildId');
      
      final fromDoc = await _db.collection('children').doc(fromChildId).get();
      final toDoc = await _db.collection('children').doc(toChildId).get();
      
      if (!fromDoc.exists) {
        print('✅ [AuthService] 마이그레이션할 children 문서 없음');
        return;
      }
      
      final fromData = fromDoc.data()!;
      
      if (toDoc.exists) {
        // 기존 문서가 있으면 병합
        final toData = toDoc.data()!;
        
        // 패키지 병합 (중복 제거)
        final fromPackages = (fromData['selectedPackages'] as List<dynamic>?) ?? [];
        final toPackages = (toData['selectedPackages'] as List<dynamic>?) ?? [];
        final mergedPackages = <String>{};
        mergedPackages.addAll(toPackages.map((e) => e.toString()));
        mergedPackages.addAll(fromPackages.map((e) => e.toString()));
        
        // 태그 병합
        final fromTags = (fromData['activeTags'] as List<dynamic>?) ?? [];
        final toTags = (toData['activeTags'] as List<dynamic>?) ?? [];
        final mergedTags = <String>{};
        mergedTags.addAll(toTags.map((e) => e.toString()));
        mergedTags.addAll(fromTags.map((e) => e.toString()));
        
        // 업데이트 (중요한 정보는 toData 우선, 패키지와 태그는 병합)
        await _db.collection('children').doc(toChildId).update({
          'selectedPackages': mergedPackages.toList(),
          'activeTags': mergedTags.toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        print('✅ [AuthService] children 문서 병합 완료: 패키지 ${mergedPackages.length}개, 태그 ${mergedTags.length}개');
      } else {
        // 기존 문서가 없으면 그대로 복사 (childId만 변경)
        await _db.collection('children').doc(toChildId).set({
          ...fromData,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('✅ [AuthService] children 문서 마이그레이션 완료');
      }
    } catch (e) {
      print('❌ [AuthService] children 문서 마이그레이션 실패: $e');
      // 마이그레이션 실패해도 연동은 성공으로 처리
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
