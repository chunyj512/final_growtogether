import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../data/package_data.dart';
import '../../theme/palette.dart';
import '../../theme/fonts.dart';
import '../../providers/partner_provider.dart';
import 'package_detail_modal.dart';

class PackageSelectionScreen extends StatefulWidget {
  const PackageSelectionScreen({super.key});

  @override
  State<PackageSelectionScreen> createState() => _PackageSelectionScreenState();
}

class _PackageSelectionScreenState extends State<PackageSelectionScreen> {
  final Set<String> _selectedPackages = {};
  bool _isSaving = false;
  bool _isLoading = true;

  final Map<String, List<String>> _packageCategories = {
    '양육 철학 패키지': ['몬테소리 팩', '애착 육아 팩', '자율 존중 팩'],
    '생활 & 상황 맞춤 패키지': ['맞벌이 부모 팩', '워킹맘&대디 팩', '조부모 돌봄 팩'],
    '문제 해결 & 특수 상황 팩': ['편식 해결 팩', '분리 불안 팩', '발달 지연 케어 팩'],
  };

  @override
  void initState() {
    super.initState();
    _loadCurrentPackages();
  }

  /// ID를 패키지 이름으로 변환
  String _getPackageName(String packageId) {
    const map = {
      'montessori': '몬테소리 팩',
      'attachment': '애착 육아 팩',
      'autonomy': '자율 존중 팩',
      'working_parent': '맞벌이 부모 팩',
      'working_mom_dad': '워킹맘&대디 팩',
      'grandparents': '조부모 돌봄 팩',
      'picky_eating': '편식 해결 팩',
      'separation_anxiety': '분리 불안 팩',
      'development_delay': '발달 지연 케어 팩',
    };
    return map[packageId] ?? '';
  }

  /// 현재 선택된 패키지 로드
  Future<void> _loadCurrentPackages() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      final childId = partnerProvider.sharedChildId ?? user.uid;
      
      final doc = await FirebaseFirestore.instance
          .collection('children')
          .doc(childId)
          .get();

