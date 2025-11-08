import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../providers/todo_provider.dart';
import '../../repos/routine_repo.dart';

/// 패키지 일정의 상세 설명을 보여주고 수정할 수 있는 모달
class ActivityDetailModal extends StatefulWidget {
  final Map<String, dynamic> todo;
  final String ownerUid;
  final Map<String, dynamic>? activityDetails;

  const ActivityDetailModal({
    super.key,
    required this.todo,
    required this.ownerUid,
    this.activityDetails,
  });

  @override
  State<ActivityDetailModal> createState() => _ActivityDetailModalState();
}

class _ActivityDetailModalState extends State<ActivityDetailModal> {
  late TextEditingController _titleController;
  bool _isEditing = false;
  final RoutineRepo _routineRepo = RoutineRepo();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: (widget.todo['title'] ?? '제목 없음').toString(),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ActivityDetailModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.todo['title'] != widget.todo['title']) {
      _titleController.text = (widget.todo['title'] ?? '제목 없음').toString();
    }
  }

  Future<void> _updateTodo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('로그인이 필요합니다.')),
        );
      }
      return;
    }

    final title = widget.todo['title'] as String? ?? '';
    final time = widget.todo['time'] as String? ?? '';
    
    if (title.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('제목을 찾을 수 없습니다.')),
        );
      }
      return;
    }

    try {
      // 오늘 날짜로 routine_recommendations 찾기
      final today = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(today);
      final childId = user.uid;
      
      final routineData = await _routineRepo.getRoutineRecommendation(
        childId: childId,
        date: dateStr,
      );
      
      if (routineData == null || routineData['items'] == null) {
        throw Exception('일정을 찾을 수 없습니다.');
      }
      
      final items = List<Map<String, dynamic>>.from(routineData['items'] as List);
      final itemIndex = items.indexWhere((item) => 
        (item['activity'] ?? '').toString() == title &&
        (item['time'] ?? '').toString() == time
      );
      
      if (itemIndex < 0) {
        throw Exception('수정할 일정을 찾을 수 없습니다.');
      }
      
      // 아이템 제목 업데이트
      items[itemIndex]['activity'] = _titleController.text;
      
      // Firestore 업데이트
      final recId = '${dateStr}_$childId';
      await FirebaseFirestore.instance
          .collection('routine_recommendations')
          .doc(recId)
          .update({
        'items': items,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // TodoProvider 새로고침
      final provider = context.read<TodoProvider>();
      await provider.loadRoutineRecommendation(
        childId: childId,
        date: dateStr,
      );

      if (mounted) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('수정되었습니다.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('수정 실패: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activityDetails = widget.activityDetails ?? {};
    final category = activityDetails['category'] as String? ?? '패키지 일정';
    final title = (widget.todo['title'] ?? '제목 없음').toString();
    final purpose = activityDetails['purpose'] as String? ?? '';
    final materials = activityDetails['materials'] as String? ?? '';
    final method = activityDetails['method'] as String? ?? '';
    final conversationExamples = activityDetails['conversationExamples'] as String? ?? '';
    final developmentPoints = activityDetails['developmentPoints'] as String? ?? '';
    final recordPoints = activityDetails['recordPoints'] as String? ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
      ),
      margin: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 헤더
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: _getCategoryTextColor(category),
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Palette.mainRed, size: 20),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          // 제목
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _isEditing
                      ? TextField(
                          controller: _titleController,
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Palette.mainRed,
                          ),
                          decoration: InputDecoration(
                            border: UnderlineInputBorder(
                              borderSide: BorderSide(color: Palette.mainRed),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Palette.mainRed, width: 2),
                            ),
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        )
                      : Text(
                          title,
                          style: TextStyle(
                            fontFamily: AppFonts.primaryFont,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Palette.mainRed,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    _isEditing ? Icons.check : Icons.edit_outlined,
                    color: Palette.mainRed,
                    size: 20,
                  ),
                  onPressed: () {
                    if (_isEditing) {
                      _updateTodo();
                    } else {
                      setState(() {
                        _isEditing = true;
                      });
                    }
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFE0E0E0), height: 24, thickness: 1),
          // 내용
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (purpose.isNotEmpty) ...[
                    _buildSection('오늘의 목적', purpose),
                    const SizedBox(height: 20),
                  ],
                  if (materials.isNotEmpty) ...[
                    _buildSection('준비물', materials),
                    const SizedBox(height: 20),
                  ],
                  if (method.isNotEmpty) ...[
                    _buildSection('진행방법', method, isNumbered: true),
                    const SizedBox(height: 20),
                  ],
                  if (conversationExamples.isNotEmpty) ...[
                    _buildSection('대화 예시', conversationExamples),
                    const SizedBox(height: 20),
                  ],
                  if (developmentPoints.isNotEmpty) ...[
                    _buildSection('발달 포인트', developmentPoints, isBullet: true),
                    const SizedBox(height: 20),
                  ],
                  if (recordPoints.isNotEmpty) ...[
                    _buildSection('기록 포인트', recordPoints, isBullet: true),
                    const SizedBox(height: 20),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content, {bool isNumbered = false, bool isBullet = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Palette.black,
          ),
        ),
        const SizedBox(height: 10),
        if (isNumbered || isBullet)
          _buildListContent(content, isNumbered: isNumbered, isBullet: isBullet)
        else
          Text(
            content,
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 14,
              color: Palette.black,
              height: 1.6,
            ),
          ),
      ],
    );
  }

  Widget _buildListContent(String content, {bool isNumbered = false, bool isBullet = false}) {
    final lines = content.split('\n').where((line) => line.trim().isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final trimmedLine = line.trim();
        // 번호가 이미 포함되어 있는지 확인
        final hasNumber = isNumbered && RegExp(r'^\d+\.').hasMatch(trimmedLine);
        final hasBullet = isBullet && (trimmedLine.startsWith('·') || trimmedLine.startsWith('-'));
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isNumbered && !hasNumber)
                Text(
                  '${lines.indexOf(line) + 1}. ',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.black,
                  ),
                )
              else if (isBullet && !hasBullet)
                Text(
                  '· ',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.black,
                  ),
                ),
              Expanded(
                child: Text(
                  hasNumber || hasBullet ? trimmedLine : trimmedLine,
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 14,
                    color: Palette.black,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getCategoryColor(String category) {
    if (category.contains('몬테소리')) {
      return const Color(0xFFFFF4E6);
    } else if (category.contains('편식')) {
      return const Color(0xFFFFE8E8);
    } else if (category.contains('워킹맘') || category.contains('대디')) {
      return const Color(0xFFFFF4E6);
    }
    return const Color(0xFFFFE8E8);
  }

  Color _getCategoryTextColor(String category) {
    if (category.contains('몬테소리')) {
      return const Color(0xFF8B6914);
    } else if (category.contains('편식')) {
      return Palette.mainRed;
    } else if (category.contains('워킹맘') || category.contains('대디')) {
      return const Color(0xFF8B6914);
    }
    return Palette.mainRed;
  }
}

