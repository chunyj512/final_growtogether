import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../repos/routine_repo.dart';
import '../../providers/todo_provider.dart';

/// 계획 상세 설명 페이지
class TaskDetailPage extends StatefulWidget {
  final String taskTitle;
  final Map<String, dynamic> details;

  const TaskDetailPage({
    super.key,
    required this.taskTitle,
    required this.details,
  });

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  TimeOfDay? _selectedTime;
  bool _isAdding = false;
  final RoutineRepo _routineRepo = RoutineRepo();

  /// 시간 문자열을 분으로 변환
  int _timeToMinutes(String timeStr) {
    final match = RegExp(r'(\d{1,2})[:시](\d{1,2})?').firstMatch(timeStr);
    if (match == null) return 0;
    final hour = int.tryParse(match.group(1) ?? '') ?? 0;
    final minute = int.tryParse(match.group(2) ?? '') ?? 0;
    return hour * 60 + minute;
  }

  /// 비어있는 시간대 가져오기
  Future<List<TimeOfDay>> _getAvailableTimeSlots() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      
      // 오늘의 루틴 가져오기
      final routineData = await _routineRepo.getRoutineRecommendation(
        childId: user.uid,
        date: dateStr,
      );

      // 사용 중인 시간대 추출
      Set<int> usedMinutes = {};
      if (routineData != null && routineData['items'] != null) {
        final items = routineData['items'] as List<dynamic>;
        for (var item in items) {
          final timeStr = (item['time'] ?? '').toString();
          if (timeStr.isNotEmpty) {
            final minutes = _timeToMinutes(timeStr);
            if (minutes > 0) {
              usedMinutes.add(minutes);
            }
          }
        }
      }

      // 비어있는 시간대 생성 (오전 6시부터 오후 10시까지, 30분 단위)
      List<TimeOfDay> availableSlots = [];
      final nowMinutes = DateTime.now().hour * 60 + DateTime.now().minute;
      
      for (int hour = 6; hour < 22; hour++) {
        for (int minute = 0; minute < 60; minute += 30) {
          final slotMinutes = hour * 60 + minute;
          // 현재 시간 이후의 시간대만 추천
          if (slotMinutes > nowMinutes && !usedMinutes.contains(slotMinutes)) {
            availableSlots.add(TimeOfDay(hour: hour, minute: minute));
          }
        }
      }

      // 최대 10개만 반환
      return availableSlots.take(10).toList();
    } catch (e) {
      print('❌ [TaskDetailPage] 비어있는 시간대 가져오기 실패: $e');
      return [];
    }
  }

  /// 시간 선택 모달 표시
  Future<void> _pickTime() async {
    final availableSlots = await _getAvailableTimeSlots();
    
    if (availableSlots.isEmpty) {
      final initialTime = _selectedTime ?? TimeOfDay.now();
      final picked = await showTimePicker(
        context: context,
        initialTime: initialTime,
        initialEntryMode: TimePickerEntryMode.dial,
      );

      if (picked != null) {
        setState(() {
          _selectedTime = picked;
        });
      }
      return;
    }

    final picked = await showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '비어있는 시간대 선택',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: AppFonts.primaryFont,
                color: Palette.black,
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemCount: availableSlots.length,
                itemBuilder: (context, index) {
                  final slot = availableSlots[index];
                  final isSelected = _selectedTime != null &&
                      _selectedTime!.hour == slot.hour &&
                      _selectedTime!.minute == slot.minute;
                  
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, slot),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Palette.mainRed
                            : Palette.greyBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Palette.mainRed
                              : Palette.greyBorder,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: AppFonts.primaryFont,
                            color: isSelected ? Colors.white : Palette.black,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _pickTimeDirectly();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Palette.mainRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      '직접 입력',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.mainRed,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.greyBackground,
                      foregroundColor: Palette.greyText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      '취소',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  /// 직접 시간 입력
  Future<void> _pickTimeDirectly() async {
    final initialTime = _selectedTime ?? TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      initialEntryMode: TimePickerEntryMode.dial,
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  String _formatSelectedTime() {
    if (_selectedTime == null) return '시간 미정';
    return '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _addTask() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('로그인이 필요합니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isAdding = true;
    });

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      
      // 시간을 HH:mm 형식으로 변환
      String timeStr;
      if (_selectedTime != null) {
        timeStr = '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}';
      } else {
        // 시간이 없으면 현재 시간으로 설정
        timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      }

      final tip = widget.details['description'] as String? ?? '';

      // routine_recommendations에 추가
      await _routineRepo.addManualRoutineItem(
        childId: user.uid,
        date: dateStr,
        time: timeStr,
        activity: widget.taskTitle,
        tip: tip,
      );

      // TodoProvider 새로고침
      final todoProvider = context.read<TodoProvider>();
      await todoProvider.loadRoutineRecommendation(
        childId: user.uid,
        date: dateStr,
      );
      
      // 성공 메시지 표시 후 돌아가기
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('계획이 추가되었어요!'),
            backgroundColor: Palette.mainRed,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ [TaskDetailPage] 일정 추가 실패: $e');
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('저장 실패: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.details['category'] as String? ?? '일상';
    final purpose = widget.details['purpose'] as String? ?? '';
    final materials = widget.details['materials'] as String? ?? '';
    final method = widget.details['method'] as String? ?? '';
    final conversationExamples = widget.details['conversationExamples'] as String? ?? '';
    final developmentPoints = widget.details['developmentPoints'] as String? ?? '';
    final recordPoints = widget.details['recordPoints'] as String? ?? '';

    return Scaffold(
      backgroundColor: Palette.background,
      body: SafeArea(
        child: Column(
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
                    icon: const Icon(Icons.close, color: Palette.mainRed, size: 24),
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
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.taskTitle,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Palette.mainRed,
                    ),
                  ),
                ),
            ),
            const Divider(color: Color(0xFFE0E0E0), height: 24, thickness: 1),
            // 내용
            Expanded(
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
            // 하단 버튼
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 시간 선택 버튼
                  OutlinedButton.icon(
                    onPressed: _isAdding ? null : _pickTime,
                    icon: const Icon(Icons.access_time, color: Palette.mainRed),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Palette.mainRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    label: Text(
                      _selectedTime == null
                          ? '시간 선택'
                          : '선택한 시간: ${_formatSelectedTime()}',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 14,
                        color: Palette.mainRed,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 일정 추가 버튼
                  ElevatedButton(
                    onPressed: _isAdding ? null : _addTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.mainRed,
                      foregroundColor: Palette.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: _isAdding
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Palette.background),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('추가 중...'),
                            ],
                          )
                        : const Text('이 계획 추가하기'),
                  ),
                ],
              ),
            ),
          ],
        ),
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
                  trimmedLine,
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
    return const Color(0xFFE8F4FF);
  }

  Color _getCategoryTextColor(String category) {
    if (category.contains('몬테소리')) {
      return const Color(0xFF8B6914);
    } else if (category.contains('편식')) {
      return Palette.mainRed;
    } else if (category.contains('워킹맘') || category.contains('대디')) {
      return const Color(0xFF8B6914);
    }
    return const Color(0xFF1E88E5);
  }
}
