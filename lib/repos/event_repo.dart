import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/calendar_event.dart';

class EventRepo {
  final _db = FirebaseFirestore.instance;

  // ✅ 이벤트 저장
  Future<void> saveEvent({
    required String uid,
    required String title,
    required DateTime start,
    required DateTime end,
    required String assignedTo,
  }) async {
    final eventRef = _db.collection('users').doc(uid).collection('events').doc();
    await eventRef.set({
      'title': title,
      'start': start,
      'end': end,
      'assignedTo': assignedTo,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ✅ 하루 이벤트 불러오기 (events + todos)
  Future<List<CalendarEvent>> dayEvents(String uid, DateTime day) async {
    final startOfDay = DateTime(day.year, day.month, day.day);
    final endOfDay = DateTime(day.year, day.month, day.day + 1);

    // events 컬렉션에서 가져오기
    final eventsSnapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('events')
        .where('start',
            isGreaterThanOrEqualTo: startOfDay,
            isLessThan: endOfDay)
        .get();

    // todos 컬렉션에서 가져오기 (완료되지 않은 투두만)
    // Firestore 쿼리 제한으로 인해 클라이언트 측에서 필터링
    final todosSnapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('todos')
        .where('start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
            isLessThan: Timestamp.fromDate(endOfDay))
        .get();

    // events를 CalendarEvent로 변환
    final events = eventsSnapshot.docs
        .map((doc) => CalendarEvent.fromFirestore(doc))
        .toList();

    // todos를 CalendarEvent로 변환 (완료되지 않은 것만)
    final todos = todosSnapshot.docs
        .where((doc) {
          final data = doc.data();
          return (data['done'] as bool? ?? false) == false;
        })
        .map((doc) {
          final data = doc.data();
          return CalendarEvent(
            id: doc.id,
            title: data['title'] ?? '',
            start: (data['start'] as Timestamp).toDate(),
            end: (data['end'] as Timestamp).toDate(),
            content: data['content'] ?? '',
            location: data['location'] ?? '',
            parent: data['assignedToName'] ?? '',
          );
        })
        .toList();

    // 두 리스트 합치고 시간순으로 정렬
    final allEvents = [...events, ...todos];
    allEvents.sort((a, b) => a.start.compareTo(b.start));

    return allEvents;
  }
}
