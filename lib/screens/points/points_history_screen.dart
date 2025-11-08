import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../providers/points_provider.dart';

class PointsHistoryScreen extends StatefulWidget {
  const PointsHistoryScreen({super.key});

  @override
  State<PointsHistoryScreen> createState() => _PointsHistoryScreenState();
}

class _PointsHistoryScreenState extends State<PointsHistoryScreen> {
  String _selectedFilter = 'all'; // 'all', 'earn', 'spend'

  /// 날짜별로 그룹핑
  Map<String, List<Map<String, dynamic>>> _groupByDate(List<Map<String, dynamic>> history) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    
    for (var item in history) {
      final createdAt = item['createdAt'] as Timestamp?;
      if (createdAt == null) continue;
      
      final date = createdAt.toDate();
      final dateKey = DateFormat('yyyy년 M월 d일', 'ko_KR').format(date);
      
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(item);
    }
    
    return grouped;
  }

  /// 필터링된 히스토리 반환
  List<Map<String, dynamic>> _filterHistory(List<Map<String, dynamic>> history) {
    if (_selectedFilter == 'all') return history;
    return history.where((item) => item['type'] == _selectedFilter).toList();
  }

  /// 통계 계산
  Map<String, int> _calculateStats(List<Map<String, dynamic>> history) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    int todayEarned = 0, todaySpent = 0;
    int weekEarned = 0, weekSpent = 0;
    int monthEarned = 0, monthSpent = 0;

    for (var item in history) {
      final createdAt = item['createdAt'] as Timestamp?;
      if (createdAt == null) continue;
      
      final date = createdAt.toDate();
      final point = item['point'] as int? ?? 0;
      final type = item['type'] as String? ?? 'earn';
      final isEarn = type == 'earn';
      final pointValue = isEarn ? point : point.abs();

      // 오늘
      if (date.isAfter(today)) {
        if (isEarn) {
          todayEarned += pointValue;
        } else {
          todaySpent += pointValue;
        }
      }

      // 이번 주
      if (date.isAfter(weekStart)) {
        if (isEarn) {
          weekEarned += pointValue;
        } else {
          weekSpent += pointValue;
        }
      }

      // 이번 달
      if (date.isAfter(monthStart)) {
        if (isEarn) {
          monthEarned += pointValue;
        } else {
          monthSpent += pointValue;
        }
      }
    }

    return {
      'todayEarned': todayEarned,
      'todaySpent': todaySpent,
      'weekEarned': weekEarned,
      'weekSpent': weekSpent,
      'monthEarned': monthEarned,
      'monthSpent': monthSpent,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Palette.black, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          '포인트 히스토리',
          style: TextStyle(
            fontFamily: AppFonts.primaryFont,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Palette.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<PointsProvider>(
        builder: (context, pointsProvider, child) {
          return FutureBuilder<List<Map<String, dynamic>>>(
            future: pointsProvider.getPointsHistory(limit: 100),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Palette.mainRed,
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Palette.greyText,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '히스토리를 불러오는데 실패했습니다',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 16,
                          color: Palette.greyText,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final allHistory = snapshot.data ?? [];
              final filteredHistory = _filterHistory(allHistory);
              final groupedHistory = _groupByDate(filteredHistory);
              final stats = _calculateStats(allHistory);

              // 총 적립/사용 계산
              final totalEarned = allHistory.fold<int>(
                0,
                (sum, item) {
                  final point = item['point'] as int? ?? 0;
                  final type = item['type'] as String? ?? 'earn';
                  return type == 'earn' ? sum + point : sum;
                },
              );

              final totalSpent = allHistory.fold<int>(
                0,
                (sum, item) {
                  final point = item['point'] as int? ?? 0;
                  final type = item['type'] as String? ?? 'earn';
                  return type == 'spend' ? sum + point.abs() : sum;
                },
              );

              if (filteredHistory.isEmpty) {
                return Column(
                  children: [
                    _buildStatsCards(stats, totalEarned, totalSpent),
                    _buildFilterChips(),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _selectedFilter == 'earn' 
                                  ? Icons.check_circle_outline
                                  : _selectedFilter == 'spend'
                                      ? Icons.edit_note_outlined
                                      : Icons.history,
                              size: 64,
                              color: Palette.greyText,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _selectedFilter == 'earn'
                                  ? '적립 내역이 없습니다'
                                  : _selectedFilter == 'spend'
                                      ? '사용 내역이 없습니다'
                                      : '아직 포인트 내역이 없습니다',
                              style: TextStyle(
                                fontFamily: AppFonts.primaryFont,
                                fontSize: 16,
                                color: Palette.greyText,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '루틴을 완료하면 포인트를 적립할 수 있어요',
                              style: TextStyle(
                                fontFamily: AppFonts.primaryFont,
                                fontSize: 14,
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

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {});
                },
                color: Palette.mainRed,
                child: Column(
                  children: [
                    _buildStatsCards(stats, totalEarned, totalSpent),
                    _buildFilterChips(),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: groupedHistory.length,
                        itemBuilder: (context, index) {
                          final dateKey = groupedHistory.keys.elementAt(index);
                          final items = groupedHistory[dateKey]!;
                          
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 날짜 헤더
                              Padding(
                                padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
                                child: Text(
                                  dateKey,
                                  style: TextStyle(
                                    fontFamily: AppFonts.primaryFont,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Palette.black,
                                  ),
                                ),
                              ),
                              // 해당 날짜의 내역들
                              ...items.map((item) => _buildHistoryItem(item)),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 통계 카드
  Widget _buildStatsCards(Map<String, int> stats, int totalEarned, int totalSpent) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 총 적립/사용 카드
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '총 적립',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 12,
                          color: Palette.greyText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${totalEarned}P',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Palette.mainRed,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.grey[300],
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '총 사용',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 12,
                          color: Palette.greyText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${totalSpent}P',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 기간별 통계
          Row(
            children: [
              Expanded(
                child: _buildStatCard('오늘', stats['todayEarned']!, stats['todaySpent']!),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('이번 주', stats['weekEarned']!, stats['weekSpent']!),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('이번 달', stats['monthEarned']!, stats['monthSpent']!),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 개별 통계 카드
  Widget _buildStatCard(String period, int earned, int spent) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            period,
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 11,
              color: Palette.greyText,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.arrow_upward, size: 14, color: Palette.mainRed),
              const SizedBox(width: 4),
              Text(
                '${earned}P',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Palette.mainRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.arrow_downward, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                '${spent}P',
                style: TextStyle(
                  fontFamily: AppFonts.primaryFont,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 필터 칩
  Widget _buildFilterChips() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildFilterChip('전체', 'all'),
          const SizedBox(width: 8),
          _buildFilterChip('적립', 'earn'),
          const SizedBox(width: 8),
          _buildFilterChip('사용', 'spend'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
        });
      },
      selectedColor: Palette.mainRed,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? Colors.white : Palette.black,
      ),
      backgroundColor: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  /// 히스토리 아이템
  Widget _buildHistoryItem(Map<String, dynamic> item) {
    final point = item['point'] as int? ?? 0;
    final type = item['type'] as String? ?? 'earn';
    final description = item['description'] as String? ?? '';
    final createdAt = item['createdAt'] as Timestamp?;

    String timeStr = '';
    if (createdAt != null) {
      final date = createdAt.toDate();
      timeStr = DateFormat('HH:mm', 'ko_KR').format(date);
    }

    final isEarn = type == 'earn';
    final displayPoint = isEarn ? point : point.abs();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isEarn 
                  ? Palette.mainRed.withOpacity(0.1)
                  : Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Icon(
              isEarn ? Icons.check_circle : Icons.edit_note,
              color: isEarn ? Palette.mainRed : Colors.grey[600],
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isEarn 
                            ? Palette.mainRed.withOpacity(0.15)
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isEarn ? '적립' : '사용',
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isEarn ? Palette.mainRed : Colors.grey[700],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        description.isNotEmpty ? description : (isEarn ? '루틴 완료' : '포인트 사용'),
                        style: TextStyle(
                          fontFamily: AppFonts.primaryFont,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Palette.black,
                        ),
                      ),
                    ),
                  ],
                ),
                if (timeStr.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: Palette.greyText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: isEarn 
                  ? Palette.mainRed.withOpacity(0.1)
                  : Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isEarn ? '+${displayPoint}P' : '-${displayPoint}P',
              style: TextStyle(
                fontFamily: AppFonts.primaryFont,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isEarn ? Palette.mainRed : Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
