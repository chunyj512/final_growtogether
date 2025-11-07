import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CalendarEvent {
  final String id; // Firestore용 or 중복방지용
  final String title;
  final String content;   // optional
  final String location;  // optional
  final String parent;    // optional
  final IconData icon;
  final Color color;
  final DateTime start;
  final DateTime end;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.content = '',
    this.location = '',
    this.parent = '',
    this.icon = Icons.event,
    this.color = Colors.grey,
  });

  /// Firestore 문서에서 CalendarEvent 생성
  factory CalendarEvent.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final start = (data['start'] as Timestamp?)?.toDate() ?? DateTime.now();
    final end = (data['end'] as Timestamp?)?.toDate() ?? start.add(const Duration(hours: 1));
    
    // Firestore에서 icon과 color는 문자열로 저장되므로 기본값 사용
    return CalendarEvent(
      id: doc.id,
      title: data['title']?.toString() ?? '',
      content: data['content']?.toString() ?? '',
      location: data['location']?.toString() ?? '',
      parent: data['parent']?.toString() ?? '',
      start: start,
      end: end,
    );
  }

  /// JSON으로 변환 (GPT API 전달용)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'location': location,
      'parent': parent,
      'start': start.toIso8601String(),
      'end': end.toIso8601String(),
    };
  }
}
