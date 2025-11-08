import 'package:flutter/material.dart';
import 'package:growtogether/services/gpt_service.dart';
import 'package:growtogether/theme/palette.dart';
import 'package:growtogether/widgets/todo_recommend_popup.dart';
import 'package:provider/provider.dart';
import 'package:growtogether/providers/todo_provider.dart';
import 'package:growtogether/utils/gpt_utils.dart';
import 'package:growtogether/screens/home/home_page.dart';
import 'package:growtogether/screens/calendar/calendar_screen.dart';
import 'package:growtogether/screens/todo/todo_page.dart';
import 'package:growtogether/screens/settings/settings_screen.dart';
import 'package:growtogether/utils/page_transitions.dart';
import 'package:growtogether/repos/routine_repo.dart';
import 'package:growtogether/providers/partner_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:growtogether/theme/fonts.dart';

class CounselorChatPage extends StatefulWidget {
  final String counselorName;
  final String imagePath;
  final Color themeColor;
  final String systemPrompt;

  const CounselorChatPage({
    super.key,
    required this.counselorName,
    required this.imagePath,
    required this.themeColor,
    required this.systemPrompt,
  });

  @override
  State<CounselorChatPage> createState() => _CounselorChatPageState();
}

class _CounselorChatPageState extends State<CounselorChatPage> {
  final List<Map<String, String>> _chatHistory = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _showPopup = false;
  String _todoSuggestion = "";
  bool _isLoading = false;
  final RoutineRepo _routineRepo = RoutineRepo();
  
  // 아이 정보 캐시
  Map<String, dynamic>? _childInfo;

