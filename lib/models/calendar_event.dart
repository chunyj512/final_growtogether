import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  // Firestore에서 CalendarEvent 생성
  factory CalendarEvent.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CalendarEvent(
      id: doc.id,
      title: data['title'] ?? '',
      start: (data['start'] as Timestamp).toDate(),
      end: (data['end'] as Timestamp).toDate(),
      content: data['content'] ?? '',
      location: data['location'] ?? '',
      parent: data['assignedTo'] ?? '',
    );
  }
}
