/// file: lib/widgets/todo_tile.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../theme/palette.dart';
import '../theme/fonts.dart';
import '../providers/todo_provider.dart';
import '../providers/partner_provider.dart';
import '../repos/routine_repo.dart';
import '../screens/todo/activity_detail_modal.dart';

/// 하나의 투두를 시간/제목과 함께 표시하고,
/// - 완료 토글
/// - 삭제
/// 를 지원하는 위젯.
///
/// 사용처에서:
///   TodoTile(todo: todoMap, ownerUid: uid)
class TodoTile extends StatelessWidget {
  final Map<String, dynamic> todo;
  final String ownerUid;

  const TodoTile({
    super.key,
    required this.todo,
    required this.ownerUid,
  });

  String _formatHmOrEmpty(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat.Hm().format(dt);
  }

  Future<void> _toggleDone(BuildContext context, bool done) async {
    final provider = context.read<TodoProvider>();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('로그인이 필요합니다.')),
        );
      }
      return;
    }

    final title = (todo['title'] ?? '').toString();
    final time = (todo['time'] ?? '').toString();
    
    // routineItems에서 해당 아이템의 인덱스 찾기
    final itemIndex = provider.routineItems.indexWhere(
      (item) => item['title'] == title && item['time'] == time,
    );
    
    if (itemIndex < 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('일정을 찾을 수 없습니다.')),
        );
      }
      return;
    }

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final routineRepo = RoutineRepo();
      
      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = context.read<PartnerProvider>();
      final childId = partnerProvider.sharedChildId ?? user.uid;
      
      // routine_recommendations에서 완료 상태 업데이트
      await routineRepo.updateRoutineItemCompletion(
        childId: childId,
        date: dateStr,
        itemIndex: itemIndex,
        completed: done,
      );

      // TodoProvider 새로고침
      await provider.loadRoutineRecommendation(
        childId: childId,
        date: dateStr,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('완료 상태 변경 실패: $e')),
        );
      }
    }
  }

  Future<void> _deleteTodo(BuildContext context) async {
    final provider = context.read<TodoProvider>();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('로그인이 필요합니다.')),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('삭제할까요?'),
        content: const Text('이 할 일은 되돌릴 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('삭제', style: TextStyle(color: Palette.mainRed)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final title = (todo['title'] ?? '').toString();
    final time = (todo['time'] ?? '').toString();
    
    // routineItems에서 해당 아이템의 인덱스 찾기
    final itemIndex = provider.routineItems.indexWhere(
      (item) => item['title'] == title && item['time'] == time,
    );
    
    if (itemIndex < 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('일정을 찾을 수 없습니다.')),
        );
      }
      return;
    }

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final routineRepo = RoutineRepo();
      
      // routine_recommendations에서 삭제
      await routineRepo.removeRoutineItem(
        childId: user.uid,
        date: dateStr,
        itemIndex: itemIndex,
      );

      // TodoProvider 새로고침
      await provider.loadRoutineRecommendation(
        childId: user.uid,
        date: dateStr,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('삭제했어요.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('삭제 실패: $e')),
        );
      }
    }
  }

  void _showActivityDetail(BuildContext context) {
    final activityDetails = todo['activityDetails'] as Map<String, dynamic>?;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ActivityDetailModal(
        todo: todo,
        ownerUid: ownerUid,
        activityDetails: activityDetails,
      ),
    );
  }

  bool _isPackageActivity() {
    // 패키지 일정인지 확인: activityDetails가 있거나 packageName이 있으면 패키지 일정
    return todo['activityDetails'] != null || todo['packageName'] != null;
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? when = todo['date'] as DateTime?;
    final String timeText = _formatHmOrEmpty(when);
    final String title = (todo['title'] ?? '제목 없음').toString();
    final bool done = (todo['done'] ?? false) as bool;
    final bool isPackageActivity = _isPackageActivity();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 시간
        SizedBox(
          width: 64,
          child: Text(
            timeText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w300,
              fontFamily: AppFonts.primaryFont,
              color: Palette.greyText,
            ),
          ),
        ),
        // 카드
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: done 
                  ? const Color(0xFFFFF0F0) // 완료한 일은 핑크색 배경
                  : Palette.greyBackground, // 모든 일정은 기본적으로 회색 배경
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 제목 + 완료 체크 + 돋보기/삭제
                Row(
                  children: [
                    // 완료 체크
                    Checkbox(
                      value: done,
                      activeColor: Palette.mainRed,
                      onChanged: (v) {
                        if (v == null) return;
                        _toggleDone(context, v);
                      },
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppFonts.primaryFont,
                          color: done ? Palette.greyText : Palette.black,
                          decoration:
                          done ? TextDecoration.lineThrough : TextDecoration.none,
                        ),
                      ),
                    ),
                    // 패키지 일정인 경우만 돋보기 버튼 (물음표 아이콘)
                    if (isPackageActivity)
                      IconButton(
                        icon: const Icon(Icons.help_outline, size: 20, color: Palette.mainRed),
                        onPressed: () => _showActivityDetail(context),
                        tooltip: '상세 보기',
                      ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: Palette.greyText),
                      onPressed: () => _deleteTodo(context),
                      tooltip: '삭제',
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isPackageActivity
                      ? '패키지로 추가한 일정'
                      : '사용자가 직접 추가한 일정',
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: AppFonts.primaryFont,
                    color: Palette.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '장소 없음 · 나',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: AppFonts.primaryFont,
                    color: Palette.greyText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
