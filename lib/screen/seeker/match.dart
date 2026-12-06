import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import 'job_details.dart' as details_page;
import '../../navigation/app_layout.dart';

class MatchPage extends StatefulWidget {
  const MatchPage({super.key});

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFF0F4FA);
  static const Color surface = Color(0xFFFAF8FF);
  static const Color lightSurface = Color(0xFFF2F3FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF464555);
  static const Color outline = Color(0xFFC7C4D8);

  String activeTab = 'highest';
  bool loading = true;
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadMatches();
  }

  Future<void> loadMatches() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final res = await ApiService.get('/seeker/matches');
      final list = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        jobs
          ..clear()
          ..addAll(list.map((j) {
            final m = (j['match'] as num).round();
            return <String, dynamic>{
              'id': j['id'],
              'company': j['company'],
              'title': j['title'],
              'englishTitle': (j['experienceLevel'] ?? '').toString(),
              'match': m,
              'matchLabel': j['matchLabel'],
              'location': (j['location'] ?? '').toString(),
              'workType': (j['workType'] ?? '').toString(),
              'salary': (j['salary'] ?? '').toString(),
              'skills': j['skills'],
              'logo': '',
              'color': m >= 90 ? secondary : (m >= 80 ? primary : textColor),
              'icon': m >= 90 ? Icons.bolt : (m >= 80 ? Icons.verified : Icons.stars),
              'filled': m >= 90,
              'newest': j['id'] as int,
            };
          }));
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        loading = false;
        loadError = ApiService.messageOf(error);
      });
    }
  }

  final List<Map<String, dynamic>> jobs = [];

  List<Map<String, dynamic>> get sortedJobs {
    final result = List<Map<String, dynamic>>.from(jobs);

    if (activeTab == 'highest') {
      result.sort(
        (a, b) => (b['match'] as int).compareTo(a['match'] as int),
      );
    } else {
      result.sort(
        (a, b) => (b['newest'] as int).compareTo(a['newest'] as int),
      );
    }

    return result;
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.network(
            'https://lh3.googleusercontent.com/aida-public/AB6AXuA8687pgpUjhwZaKSIrYcALZKEsq2XdNcFRB13Xlgi83hfR8zjwLJScr3aDN0Dd5XCUyK7tLqjM9pz75vUzGmaCCIpYMzNGJPuTFJ2eEkLkqRIprAR9Mam8UTROpr0ZGZXjil0QYk6PhzVJgF_AWYCQJlhBjNm4f4uylywVMgG5TZ36hNRHuOs27n-qjS28iDAUHdTLZ7dDp5ss_ocqN3FXVYjjHq8ReuQC4B1ENRoS-4_KU2g72ais',
            width: 32,
            height: 32,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.work_outline,
              color: primary,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => AppNav.openNotifications(context),
            icon: const Icon(
              Icons.notifications_none,
              color: muted,
              size: 24,
            ),
          ),
          InkWell(
            onTap: () => showMessage('صفحة حسابي'),
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTopControls() {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E7FF),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: primary,
                    size: 16,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'مطابقة بالذكاء الاصطناعي',
                    style: TextStyle(
                      color: primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            InkWell(
              onTap: () => showMessage('تخصيص معايير المطابقة'),
              child: const Row(
                children: [
                  Icon(
                    Icons.tune,
                    size: 18,
                    color: muted,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'تخصيص المعايير',
                    style: TextStyle(
                      fontSize: 11,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // اختيار طريقة ترتيب الوظائف
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFEAEDFF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              buildTabButton(
                label: 'الأعلى توافقاً',
                value: 'highest',
              ),
              buildTabButton(
                label: 'الأحدث وصولاً',
                value: 'newest',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildTabButton({
    required String label,
    required String value,
  }) {
    final selected = activeTab == value;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            activeTab = value;
          });
        },
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? primary : muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildProfileSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تحليل الخوارزمية الفوري',
                  style: TextStyle(
                    fontSize: 11,
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'معدل تطابق ملفك العام',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: secondary,
                      size: 8,
                    ),
                    SizedBox(width: 5),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'مؤهل لـ ',
                              style: TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                            TextSpan(
                              text: '14 فرصة عمل وتدريب',
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            TextSpan(
                              text: ' هذا الأسبوع',
                              style: TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 82,
            height: 82,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 78,
                  height: 78,
                  child: CircularProgressIndicator(
                    value: 0.92,
                    strokeWidth: 5,
                    backgroundColor: const Color(0xFFDAE2FD),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      primaryContainer,
                    ),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '92%',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    Text(
                      'ممتاز',
                      style: TextStyle(
                        fontSize: 9,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSectionTitle() {
    return const Row(
      children: [
        Expanded(
          child: Text(
            'أبرز الفرص المناسبة لك',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        Text(
          'سوق العمل المصري',
          style: TextStyle(
            fontSize: 10,
            color: primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget buildCompanyLogo(String url) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: lightSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty ? const Icon(Icons.business, color: primary, size: 25) : Image.network( url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.business,
          color: primary,
          size: 25,
        ),
      ),
    );
  }

  Widget buildMatchBadge(Map<String, dynamic> job) {
    final int match = job['match'] as int;
    final Color color = job['color'] as Color;
    final bool filled = job['filled'] as bool;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: filled
                ? const Color(0xFF6CF8BB)
                : match >= 89
                    ? const Color(0xFFE2DFFF)
                    : const Color(0xFFE2E7FF),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                job['icon'] as IconData,
                size: 14,
                color: filled ? secondary : color,
              ),
              const SizedBox(width: 4),
              Text(
                '$match%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: filled ? secondary : primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          job['matchLabel'] as String,
          style: TextStyle(
            fontSize: 9,
            color: match >= 90 ? secondary : primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget buildMetadata({
    required IconData icon,
    required String text,
    Color? iconColor,
    bool bold = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: iconColor ?? muted,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            color: bold ? textColor : muted,
            fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget buildSkillChip(String skill) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check,
            color: secondary,
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            skill,
            style: const TextStyle(
              fontSize: 10,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildJobCard(Map<String, dynamic> job) {
    final skills = List<String>.from(job['skills'] as List);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الشركة والمسمى الوظيفي ونسبة التطابق
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildCompanyLogo(job['logo'] as String),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job['company'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job['title'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      job['englishTitle'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              buildMatchBadge(job),
            ],
          ),

          const SizedBox(height: 14),

          // تفاصيل الوظيفة
          Wrap(
            spacing: 12,
            runSpacing: 9,
            children: [
              buildMetadata(
                icon: Icons.location_on_outlined,
                text: job['location'] as String,
              ),
              buildMetadata(
                icon: job['workType'] == 'عن بُعد بالكامل'
                    ? Icons.wifi
                    : job['workType'] == 'تدريب مدفوع'
                        ? Icons.school_outlined
                        : Icons.apartment,
                text: job['workType'] as String,
              ),
              buildMetadata(
                icon: Icons.payments_outlined,
                text: job['salary'] as String,
                iconColor: primary,
                bold: true,
              ),
            ],
          ),

          const SizedBox(height: 14),

          const Text(
            'المهارات المتطابقة مع سيرتك:',
            style: TextStyle(
              fontSize: 11,
              color: muted,
            ),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 6,
            runSpacing: 7,
            children: skills.map(buildSkillChip).toList(),
          ),

          const SizedBox(height: 15),

          // زر تفاصيل الوظيفة
          SizedBox(
            width: double.infinity,
            height: 43,
            child: ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => details_page.JobDetailsPage(jobId: job['id'] as int?),
                  ),
                );
                if (mounted) loadMatches();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: job['match'] == 95
                    ? primary
                    : const Color(0xFFEAEDFF),
                foregroundColor: job['match'] == 95
                    ? Colors.white
                    : primary,
                elevation: job['match'] == 95 ? 1 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    job['match'] == 95
                        ? 'عرض التفاصيل والتقديم'
                        : 'عرض التفاصيل',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Icon(
                    Icons.arrow_back,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildGrowthCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE7FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.insights,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'تحسين فرصة المطابقة',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F0069),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '+8% فاعلية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 11,
                      color: muted,
                      height: 1.7,
                    ),
                    children: [
                      TextSpan(
                        text:
                            'إضافة مشروع عملي يعتمد على تقنية ',
                      ),
                      TextSpan(
                        text: 'Next.js',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text:
                            ' إلى معرض أعمالك سيرفع فرص قبولك في شركات البرمجيات الناشئة بنسبة ملحوظة.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                InkWell(
                  onTap: () {
                    AppNav.seekerTab(context, 4);
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'تحديث السيرة الذاتية الآن',
                        style: TextStyle(
                          fontSize: 11,
                          color: primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.north_west,
                        size: 14,
                        color: primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBottomNavigation() {
    final items = [
      {'icon': Icons.home_outlined, 'label': 'الرئيسية'},
      {'icon': Icons.work_outline, 'label': 'الوظائف'},
      {'icon': Icons.assignment_outlined, 'label': 'الطلبات'},
      {'icon': Icons.auto_awesome, 'label': 'المطابقة'},
      {'icon': Icons.description_outlined, 'label': 'السيرة الذاتية'},
      {'icon': Icons.person_outline, 'label': 'حسابي'},
    ];

    return Container(
      height: 66,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = index == 3;

          return Expanded(
            child: InkWell(
              onTap: () {
                if (!selected) {
                  AppNav.seekerTab(context, index);
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    items[index]['icon'] as IconData,
                    size: 21,
                    color: selected
                        ? primaryContainer
                        : const Color(0xFF777587),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[index]['label'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: selected
                          ? primaryContainer
                          : const Color(0xFF777587),
                    ),
                  ),
                ],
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
          child: Column(
            children: [
              buildHeader(),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kAppMaxWidth,
                    ),
                    child: Container(
                      color: background,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          12,
                          16,
                          20,
                        ),
                        children: [
                          buildTopControls(),
                          const SizedBox(height: 14),
                          buildProfileSummary(),
                          const SizedBox(height: 18),
                          buildSectionTitle(),
                          const SizedBox(height: 12),

                          // الوظائف بترتيب حسب التبويب المختار
                          if (loading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (loadError != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Column(
                                children: [
                                  Text(loadError!, textAlign: TextAlign.center),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: loadMatches,
                                    child: const Text('إعادة المحاولة'),
                                  ),
                                ],
                              ),
                            )
                          else if (sortedJobs.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(child: Text('لا توجد وظائف مطابقة حالياً')),
                            )
                          else
                            ...sortedJobs.map(
                            (job) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: 14,
                              ),
                              child: buildJobCard(job),
                            ),
                          ),

                          const SizedBox(height: 2),
                          buildGrowthCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              buildBottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }
}