import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import 'job_details.dart' as details_page;
import '../../navigation/app_layout.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color primary = Color(0xFF4338CA);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color background = Color(0xFFF0F4FA);
  static const Color textColor = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);
  static const Color teal = Color(0xFF0D9488);

  int _selectedTab = 0;
  bool _isSaved = false;
  Map<String, dynamic>? _featured;
  int _completion = 0;

  String get _firstName {
    final n = Session.name.trim();
    return n.isEmpty ? 'بك' : n.split(' ').first;
  }

  String _s(String key) => (_featured?[key] ?? '').toString();
  String get _featInitials => _s('initials');
  String get _featTitle => _s('title');
  String get _featCompany => _s('company');
  String get _featLocation => _s('location');
  String get _featWork => _s('workType');
  int get _featMatch => (_featured?['match'] as num?)?.round() ?? 0;
  List<String> get _featSkills => _featured?['skills'] is List
      ? List<String>.from((_featured!['skills'] as List).map((e) => e.toString()))
      : <String>[];

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  Future<void> _loadHome() async {
    try {
      final m = await ApiService.get('/seeker/matches');
      final list = m['data'] as List;
      final p = await ApiService.get('/seeker/profile');
      if (!mounted) return;
      setState(() {
        _featured = list.isEmpty ? null : Map<String, dynamic>.from(list.first as Map);
        _isSaved = _featured?['saved'] == true;
        _completion = ((p['data']?['completion']) as num?)?.round() ?? 0;
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> _toggleSaved() async {
    final id = _featured?['id'];
    if (id == null) return;
    try {
      final res = await ApiService.post('/jobs/$id/bookmark');
      if (!mounted) return;
      setState(() {
        _isSaved = res['saved'] == true;
      });
      _showMessage(_isSaved ? 'تم حفظ الوظيفة في المفضلة' : 'تم حذف الوظيفة من المفضلة');
    } catch (error) {
      if (!mounted) return;
      _showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> _openFeatured() async {
    final id = _featured?['id'];
    if (id == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => details_page.JobDetailsPage(jobId: id as int)),
    );
    if (mounted) _loadHome();
  }

  final List<String> _tabs = [
    'الرئيسية',
    'الوظائف',
    'الطلبات',
    'المطابقة',
    'السيرة الذاتية',
    'حسابي',
  ];

  final List<IconData> _tabIcons = [
    Icons.home_rounded,
    Icons.work_outline_rounded,
    Icons.assignment_outlined,
    Icons.auto_awesome,
    Icons.description_outlined,
    Icons.person_outline_rounded,
  ];

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTab = index;
    });

    if (index != 0) {
      AppNav.seekerTab(context, index);
    }
  }

  Widget _buildLogo() {
    return Image.network(
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA8687pgpUjhwZaKSIrYcALZKEsq2XdNcFRB13Xlgi83hfR8zjwLJScr3aDN0Dd5XCUyK7tLqjM9pz75vUzGmaCCIpYMzNGJPuTFJ2eEkLkqRIprAR9Mam8UTROpr0ZGZXjil0QYk6PhzVJgF_AWYCQJlhBjNm4f4uylywVMgG5TZ36hNRHuOs27n-qjS28iDAUHdTLZ7dDp5ss_ocqN3FXVYjjHq8ReuQC4B1ENRoS-4_KU2g72ais',
      width: 36,
      height: 36,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.work_outline,
            color: primary,
          ),
        );
      },
    );
  }

  // Header
  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        border: const Border(
          bottom: BorderSide(
            color: Color(0xFFE8EAFE),
          ),
        ),
      ),
      child: Row(
        children: [
          _buildLogo(),
          const SizedBox(width: 10),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: -0.4,
            ),
          ),
          const Spacer(),

          // Notifications
          InkWell(
            onTap: () {
              AppNav.openNotifications(context);
            },
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF475569),
                      size: 21,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 9),

          // Profile
          InkWell(
            onTap: () {
              _onTabSelected(5);
            },
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primary, primaryContainer],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE0E7FF),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.person_outline,
                color: Colors.white,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Welcome Hero
  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            Color(0xFF4F46E5),
            Color(0xFF4338CA),
          ],
        ),
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.13),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -35,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -35,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: Color(0xFFFFD166),
                      size: 14,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'ذكاء اصطناعي تفاعلي',
                      style: TextStyle(
                        color: Color(0xFFE0E7FF),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text( 'مرحباً بك، $_firstName 👋',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'اكتشف الوظائف والتدريبات المتوافقة مع مهاراتك بدقة الذكاء الاصطناعي، وابنِ مسارك الوظيفي بثقة.',
                style: TextStyle(
                  color: Color(0xFFE0E7FF),
                  fontSize: 12,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 17),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 41,
                      child: ElevatedButton(
                        onPressed: () {
                          _onTabSelected(1);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'استكشف الفرص',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 7),
                            Icon(
                              Icons.arrow_back,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 41,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Row(
                      children: [
                        Text(
                          '14+',
                          style: TextStyle(
                            color: Color(0xFFFFD166),
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'فرصة جديدة',
                          style: TextStyle(
                            color: Color(0xFFE0E7FF),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Section Header
  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    String? trailing,
    VoidCallback? onTrailingTap,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: primary,
          size: 21,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
        if (trailing != null)
          InkWell(
            onTap: onTrailingTap,
            child: Row(
              children: [
                Text(
                  trailing,
                  style: const TextStyle(
                    color: primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Icon(
                  Icons.chevron_left,
                  color: primary,
                  size: 17,
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Featured Job
  Widget _buildJobCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE0E7FF),
                  ),
                ),
                child: Center( child: Text( _featInitials,
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded( child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( _featTitle,
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 5,
                      children: [
                        Text( _featCompany,
                          style: TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '•',
                          style: TextStyle(
                            color: muted,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          _featLocation,
                          style: TextStyle(
                            color: muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFBBF7D0),
                  ),
                ),
                child: Text( 'توافق $_featMatch%',
                  style: TextStyle(
                    color: Color(0xFF047857),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Skills
          Wrap(
            spacing: 6,
            runSpacing: 7,
            children: [
              ..._featSkills.take(3).map((s) => _buildSkillBadge(s)),
              if (_featWork.isNotEmpty)
                _buildSkillBadge(_featWork, isHighlighted: true),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(
            height: 1,
            color: Color(0xFFF1F5F9),
          ),
          const SizedBox(height: 12),

          // Actions
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 39,
                  child: ElevatedButton(
                    onPressed: _openFeatured,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'تقديم الآن',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(
                          Icons.send,
                          size: 15,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              InkWell(
                onTap: _toggleSaved,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Icon(
                    _isSaved
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: _isSaved ? primary : muted,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillBadge(
    String text, {
    bool isHighlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isHighlighted
            ? const Color(0xFFEEF2FF)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isHighlighted
              ? primary
              : const Color(0xFF334155),
          fontSize: 10,
          fontWeight: isHighlighted
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    );
  }

  // Skill Analysis
  Widget _buildSkillAnalysis() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'جاهزية المسار المهني',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'أنت مؤهل بنسبة 78% للوظائف القيادية',
                      style: TextStyle(
                        fontSize: 10,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color(0xFFE0E7FF),
                  ),
                ),
                child: Text( '$_completion%',
                  style: TextStyle(
                    color: primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0.78,
              minHeight: 8,
              backgroundColor: Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(
                primary,
              ),
            ),
          ),
          const SizedBox(height: 17),

          // Roadmap
          Row(
            children: [
              Expanded(
                child: _buildRoadmapStep(
                  title: 'الأساسيات',
                  subtitle: 'مكتمل 100%',
                  icon: Icons.check_circle,
                  iconColor: const Color(0xFF059669),
                  background: const Color(0xFFF8FAFC),
                  borderColor: const Color(0xFFF1F5F9),
                  subtitleColor: const Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _buildRoadmapStep(
                  title: 'TypeScript',
                  subtitle: 'قيد الإنجاز 65%',
                  icon: Icons.pending,
                  iconColor: primary,
                  background: const Color(0xFFEEF2FF),
                  borderColor: const Color(0xFFE0E7FF),
                  subtitleColor: primary,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _buildRoadmapStep(
                  title: 'Next.js & CI',
                  subtitle: 'الخطوة القادمة',
                  icon: Icons.lock_outline,
                  iconColor: const Color(0xFF94A3B8),
                  background: const Color(0xFFF8FAFC),
                  borderColor: const Color(0xFFF1F5F9),
                  subtitleColor: const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoadmapStep({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color background,
    required Color borderColor,
    required Color subtitleColor,
  }) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 96,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 19,
          ),
          const SizedBox(height: 7),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              color: subtitleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Navigation
  Widget _buildBottomNavigation() {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.98),
        border: const Border(
          top: BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_tabs.length, (index) {
          final selected = _selectedTab == index;

          return Expanded(
            child: InkWell(
              onTap: () => _onTabSelected(index),
              child: SizedBox(
                height: 60,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _tabIcons[index],
                      size: 22,
                      color: selected ? primary : muted,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _tabs[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        color: selected ? primary : muted,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: kAppMaxWidth,
              ),
              child: Column(
                children: [
                  _buildHeader(),

                  // Main Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildWelcomeCard(),
                          const SizedBox(height: 22),

                          _buildSectionHeader(
                            title: 'فرص مقترحة لك',
                            icon: Icons.auto_awesome,
                            trailing: 'عرض الكل',
                            onTrailingTap: () {
                              _onTabSelected(1);
                            },
                          ),
                          const SizedBox(height: 12),
                          if (_featured != null)
                            _buildJobCard()
                          else
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: Text('لا توجد فرص مقترحة حالياً')),
                            ),
                          const SizedBox(height: 22),

                          _buildSectionHeader(
                            title: 'تحليل المهارات والمسار',
                            icon: Icons.trending_up,
                          ),
                          const SizedBox(height: 12),
                          _buildSkillAnalysis(),
                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),

                  _buildBottomNavigation(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}