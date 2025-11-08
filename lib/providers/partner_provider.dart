import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// PartnerProvider는 사용자와 연동된 배우자의 계정 정보를
/// 상태로 관리하는 클래스입니다. 상태 변경 시 위젯에 알림을 보냅니다.
class PartnerProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // 현재 연동된 배우자의 사용자 ID (없으면 null)
  String? _partnerId;
  String? _partnerName;
  String? _sharedChildId;  // 공유 childId (루틴 공유용)

  /// 외부에서 현재 연동된 partnerId를 읽을 수 있도록 하는 getter
  String? get partnerId => _partnerId;
  String? get partnerName => _partnerName;
  String? get sharedChildId => _sharedChildId;

  /// 배우자 연동 여부를 나타냅니다.
  /// 연동되어 있으면 true, 아니면 false
  bool get isConnected => _partnerId != null;

  /// Firestore에서 배우자 정보 로드
  Future<void> loadPartnerInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = await _db.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        final spouseUid = data?['spouseUid'] as String?;
        final spouseName = data?['spouseName'] as String?;
        final sharedChildId = data?['sharedChildId'] as String?;

        _partnerId = spouseUid;
        _partnerName = spouseName;
        _sharedChildId = sharedChildId;
        notifyListeners();
      } else {
        _partnerId = null;
        _partnerName = null;
        _sharedChildId = null;
        notifyListeners();
      }
    } catch (e) {
      print('❌ [PartnerProvider] 배우자 정보 로드 실패: $e');
    }
  }

  /// 배우자 계정을 연동할 때 호출합니다.
  /// partnerId를 저장하고, 상태 변경을 알립니다.
  void connectPartner(String partnerId, {String? partnerName, String? sharedChildId}) {
    _partnerId = partnerId;
    _partnerName = partnerName;
    _sharedChildId = sharedChildId;
    notifyListeners(); // 연결된 정보를 UI에 반영
  }

  /// 배우자 계정 연동을 해제할 때 호출합니다.
  /// partnerId를 null로 만들고 상태 변경을 알립니다.
  void disconnectPartner() {
    _partnerId = null;
    _partnerName = null;
    _sharedChildId = null;
    notifyListeners(); // 해제된 정보를 UI에 반영
  }
}
