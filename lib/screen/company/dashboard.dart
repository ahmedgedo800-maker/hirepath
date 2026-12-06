
import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import 'create_job.dart' as create_page;
import 'interviews.dart' as iv_page;
import 'candidates.dart' as cand_page;
import 'jobs.dart' as jobs_page;
import '../../navigation/app_layout.dart';
import '../../navigation/app_logo.dart';

class CompanyDashboardPage extends StatefulWidget {
  const CompanyDashboardPage({super.key});

  @override
  State<CompanyDashboardPage> createState() =>
      _CompanyDashboardPageState();
}

class _CompanyDashboardPageState extends State<CompanyDashboardPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF006C49);
  static const Color tertiary = Color(0xFF885500);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surface = Colors.white;
  static const Color surfaceContainer = Color(0xFFEAEDFF);
  static const Color surfaceLow = Color(0xFFF2F3FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF646477);

  int selectedNavIndex = 0;
  bool loading = true;
  Map<String, dynamic> data = {};

  Map<String, dynamic> get stats => data['stats'] is Map
      ? Map<String, dynamic>.from(data['stats'] as Map)
      : <String, dynamic>{};
  Map<String, dynamic> get pipeline => data['pipeline'] is Map
      ? Map<String, dynamic>.from(data['pipeline'] as Map)
      : <String, dynamic>{};
  List<Map<String, dynamic>> listOf(String key) => data[key] is List
      ? (data[key] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()
      : <Map<String, dynamic>>[];
  String get companyName =>
      (data['companyName'] ?? Session.name).toString();

  String _todayText() {
    const days = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    final d = DateTime.now();
    return '${days[d.weekday - 1]}، ${d.day} ${months[d.month - 1]}';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return '${parts[0].substring(0, 1)}.${parts[1].substring(0, 1)}';
  }

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final res = await ApiService.get('/companies/dashboard');
      if (!mounted) return;
      setState(() {
        data = Map<String, dynamic>.from(res['data'] as Map);
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> openCreateJob() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const create_page.CompanyCreateJobPage()),
    );
    if (changed == true && mounted) loadDashboard();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget sectionTitle(
    String title, {
    IconData? icon,
    String? action,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: primary, size: 21),
            const SizedBox(width: 7),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction ?? () => showMessage('سيتم توفير هذه الميزة قريباً'),
              child: Text(
                action,
                style: const TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget panel({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(14),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget welcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [primaryContainer, primary],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.20),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Color(0xFF6FFBBE), size: 9),
                    SizedBox(width: 6),
                    Text(
                      'منظومة الذكاء الاصطناعي نشطة',
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text( _todayText(),
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text( 'مرحباً، $companyName',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              style: TextStyle(
                color: Color(0xFFDAD7FF),
                fontSize: 13,
                height: 1.7,
              ),
              children: [
                TextSpan(text: 'لديك '),
                TextSpan(
                  text: '${stats['applicants'] ?? 0} متقدماً',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan( text: ' على وظائفك، منهم ${stats['topCandidates'] ?? 0} بتوافق 90% فأكثر.', ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: openCreateJob,
                  icon: const Icon(Icons.add_circle_outline, size: 19),
                  label: const Text(
                    'نشر وظيفة جديدة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: primary,
                    backgroundColor: Colors.white,
                    minimumSize: const Size(0, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => showMessage('تقارير التوظيف قريباً'),
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 48,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.analytics_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget statisticCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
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

  Widget statisticsSection() {
    return Column(
      children: [
        sectionTitle('المؤشرات السريعة', action: 'محدث الآن'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            statisticCard(
              title: 'الوظائف النشطة', value: '${stats['activeJobs'] ?? 0}', subtitle: 'متاحة حالياً',
              icon: Icons.business_center_outlined,
              color: primary,
            ),
            statisticCard(
              title: 'إجمالي المتقدمين', value: '${stats['applicants'] ?? 0}', subtitle: 'طلب مستلم',
              icon: Icons.groups_outlined,
              color: secondary,
            ),
            statisticCard(
              title: 'المقابلات', value: '${stats['upcomingInterviews'] ?? 0}', subtitle: 'قادمة / بانتظار التأكيد',
              icon: Icons.calendar_month_outlined,
              color: tertiary,
            ),
            statisticCard(
              title: 'متوسط التوافق', value: '${stats['avgMatch'] ?? 0}%', subtitle: 'لكل المتقدمين',
              icon: Icons.auto_awesome,
              color: primary,
            ),
          ],
        ),
      ],
    );
  }

  Widget statusItem(String title, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
      decoration: BoxDecoration(
        color: surfaceLow,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 10, color: muted),
            ),
          ),
          Text(
            count,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget pipelineSection() {
    final stages = [
      {'title': 'قيد المراجعة', 'count': '${pipeline['review'] ?? 0}', 'color': primary},
      {'title': 'مؤهل للمقابلة', 'count': '${pipeline['shortlisted'] ?? 0}', 'color': primaryContainer},
      {'title': 'مقابلة محجوزة', 'count': '${pipeline['interview'] ?? 0}', 'color': const Color(0xFFFFB95F)},
      {'title': 'مقبول / عرض عمل', 'count': '${pipeline['hired'] ?? 0}', 'color': secondary},
      {'title': 'مرفوض / غير مؤهل', 'count': '${pipeline['rejected'] ?? 0}', 'color': const Color(0xFFC7C4D8)},
    ];

    return Column(
      children: [
        sectionTitle(
          'نظرة عامة على حالات الطلبات',
          icon: Icons.pie_chart_outline,
          action: '142 طلباً',
        ),
        panel(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  children: [
                    Expanded(
                      flex: 45,
                      child: Container(height: 12, color: primary),
                    ),
                    Expanded(
                      flex: 27,
                      child: Container(height: 12, color: primaryContainer),
                    ),
                    Expanded(
                      flex: 13,
                      child: Container(height: 12, color: const Color(0xFFFFB95F)),
                    ),
                    Expanded(
                      flex: 8,
                      child: Container(height: 12, color: secondary),
                    ),
                    Expanded(
                      flex: 7,
                      child: Container(height: 12, color: const Color(0xFFC7C4D8)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stages.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 7,
                  mainAxisSpacing: 7,
                  childAspectRatio: 2.8,
                ),
                itemBuilder: (context, index) {
                  final stage = stages[index];
                  return statusItem(
                    stage['title'] as String,
                    stage['count'] as String,
                    stage['color'] as Color,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget jobItem({
    required IconData icon,
    required Color color,
    required String title,
    required String details,
    required String applicants,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        onTap: () => showMessage('تفاصيل الوظيفة: $title'),
        borderRadius: BorderRadius.circular(13),
        child: panel(
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: secondary.withOpacity(0.09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  applicants,
                  style: const TextStyle(
                    color: secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              const Icon(Icons.chevron_right, color: muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget jobsSection() {
    final jobs = listOf('recentJobs');
    const icons = [Icons.code, Icons.draw_outlined, Icons.memory];
    final colors = [primary, secondary, tertiary];
    return Column(
      children: [
        sectionTitle(
          'أحدث الوظائف',
          icon: Icons.work_outline,
          action: 'عرض الكل (${stats['activeJobs'] ?? 0})',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const jobs_page.CompanyJobsPage()),
          ),
        ),
        if (jobs.isEmpty)
          panel(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text('لم تنشر أي وظيفة بعد', style: TextStyle(color: muted)),
              ),
            ),
          ),
        for (var i = 0; i < jobs.length; i++)
          jobItem(
            icon: icons[i % icons.length],
            color: colors[i % colors.length],
            title: jobs[i]['title'].toString(),
            details: [jobs[i]['type'], jobs[i]['location']]
                .where((e) => e.toString().isNotEmpty)
                .join(' • '),
            applicants: '${jobs[i]['applicants']} متقدم',
          ),
      ],
    );
  }

  Widget networkImage(
    String url, {
    double width = 48,
    double height = 48,
    double radius = 12,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: surfaceContainer,
            child: const Icon(Icons.person, color: primary),
          );
        },
      ),
    );
  }

  Widget interviewSection() {
    final list = listOf('upcomingInterviews');
    return Column(
      children: [
        sectionTitle(
          'المقابلات القادمة',
          icon: Icons.event_available,
          action: 'عرض الكل',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const iv_page.CompanyInterviewsPage()),
          ),
        ),
        if (list.isEmpty)
          panel(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text('لا توجد مقابلات قادمة', style: TextStyle(color: muted)),
              ),
            ),
          ),
        for (final i in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: panel(
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i['title'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textColor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(i['candidate'] ?? '').toString().isEmpty ? 'مرشح' : i['candidate']} • ${i['date']} ${i['slot'] ?? ''}',
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    i['status'] == 'pending' ? 'بانتظار التأكيد' : 'مؤكدة',
                    style: const TextStyle(fontSize: 10, color: tertiary, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget skillChip(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: secondary.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: secondary, size: 13),
          const SizedBox(width: 4),
          Text(
            title,
            style: const TextStyle(
              color: secondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget matchGauge(String percentage) {
    return SizedBox(
      width: 49,
      height: 49,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 47,
            height: 47,
            child: CircularProgressIndicator(
              value: double.parse(percentage.replaceAll('%', '')) / 100,
              strokeWidth: 3.5,
              backgroundColor: surfaceContainer,
              valueColor: const AlwaysStoppedAnimation<Color>(secondary),
            ),
          ),
          Text(
            percentage,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget candidateCard({
    required String name,
    required String job,
    required String education,
    required String percentage,
    required String image,
    required List<String> skills,
    required String matchedJob,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                networkImage(image),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        job,
                        style: const TextStyle(fontSize: 11, color: muted),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(Icons.school, size: 14, color: muted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              education,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                color: muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                matchGauge(percentage),
              ],
            ),
            const SizedBox(height: 13),
            Wrap(
              spacing: 6,
              runSpacing: 7,
              children: skills.map(skillChip).toList(),
            ),
            const SizedBox(height: 13),
            const Divider(height: 1, color: surfaceContainer),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(fontSize: 10, color: muted),
                      children: [
                        const TextSpan(text: 'تطابق عالي مع وظيفة: '),
                        TextSpan(
                          text: matchedJob,
                          style: const TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => showMessage('عرض ملف $name'),
                  style: TextButton.styleFrom(
                    backgroundColor: surfaceContainer,
                    foregroundColor: primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'عرض الملف',
                        style: TextStyle(fontSize: 11),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget candidatesSection() {
    final list = listOf('topCandidates');
    return Column(
      children: [
        sectionTitle(
          'أعلى المرشحين توافقاً',
          icon: Icons.smart_toy_outlined,
          action: 'عرض الكل',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const cand_page.CompanyCandidatesPage()),
          ),
        ),
        if (list.isEmpty)
          panel(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text('لا يوجد متقدمون بعد', style: TextStyle(color: muted)),
              ),
            ),
          ),
        for (final c in list)
          candidateCard(
            name: c['name'].toString(),
            job: c['jobTitle'].toString(),
            education: c['education'].toString(),
            percentage: '${c['score']}%',
            image: '',
            skills: List<String>.from((c['skills'] as List).map((e) => e.toString())),
            matchedJob: c['jobTitle'].toString(),
          ),
      ],
    );
  }

  Widget applicationItem({
    required String initials,
    required String name,
    required String job,
    required String time,
    required String status,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: panel(
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$job • $time',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: color.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 3),
            IconButton(
              onPressed: () => showMessage('استعراض ملف $name'),
              icon: const Icon(Icons.arrow_forward, size: 17),
              color: muted,
              constraints: const BoxConstraints(
                minWidth: 30,
                minHeight: 35,
              ),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget applicationsSection() {
    final list = listOf('recentApplications');
    const labels = {
      'submitted': 'جديد',
      'reviewed': 'قيد الفحص',
      'shortlisted': 'مؤهل',
      'interview': 'مقابلة',
      'hired': 'مقبول',
      'rejected': 'مرفوض',
    };
    return Column(
      children: [
        sectionTitle(
          'أحدث طلبات التقديم',
          icon: Icons.history_edu,
          action: 'سجل الطلبات',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const cand_page.CompanyCandidatesPage()),
          ),
        ),
        if (list.isEmpty)
          panel(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text('لا توجد طلبات بعد', style: TextStyle(color: muted)),
              ),
            ),
          ),
        for (final a in list)
          applicationItem(
            initials: _initials(a['name'].toString()),
            name: a['name'].toString(),
            job: a['jobTitle'].toString(),
            time: a['timeAgo'].toString(),
            status: labels[a['status']] ?? a['status'].toString(),
            color: a['status'] == 'rejected' ? muted : (a['status'] == 'hired' ? secondary : primary),
          ),
      ],
    );
  }

  Widget eventCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB95F).withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.school_outlined,
              color: tertiary,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ملتقى توظيف خريجي 2025',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'تصفح أكثر من 400 سيرة ذاتية جاهزة للمقابلة الفورية',
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.5,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => showMessage('استكشاف ملتقى التوظيف'),
            icon: const Icon(Icons.arrow_forward, color: textColor),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const AppLogo(),
          const Spacer(),
          IconButton(
            onPressed: () => AppNav.openNotifications(context),
            icon: const Icon(Icons.notifications_none, color: muted),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 19),
          ),
        ],
      ),
    );
  }

  Widget bottomNavigation() {
    final items = [
      {'icon': Icons.dashboard_outlined, 'label': 'لوحة التحكم'},
      {'icon': Icons.business_center_outlined, 'label': 'الوظائف'},
      {'icon': Icons.groups_outlined, 'label': 'المرشحين'},
      {'icon': Icons.video_call_outlined, 'label': 'المقابلات'},
      {'icon': Icons.domain_outlined, 'label': 'ملف الشركة'},
    ];

    return Container(
      height: 66,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final selected = selectedNavIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () {
                if (index != 0) {
                  AppNav.companyTab(context, index);
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    items[index]['icon'] as IconData,
                    color: selected ? primary : muted,
                    size: 23,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[index]['label'] as String,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 9,
                      color: selected ? primary : muted,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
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
              header(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 25),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (loading)
                            const Padding(
                              padding: EdgeInsets.all(30),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          welcomeCard(),
                          const SizedBox(height: 22),
                          statisticsSection(),
                          const SizedBox(height: 22),
                          pipelineSection(),
                          const SizedBox(height: 22),
                          jobsSection(),
                          const SizedBox(height: 22),
                          interviewSection(),
                          const SizedBox(height: 22),
                          candidatesSection(),
                          const SizedBox(height: 22),
                          applicationsSection(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              bottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }
}
