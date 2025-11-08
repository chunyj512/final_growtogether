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
        _selectedPackages = (data['selectedPackages'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ?? [];
        print('✅ [TodoProvider] 루틴 추천 로드 완료: ${_routineItems.length}개, 패키지: ${_selectedPackages.join(", ")}');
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

  /// 루틴 아이템 완료 상태 토글
  void toggleRoutineItemDone(int index) {
    if (index >= 0 && index < _routineItems.length) {
      _routineItems[index]['done'] = !(_routineItems[index]['done'] as bool? ?? false);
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