  @override
  void initState() {
    super.initState();
    _loadChildInfo();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Firestore에서 아이 정보 로드
  Future<void> _loadChildInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = context.read<PartnerProvider>();
      final childId = partnerProvider.sharedChildId ?? user.uid;
      
      final childDoc = await FirebaseFirestore.instance
          .collection('children')
          .doc(childId)
          .get();
      
      if (childDoc.exists && mounted) {
        setState(() {
          _childInfo = childDoc.data();
        });
      }
    } catch (e) {
      print('❌ [CounselorChatPage] 아이 정보 로드 실패: $e');
    }
  }

  /// 아이 정보를 텍스트로 포맷팅 (개인정보 보호를 위해 이름은 제외)
  String _formatChildInfo() {
    if (_childInfo == null) return '';
    
    final List<String> infoParts = [];
    
    // 나이 (개월)
    final ageMonth = _childInfo!['ageMonth'] as int?;
    if (ageMonth != null && ageMonth > 0) {
      final ageYear = ageMonth ~/ 12;
      final ageMonthRemainder = ageMonth % 12;
      if (ageYear > 0 && ageMonthRemainder > 0) {
        infoParts.add('나이: ${ageYear}세 ${ageMonthRemainder}개월');
      } else if (ageYear > 0) {
        infoParts.add('나이: ${ageYear}세');
      } else {
        infoParts.add('나이: ${ageMonth}개월');
      }
    }
    
    // 성별
    final gender = _childInfo!['gender'] as String?;
    if (gender != null && gender.isNotEmpty) {
      infoParts.add('성별: ${gender == 'male' ? '남아' : gender == 'female' ? '여아' : gender}');
    }
    
    // 수면 패턴
    final sleepPattern = _childInfo!['sleepPattern'] as String?;
    if (sleepPattern != null && sleepPattern.isNotEmpty) {
      final sleepPatternMap = {
        'early': '일찍 자고 일찍 일어나는 패턴',
        'regular': '규칙적인 수면 패턴',
        'late': '늦게 자고 늦게 일어나는 패턴',
      };
      infoParts.add('수면 패턴: ${sleepPatternMap[sleepPattern] ?? sleepPattern}');
    }
    
    // 관심 태그 (최대 3개만)
    final activeTags = _childInfo!['activeTags'] as List<dynamic>?;
    if (activeTags != null && activeTags.isNotEmpty) {
      final tagNames = {
        'play': '놀이',
        'outdoor': '야외 활동',
        'language': '언어 발달',
        'motor': '운동 발달',
        'social': '사회성',
        'cognitive': '인지 발달',
        'creative': '창의성',
        'music': '음악',
        'reading': '독서',
        'sensory': '감각 발달',
      };
      final tagList = activeTags.take(3).map((tag) {
        return tagNames[tag.toString()] ?? tag.toString();
      }).join(', ');
      if (tagList.isNotEmpty) {
        infoParts.add('관심 분야: $tagList');
      }
    }
    
    if (infoParts.isEmpty) return '';
    return '\n\n👶 아이 정보:\n${infoParts.join('\n')}';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _isLoading) return;

    setState(() {
      _chatHistory.add({'role': 'user', 'message': question});
      _controller.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final messages = _buildMessagesForGPT(widget.systemPrompt);
      final result = await GptService().getAnswerFromMessages(messages);

      if (!mounted) return;
      setState(() {
        _chatHistory.add({'role': 'assistant', 'message': result});
        _isLoading = false;
      });
      _scrollToBottom();

      final actions = extractRecommendedActions(result);
      if (actions.isNotEmpty && mounted) {
        setState(() {
          _todoSuggestion = actions.first;
          _showPopup = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _chatHistory.add({
          'role': 'assistant',
          'message': '죄송해요, 오류가 발생했어요: ${e.toString().replaceAll('Exception: ', '')}',
        });
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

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
      final nowMinutes = now.hour * 60 + now.minute;
      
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
      print('❌ [CounselorChatPage] 비어있는 시간대 가져오기 실패: $e');
      return [];
    }
  }

  /// 직접 시간 입력
  Future<TimeOfDay?> _pickTimeDirectly() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      initialEntryMode: TimePickerEntryMode.dial,
    );
    return picked;
  }

  /// 직접 일정 추가 (간단한 버전)
  Future<void> _addTodoDirectly(String title, TimeOfDay time) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('로그인이 필요합니다.')),
      );
      return;
    }

    final now = DateTime.now();
    final dateStr = DateFormat('yyyy-MM-dd').format(now);
    final timeStr = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    try {
      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = context.read<PartnerProvider>();
      final childId = partnerProvider.sharedChildId ?? user.uid;

      // routine_recommendations에 추가
      await _routineRepo.addManualRoutineItem(
        childId: childId,
        date: dateStr,
        time: timeStr,
        activity: title,
        tip: '',
      );

      // TodoProvider 새로고침
      final todoProvider = context.read<TodoProvider>();
      await todoProvider.loadRoutineRecommendation(
        childId: childId,
        date: dateStr,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('일정이 추가되었어요!'),
            backgroundColor: Palette.mainRed,
          ),
        );
      }
    } catch (e) {
      print('❌ [CounselorChatPage] 일정 추가 실패: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('일정 추가에 실패했습니다: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Map<String, String>> _buildMessagesForGPT(String systemPrompt) {
    // 아이 정보를 system prompt에 추가
    final childInfoText = _formatChildInfo();
    final enhancedSystemPrompt = systemPrompt + childInfoText;
    
    final messages = <Map<String, String>>[
      {"role": "system", "content": enhancedSystemPrompt},
    ];

    for (final chat in _chatHistory) {
      messages.add({
        "role": chat["role"]!,
        "content": chat["message"]!,
      });
    }

    return messages;
  }

  Widget _buildChatCard(String role, String message) {
    final isUser = role == 'user';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
        padding: const EdgeInsets.all(12.0),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isUser ? Palette.softRed : widget.themeColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(message, style: const TextStyle(fontSize: 15)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F9),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // 헤더
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios, size: 20),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundImage: AssetImage(widget.imagePath),
                        radius: 16,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.counselorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Palette.mainRed,
                            ),
                          ),
                          const Text(
                            '• Online',
                            style: TextStyle(
                              color: Color(0xFF4A705E),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.settings, color: Palette.greyText),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                const Text(
                  '이 시기에는 이런 질문이 많아요 😊',
                  style: TextStyle(fontSize: 15, color: Palette.black),
                ),
                const SizedBox(height: 12),

                // 채팅 리스트
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.only(
                      left: 8.0,
                      right: 8.0,
                      bottom: _showPopup ? 180 : 16.0, // 팝업이 나타날 때 하단 패딩 추가
                    ),
                    itemCount: _chatHistory.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _chatHistory.length && _isLoading) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: widget.themeColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 8),
                                Text('답변을 준비하고 있어요...', style: TextStyle(fontSize: 15)),
                              ],
                            ),
                          ),
                        );
                      }
                      final role = _chatHistory[index]['role']!;
                      final message = _chatHistory[index]['message']!;
                      return _buildChatCard(role, message);
                    },
                  ),
                ),

                // 메시지 입력창
                Container(
                  margin: const EdgeInsets.all(16.0),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.0),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration.collapsed(
                            hintText: '궁금한 점을 뭐든지 물어보세요',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Palette.mainRed,
                                ),
                              )
                            : const Icon(Icons.send, color: Palette.mainRed),
                        onPressed: _isLoading ? null : _sendMessage,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // 🟡 추천 일정 팝업 (입력창 위에 표시)
            if (_showPopup)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 120, // 입력창 높이(약 60) + 여유 공간(60)
                right: 20,
                child: TodoRecommendPopup(
                  recommendationText: _todoSuggestion,
                  onAdd: () async {
                    if (!mounted) return;
                    setState(() => _showPopup = false);
                    _scrollToBottom();
                    
                    // 비어있는 시간대 가져오기
                    final availableSlots = await _getAvailableTimeSlots();
                    if (!mounted) return;
                    
                    // 시간 선택 모달 표시
                    TimeOfDay? selectedTime;
                    if (availableSlots.isNotEmpty) {
                      // 비어있는 시간대 선택 모달
                      selectedTime = await showModalBottomSheet<TimeOfDay>(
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
                                '시간을 선택해주세요',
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
                                    return GestureDetector(
                                      onTap: () => Navigator.pop(context, slot),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Palette.greyBackground,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Palette.greyBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: AppFonts.primaryFont,
                                              color: Palette.black,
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
                                        _pickTimeDirectly().then((time) {
                                          if (time != null && mounted) {
                                            _addTodoDirectly(_todoSuggestion, time);
                                          }
                                        });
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
                    } else {
                      // 비어있는 시간대가 없으면 직접 시간 선택
                      selectedTime = await _pickTimeDirectly();
                    }
                    
                    if (!mounted) return;
                    if (selectedTime != null) {
                      _addTodoDirectly(_todoSuggestion, selectedTime);
                    }
                  },
                  onEdit: () async {
                    if (!mounted) return;
                    setState(() => _showPopup = false);
                    _scrollToBottom();

                    // 수정 모달 표시 (제목 수정 가능)
                    final titleController = TextEditingController(text: _todoSuggestion);
                    final editedTitle = await showDialog<String>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('일정 수정'),
                        content: TextField(
                          autofocus: true,
                          controller: titleController,
                          decoration: const InputDecoration(
                            hintText: '일정 이름을 입력하세요',
                          ),
                          onSubmitted: (value) {
                            Navigator.pop(context, value);
                          },
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('취소'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context, titleController.text);
                            },
                            child: const Text('확인'),
                          ),
                        ],
                      ),
                    );
                    if (!mounted) return;

                    if (editedTitle != null && editedTitle.isNotEmpty) {
                      // 수정된 제목으로 시간 선택
                      final availableSlots = await _getAvailableTimeSlots();
                      if (!mounted) return;
                      TimeOfDay? selectedTime;
                      
                      if (availableSlots.isNotEmpty) {
                        selectedTime = await showModalBottomSheet<TimeOfDay>(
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
                                  '시간을 선택해주세요',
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
                                      return GestureDetector(
                                        onTap: () => Navigator.pop(context, slot),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Palette.greyBackground,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Palette.greyBorder,
                                              width: 1,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: AppFonts.primaryFont,
                                                color: Palette.black,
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
                                          _pickTimeDirectly().then((time) {
                                            if (time != null && mounted) {
                                              _addTodoDirectly(editedTitle, time);
                                            }
                                          });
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
                      } else {
                        selectedTime = await _pickTimeDirectly();
                      }
                      if (!mounted) return;
                      
                      if (selectedTime != null) {
                        _addTodoDirectly(editedTitle, selectedTime);
                      }
                    }
                  },
                  onDismiss: () {
                    if (!mounted) return;
                    setState(() => _showPopup = false);
                    _scrollToBottom();
                  },
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Palette.mainRed,
        unselectedItemColor: Palette.greyText,
        onTap: (index) {
          if (index == 3) return; // 현재 화면
          
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const CalendarScreen(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const TodoPage(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const HomePage(),
                direction: SlideDirection.right,
              ),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              SlidePageRoute(
                page: const SettingsScreen(),
                direction: SlideDirection.left,
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }
}