      if (doc.exists && doc.data() != null) {
        final selectedPackageIds = doc.data()!['selectedPackages'] as List<dynamic>? ?? [];
        final packageNames = selectedPackageIds
            .map((id) => _getPackageName(id.toString()))
            .where((name) => name.isNotEmpty)
            .toSet();

        setState(() {
          _selectedPackages.addAll(packageNames);
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('패키지 로드 실패: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 패키지 이름을 ID로 변환
  String _getPackageId(String packageName) {
    const map = {
      '몬테소리 팩': 'montessori',
      '애착 육아 팩': 'attachment',
      '자율 존중 팩': 'autonomy',
      '맞벌이 부모 팩': 'working_parent',
      '워킹맘&대디 팩': 'working_mom_dad',
      '조부모 돌봄 팩': 'grandparents',
      '편식 해결 팩': 'picky_eating',
      '분리 불안 팩': 'separation_anxiety',
      '발달 지연 케어 팩': 'development_delay',
    };
    return map[packageName] ?? '';
  }

  /// Firestore에 패키지 선택 저장
  Future<void> _savePackagesToFirestore() async {
    if (_selectedPackages.isEmpty) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('로그인이 필요합니다');
      }

      // 공유 childId 사용 (배우자 연동 시)
      final partnerProvider = Provider.of<PartnerProvider>(context, listen: false);
      final childId = partnerProvider.sharedChildId ?? user.uid;

      // 패키지 이름을 ID로 변환
      final packageIds = _selectedPackages
          .map((name) => _getPackageId(name))
          .where((id) => id.isNotEmpty)
          .toList();

      if (packageIds.isEmpty) {
        throw Exception('유효한 패키지가 없습니다.');
      }

      print('패키지 저장 시작: childId=$childId, packages=$packageIds');

      // Firestore 문서 존재 여부 확인
      final docRef = FirebaseFirestore.instance.collection('children').doc(childId);
      final docSnapshot = await docRef.get();

      if (docSnapshot.exists) {
        // 문서가 존재하면 기존 패키지와 병합 (중복 제거)
        final existingData = docSnapshot.data()!;
        final existingPackages = (existingData['selectedPackages'] as List<dynamic>?) ?? [];
        
        // 기존 패키지와 새 패키지 병합
        final mergedPackages = <String>{};
        mergedPackages.addAll(existingPackages.map((e) => e.toString()));
        mergedPackages.addAll(packageIds);
        
        await docRef.update({
          'selectedPackages': mergedPackages.toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('기존 문서 업데이트 완료 (병합): ${mergedPackages.length}개 패키지');
      } else {
        // 문서가 없으면 생성
        await docRef.set({
          'selectedPackages': packageIds,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('새 문서 생성 완료');
      }

      print('✅ 패키지 저장 완료: $packageIds');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${packageIds.length}개의 패키지가 적용되었습니다.'),
            backgroundColor: Palette.mainRed,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('❌ 패키지 저장 실패: $e');
      print('스택 트레이스: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('패키지 저장 실패: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showPackageDetail(String packageName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PackageDetailModal(
        packageName: packageName,
        onApply: () {
          setState(() {
            // 단순히 선택만 추가 (적용중 상태는 설정하지 않음)
            _selectedPackages.add(packageName);
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  void _togglePackageSelection(String packageName) {
    setState(() {
      if (_selectedPackages.contains(packageName)) {
        _selectedPackages.remove(packageName);
      } else {
        _selectedPackages.add(packageName);
      }
    });
  }

  /// 모든 패키지 목록 가져오기
  List<String> _getAllPackages() {
    return _packageCategories.values.expand((packages) => packages).toList();
  }

  /// 전부 선택/해제
  void _toggleSelectAll() {
    setState(() {
      final allPackages = _getAllPackages();
      final allSelected = allPackages.every((pkg) => _selectedPackages.contains(pkg));
      
      if (allSelected) {
        // 전부 선택되어 있으면 전부 해제
        _selectedPackages.clear();
      } else {
        // 하나라도 선택 안 되어 있으면 전부 선택
        _selectedPackages.addAll(allPackages);
      }
    });
  }

  void _applyPackages() {
    if (_selectedPackages.isEmpty) return;
    
    // Firestore에 저장
    _savePackagesToFirestore().then((_) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              '패키지 적용 완료',
              style: TextStyle(fontFamily: AppFonts.primaryFont),
            ),
            content: Text(
              '${_selectedPackages.length}개의 패키지가 적용되었습니다.\n루틴 추천 시 선택한 패키지가 반영됩니다.',
              style: TextStyle(fontFamily: AppFonts.primaryFont),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(
                  '확인',
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    color: Palette.mainRed,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Palette.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Palette.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Palette.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Palette.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '상황에 맞는 육아 패키지를 선택하세요!',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Palette.mainRed,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _toggleSelectAll,
                  child: Text(
                    _getAllPackages().every((pkg) => _selectedPackages.contains(pkg))
                        ? '전부 해제'
                        : '전부 선택',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 14,
                      color: Palette.mainRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: _packageCategories.length,
              itemBuilder: (context, index) {
                final category = _packageCategories.keys.elementAt(index);
                final packages = _packageCategories[category]!;
                
                return _buildCategorySection(category, packages);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedPackages.isNotEmpty && !_isSaving ? _applyPackages : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.mainRed,
                disabledBackgroundColor: Palette.greyBorder,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      '나만의 맞춤 패키지 적용하기',
                      style: TextStyle(
                        fontFamily: AppFonts.primaryFont,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(String category, List<String> packages) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            category,
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Palette.black,
            ),
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: packages.length,
            itemBuilder: (context, index) {
              final packageName = packages[index];
              return _buildPackageCard(packageName);
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildPackageCard(String packageName) {
    final packageData = PackageData.getPackageDetails()[packageName];
    if (packageData == null) return const SizedBox.shrink();

    final isSelected = _selectedPackages.contains(packageName);

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFFFF0F0) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? Palette.mainRed : Palette.greyBorder,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  packageName,
                  style: TextStyle(
                    fontFamily: AppFonts.primaryFont,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Palette.mainRed : Palette.black,
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Palette.mainRed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            packageData['shortDescription'] as String? ?? 
            (packageData['description'] as String? ?? '').split('\n').first,
            style: TextStyle(
              fontFamily: AppFonts.primaryFont,
              fontSize: 12,
              color: Palette.black,
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showPackageDetail(packageName),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: isSelected ? Palette.mainRed : Palette.greyBorder,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    '자세히',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: isSelected ? Palette.mainRed : Palette.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _togglePackageSelection(packageName),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected
                        ? Palette.mainRed
                        : Palette.greyBackground,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    isSelected ? '선택해제' : '선택',
                    style: TextStyle(
                      fontFamily: AppFonts.primaryFont,
                      fontSize: 12,
                      color: isSelected ? Colors.white : Palette.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

