import 'package:flutter/material.dart';
import '../repos/routine_repo.dart';

class TodoProvider with ChangeNotifier {
  // ✅ title, time, details를 포함한 Map 리스트로 변경
  final List<Map<String, dynamic>> _todos = [];
  
  // 루틴 추천 아이템들 (TodoPage에서 사용)
  List<Map<String, dynamic>> _routineItems = [];
  
  // 선택된 패키지 정보
  List<String> _selectedPackages = [];
  
  final RoutineRepo _routineRepo = RoutineRepo();

  List<Map<String, dynamic>> get todos => List.unmodifiable(_todos);
  List<Map<String, dynamic>> get routineItems => List.unmodifiable(_routineItems);
  List<String> get selectedPackages => List.unmodifiable(_selectedPackages);

  // ✅ Map 구조로 todo 추가 (설명 데이터 포함 가능)
  void addTodo(Map<String, dynamic> todo) {
    _todos.add(todo);
    notifyListeners();
  }

  void removeTodo(int index) {
    if (index >= 0 && index < _todos.length) {
      _todos.removeAt(index);
      notifyListeners();
    }
  }

  /// 루틴 아이템 삭제
  void removeRoutineItem(int index) {
    if (index >= 0 && index < _routineItems.length) {
      _routineItems.removeAt(index);
      notifyListeners();
    }
  }

  /// 투두의 설명 업데이트
  void updateTodoDetails(int index, Map<String, dynamic> details) {
    if (index >= 0 && index < _todos.length) {
      _todos[index]['details'] = details;
      notifyListeners();
    }
  }

  /// 투두의 설명 업데이트 (제목으로 찾기)
  void updateTodoDetailsByTitle(String title, Map<String, dynamic> details) {
    final index = _todos.indexWhere((todo) => todo['title'] == title);
    if (index >= 0) {
      _todos[index]['details'] = details;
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

  /// 루틴을 일정으로 동기화
  Future<void> syncRoutinesToEvents({
    required String uid,
    required String date,
  }) async {
    if (_routineItems.isEmpty) return;
    
    try {
      // 루틴 아이템을 원본 형식으로 변환
      final items = _routineItems.map((item) => {
        'time': item['time'],
        'activity': item['title'],
        'tip': item['content'],
      }).toList();
      
      await _routineRepo.syncRoutinesToEvents(
        uid: uid,
        items: items,
        date: date,
      );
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

  // Firestore에서 투두 목록을 새로고침하는 메서드
  Future<void> refreshForUser(String ownerUid) async {
    // TODO: Firestore에서 데이터를 가져와서 _todos를 업데이트하는 로직 구현
    // 현재는 notifyListeners만 호출하여 UI를 새로고침
    notifyListeners();
  }
}
