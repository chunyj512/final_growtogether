import 'package:flutter/material.dart';
import '../repos/routine_repo.dart';

class TodoProvider with ChangeNotifier {
  // 루틴 추천 아이템들 (모든 일정이 routine_recommendations에서 관리됨)
  List<Map<String, dynamic>> _routineItems = [];
  
  // 선택된 패키지 정보
  List<String> _selectedPackages = [];
  
  final RoutineRepo _routineRepo = RoutineRepo();

  List<Map<String, dynamic>> get routineItems => List.unmodifiable(_routineItems);
  List<String> get selectedPackages => List.unmodifiable(_selectedPackages);

  /// 루틴 아이템 삭제
  void removeRoutineItem(int index) {
    if (index >= 0 && index < _routineItems.length) {
      _routineItems.removeAt(index);
      notifyListeners();
    }
  }

  /// 루틴 추천 데이터 로드
  /// 
  /// 입력:
  /// - childId: 아이 ID
  /// - date: 날짜 (YYYY-MM-DD 형식)
  Future<void> loadRoutineRecommendation({
    required String childId,
    required String date,
  }) async {
    try {
      final data = await _routineRepo.getRoutineRecommendation(
        childId: childId,
        date: date,
      );
      
      if (data != null && data['items'] != null) {
        _routineItems = RoutineRepo.convertToTodoItems(data['items'] as List<dynamic>);
        
        // selectedPackages 또는 appliedPackages 필드에서 패키지 정보 읽기
        var packages = data['selectedPackages'] ?? data['appliedPackages'];
        final bool packagesMissing =
            packages == null || (packages is List && packages.isEmpty);
        
        // routine_recommendations에 패키지 정보가 없으면 children 문서에서 직접 읽기
        if (packagesMissing) {
          print('⚠️ [TodoProvider] routine_recommendations에 패키지 정보 없음, children 문서에서 읽기 시도');
          try {
            final childDoc = await _routineRepo.getChildDocument(childId);
            if (childDoc != null) {
              packages = childDoc['selectedPackages'];
              print('✅ [TodoProvider] children 문서에서 패키지 읽기 성공: $packages');
              
              final normalized = (packages as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .where((e) => e.isNotEmpty)
                      .toList() ??
                  [];

              if (normalized.isNotEmpty) {
                await _routineRepo.ensureRoutinePackages(
                  childId: childId,
                  date: date,
                  packages: normalized,
                );
              }
            }
          } catch (e) {
            print('❌ [TodoProvider] children 문서 읽기 실패: $e');
          }
        }
        
        _selectedPackages = (packages as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ?? [];
        
        print('✅ [TodoProvider] 루틴 추천 로드 완료: ${_routineItems.length}개');
        print('📦 [TodoProvider] 패키지 정보: ${_selectedPackages.join(", ")}');
        print('📦 [TodoProvider] 패키지 개수: ${_selectedPackages.length}개');
        
        notifyListeners();
      } else {
        _routineItems = [];
        _selectedPackages = [];
        print('⚠️ [TodoProvider] 루틴 추천 데이터 없음');
        notifyListeners();
      }
    } catch (e) {
      print('❌ [TodoProvider] 루틴 추천 로드 실패: $e');
      _routineItems = [];
      notifyListeners();
    }
  }

  /// 루틴을 일정으로 동기화 (배우자 둘 다 동기화)
  Future<void> syncRoutinesToEvents({
    required String uid,
    required String date,
    String? partnerUid,  // 배우자 UID (선택사항)
  }) async {
    if (_routineItems.isEmpty) return;
    
    try {
      // 루틴 아이템을 원본 형식으로 변환
      final items = _routineItems.map((item) => {
        'time': item['time'],
        'activity': item['title'],
        'tip': item['content'],
      }).toList();
      
      // 자신의 events에 동기화
      await _routineRepo.syncRoutinesToEvents(
        uid: uid,
        items: items,
        date: date,
      );
      
      // 배우자가 있으면 배우자의 events에도 동기화
      if (partnerUid != null) {
        await _routineRepo.syncRoutinesToEvents(
          uid: partnerUid,
          items: items,
          date: date,
        );
        print('✅ [TodoProvider] 배우자 일정도 동기화 완료');
      }
    } catch (e) {
      print('❌ [TodoProvider] 루틴 일정 동기화 실패: $e');
    }
  }

  /// 루틴 아이템 완료 상태 토글
  void toggleRoutineItemDone(int index) {
    if (index >= 0 && index < _routineItems.length) {
      _routineItems[index]['done'] = !(_routineItems[index]['done'] as bool? ?? false);
      notifyListeners();
    }
  }

  /// 루틴 아이템의 설명 업데이트
  void updateRoutineItemDetails(int index, Map<String, dynamic> details) {
    if (index >= 0 && index < _routineItems.length) {
      _routineItems[index]['details'] = details;
      notifyListeners();
    }
  }
}
