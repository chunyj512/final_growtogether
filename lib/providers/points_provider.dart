import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PointsProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  int _points = 0;
  bool _isLoading = false;
  StreamSubscription<DocumentSnapshot>? _pointsSubscription;

  int get points => _points;
  bool get isLoading => _isLoading;

  PointsProvider() {
    _initializePoints();
  }

  /// 포인트 초기화 및 실시간 리스너 설정
  Future<void> _initializePoints() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      // 초기 포인트 로드
      final userDoc = await _db.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        _points = (userDoc.data()?['points'] as int?) ?? 0;
      }

      // 실시간 리스너 설정
      _pointsSubscription = _db
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.exists) {
          final newPoints = (snapshot.data()?['points'] as int?) ?? 0;
          if (_points != newPoints) {
            _points = newPoints;
            notifyListeners();
          }
        }
      });

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ [PointsProvider] 포인트 초기화 실패: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 포인트 새로고침
  Future<void> refreshPoints() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = await _db.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        _points = (userDoc.data()?['points'] as int?) ?? 0;
        notifyListeners();
      }
    } catch (e) {
      print('❌ [PointsProvider] 포인트 새로고침 실패: $e');
    }
  }

  /// 포인트 히스토리 가져오기
  Future<List<Map<String, dynamic>>> getPointsHistory({
    int limit = 50,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    try {
      // 루틴 완료로 인한 포인트 적립 내역
      final routineLogsSnapshot = await _db
          .collection('routine_logs')
          .where('userId', isEqualTo: user.uid)
          .where('completed', isEqualTo: true)
          .orderBy('completedAt', descending: true)
          .limit(limit)
          .get();

      // 일기 생성으로 인한 포인트 차감 내역
      final pointLogsSnapshot = await _db
          .collection('point_logs')
          .where('userId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      // 두 리스트를 합치고 시간순으로 정렬
      final List<Map<String, dynamic>> allHistory = [];

      // 루틴 완료 내역 추가
      for (var doc in routineLogsSnapshot.docs) {
        final data = doc.data();
        allHistory.add({
          'id': doc.id,
          'type': 'earn',
          'point': data['point'] as int? ?? 0,
          'time': data['time'] as String? ?? '',
          'description': '${data['time'] ?? ''} 루틴 완료',
          'createdAt': data['completedAt'] as Timestamp?,
        });
      }

      // 포인트 차감 내역 추가
      for (var doc in pointLogsSnapshot.docs) {
        final data = doc.data();
        allHistory.add({
          'id': doc.id,
          'type': data['type'] as String? ?? 'spend',
          'point': data['point'] as int? ?? 0,
          'description': data['description'] as String? ?? '포인트 사용',
          'createdAt': data['createdAt'] as Timestamp?,
        });
      }

      // 시간순으로 정렬 (최신순)
      allHistory.sort((a, b) {
        final aTime = a['createdAt'] as Timestamp?;
        final bTime = b['createdAt'] as Timestamp?;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      // limit만큼만 반환
      return allHistory.take(limit).toList();
    } catch (e) {
      print('❌ [PointsProvider] 포인트 히스토리 조회 실패: $e');
      return [];
    }
  }

  /// 포인트 차감
  /// 
  /// 입력:
  /// - amount: 차감할 포인트 양
  /// 
  /// 출력(Map):
  /// - success: 성공 여부
  /// - newPoints: 차감 후 포인트
  /// - message: 메시지
  Future<Map<String, dynamic>> subtractPoints(int amount) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return {
        'success': false,
        'message': '로그인이 필요합니다.',
      };
    }

    if (amount <= 0) {
      return {
        'success': false,
        'message': '차감할 포인트는 0보다 커야 합니다.',
      };
    }

    try {
      final userRef = _db.collection('users').doc(user.uid);
      final userDoc = await userRef.get();

      if (!userDoc.exists) {
        return {
          'success': false,
          'message': '사용자를 찾을 수 없습니다.',
        };
      }

      final currentPoints = (userDoc.data()?['points'] as int?) ?? 0;
      
      if (currentPoints < amount) {
        return {
          'success': false,
          'message': '포인트가 부족합니다. (보유: ${currentPoints}P, 필요: ${amount}P)',
          'currentPoints': currentPoints,
          'requiredPoints': amount,
        };
      }

      final newPoints = currentPoints - amount;
      await userRef.update({'points': newPoints});

      // 포인트 차감 히스토리 기록
      await _db.collection('point_logs').add({
        'userId': user.uid,
        'type': 'spend', // 'earn' 또는 'spend'
        'point': -amount, // 차감은 음수로 저장
        'description': '일기 생성',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 로컬 상태 업데이트 (리스너가 자동으로 업데이트하지만 명시적으로도 업데이트)
      _points = newPoints;
      notifyListeners();

      print('✅ [PointsProvider] 포인트 차감 성공: ${amount}P (${currentPoints}P → ${newPoints}P)');

      return {
        'success': true,
        'newPoints': newPoints,
        'subtractedAmount': amount,
        'message': '포인트가 차감되었습니다.',
      };
    } catch (e) {
      print('❌ [PointsProvider] 포인트 차감 실패: $e');
      return {
        'success': false,
        'message': '포인트 차감 중 오류가 발생했습니다: ${e.toString()}',
      };
    }
  }

  @override
  void dispose() {
    _pointsSubscription?.cancel();
    super.dispose();
  }
}

