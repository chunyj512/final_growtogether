import 'package:flutter/material.dart';

class TodoProvider with ChangeNotifier {
  // ✅ title, time을 포함한 Map 리스트로 변경
  final List<Map<String, String>> _todos = [];

  List<Map<String, String>> get todos => List.unmodifiable(_todos);

  // ✅ Map 구조로 todo 추가
  void addTodo(Map<String, String> todo) {
    _todos.add(todo);
    notifyListeners();
  }

  void removeTodo(int index) {
    if (index >= 0 && index < _todos.length) {
      _todos.removeAt(index);
      notifyListeners();
    }
  }

  void clearTodos() {
    _todos.clear();
    notifyListeners();
  }

  // Firestore에서 투두 목록을 새로고침하는 메서드
  Future<void> refreshForUser(String ownerUid) async {
    // TODO: Firestore에서 데이터를 가져와서 _todos를 업데이트하는 로직 구현
    // 현재는 notifyListeners만 호출하여 UI를 새로고침
    notifyListeners();
  }
}
