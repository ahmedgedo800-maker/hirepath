
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import '../../navigation/app_layout.dart';

const Color primaryColor = Color(0xFF3525CD);
const Color secondaryColor = Color(0xFF006C49);
const Color backgroundColor = Color(0xFFF0F4FA);
const Color surfaceColor = Color(0xFFFFFFFF);
const Color lightSurfaceColor = Color(0xFFF2F3FF);
const Color textColor = Color(0xFF131B2E);
const Color mutedColor = Color(0xFF646779);

class CvPage extends StatefulWidget {
  const CvPage({super.key});

  @override
  State<CvPage> createState() => _CvPageState();
}

class _CvPageState extends State<CvPage> {
  bool isUploading = false;
  String cvFileName = 'لم يتم رفع ملف بعد';
  Map<String, dynamic> profile = {};
  List<String> skills = [];
  int completion = 0;

  String get fullName => (profile['fullName'] ?? Session.name).toString();
  String get headline {
    final parts = <String>[
      (profile['headline'] ?? '').toString(),
      (profile['major'] ?? '').toString(),
    ].where((e) => e.trim().isNotEmpty).toList();
    return parts.isEmpty ? 'أضف مسماك الوظيفي من الإعدادات' : parts.join(' • ');
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final res = await ApiService.get('/seeker/profile');
      final p = Map<String, dynamic>.from(res['data'] as Map);
      if (!mounted) return;
      setState(() {
        profile = p;
        skills = List<String>.from((p['skills'] as List).map((e) => e.toString()));
        completion = (p['completion'] as num?)?.round() ?? 0;
        final cv = p['cvFileName'];
        if (cv != null && cv.toString().isNotEmpty) cvFileName = cv.toString();
      });
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> saveSkills(List<String> next) async {
    try {
      final res = await ApiService.put('/seeker/profile', {'skills': next});
      final p = Map<String, dynamic>.from(res['data'] as Map);
      if (!mounted) return;
      setState(() {
        skills = List<String>.from((p['skills'] as List).map((e) => e.toString()));
        completion = (p['completion'] as num?)?.round() ?? completion;
      });
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> addSkill() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة مهارة'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'مثال: React.js'),
            onSubmitted: (v) => Navigator.pop(dialogContext, v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
    final skill = (value ?? '').trim();
    if (skill.isEmpty) return;
    if (skills.any((s) => s.toLowerCase() == skill.toLowerCase())) {
      showMessage('المهارة موجودة بالفعل');
      return;
    }
    await saveSkills([...skills, skill]);
  }

  Future<void> removeSkill(String skill) async {
    await saveSkills(skills.where((s) => s != skill).toList());
    if (mounted) showMessage('تم حذف المهارة');
  }
  int selectedNavIndex = 4;

  final String logoUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA8687pgpUjhwZaKSIrYcALZKEsq2XdNcFRB13Xlgi83hfR8zjwLJScr3aDN0Dd5XCUyK7tLqjM9pz75vUzGmaCCIpYMzNGJPuTFJ2eEkLkqRIprAR9Mam8UTROpr0ZGZXjil0QYk6PhzVJgF_AWYCQJlhBjNm4f4uylywVMgG5TZ36hNRHuOs27n-qjS28iDAUHdTLZ7dDp5ss_ocqN3FXVYjjHq8ReuQC4B1ENRoS-4_KU2g72ais';

  final String profileImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCpjfp3CGLyQ7oWOj0_lRV4HpKChgLM0rHYB9uxES8jcPWJXFwq933CaobjlBzo-O5I6HujDjs2-fR7ULCdZLQnDPimJy9M84RT5kBdZ0aLImYxLnD6my9p3rAUU6MV99PjmW-uoOjumDrw7KjYeC4DjEpyGEG2SObihNfv3CdFs92iN6PjoKO3f2JGFTU8MUm2hHwLgzAxxrVcfnADr_wMPARjfbC2nXTbQXy9Xh3AV0O5-1YY0GqS6GMAk2_K1l9xjm0EoS-YgnyliQ';

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> pickCvFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null || result.files.isEmpty) return;

      final pickedName = result.files.single.name;
      setState(() {
        isUploading = true;
      });
      await ApiService.put('/seeker/profile', {'cvFileName': pickedName});
      if (!mounted) return;
      setState(() {
        cvFileName = pickedName;
        isUploading = false;
      });
      showMessage('تم حفظ ملف السيرة الذاتية بنجاح');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isUploading = false;
      });
      showMessage(e is ApiException ? e.message : 'حدث خطأ أثناء اختيار الملف');
    }
  }

  void handleAction(String action) {
    showMessage('$action - سيتم تفعيل هذه الخاصية لاحقاً');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                      child: Column(
                        children: [
                          _buildProfileCard(),
                          _buildAnalysisCard(),
                          _buildSkillsCard(),
                          _buildProjectsCard(),
                          _buildEducationCard(),
                          _buildActionButtons(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomNavigation(),
      ),
    );
  }

  // Header
  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.network(
            logoUrl,
            width: 34,
            height: 34,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.work_outline,
              color: primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'HirePath',
            style: TextStyle(
              color: textColor,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => AppNav.openNotifications(context),
            icon: const Icon(
              Icons.notifications_none,
              color: mutedColor,
              size: 25,
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // Common card
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  // Profile card
  Widget _buildProfileCard() {
    return _card(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipOval(
                    child: Image.network(
                      profileImageUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 64,
                        color: lightSurfaceColor,
                        child: const Icon(
                          Icons.person,
                          size: 36,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 21,
                      height: 21,
                      decoration: const BoxDecoration(
                        color: secondaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 13), Expanded( child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( fullName,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      headline,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: mutedColor,
                      ),
                    ),
                    SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 15,
                          color: secondaryColor,
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'ملف مكتمل بنسبة $completion%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: secondaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: lightSurfaceColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  color: primaryColor,
                  size: 23,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cvFileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'آخر تحديث: منذ يومين',
                        style: TextStyle(
                          fontSize: 10,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                OutlinedButton.icon(
                  onPressed: isUploading ? null : pickCvFile,
                  icon: isUploading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload, size: 16),
                  label: Text(
                    isUploading ? 'جاري القراءة' : 'تحديث PDF',
                    style: const TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor,
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Section title
  Widget _sectionTitle({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFEAEAFF),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: primaryColor, size: 20),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: mutedColor,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  // ATS analysis
  Widget _buildAnalysisCard() {
    return _card(
      child: Column(
        children: [
          _sectionTitle(
            icon: Icons.insights,
            title: 'تحليل التوافق الذكي (ATS)',
            subtitle: 'تقييم الجاهزية لسوق العمل التقني',
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFCCF8E5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'ممتاز جداً',
                style: TextStyle(
                  fontSize: 10,
                  color: secondaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightSurfaceColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 62,
                  height: 62,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 58,
                        height: 58,
                        child: CircularProgressIndicator(
                          value: 0.88,
                          strokeWidth: 5,
                          backgroundColor: const Color(0xFFDAE2FD),
                          valueColor: const AlwaysStoppedAnimation(
                            primaryColor,
                          ),
                        ),
                      ),
                      const Text(
                        '88%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'جاهزية التقديم للشركات',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'سيرتك مهيأة لاجتياز فلاتر وأنظمة التوظيف بنجاح.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: mutedColor,
                        ),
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

  // Skill chip
  Widget _skillChip(
    String name, {
    bool recommended = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 6, bottom: 7),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: recommended
            ? const Color(0xFFE2E7FF)
            : const Color(0xFFEAEAFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            recommended ? Icons.trending_up : Icons.check,
            size: 14,
            color: recommended ? const Color(0xFF885500) : primaryColor,
          ),
          const SizedBox(width: 4),
          Text(
            name,
            style: TextStyle(
              fontSize: 11,
              color: recommended ? mutedColor : primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Skills
  Widget _buildSkillsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.code,
            title: 'المهارات المكتشفة بالـ CV',
            trailing: Text( '${skills.length} مهارة',
              style: TextStyle(fontSize: 10, color: mutedColor),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'المهارات الأساسية المعتمدة',
            style: TextStyle(
              fontSize: 11,
              color: mutedColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            children: [
              ...skills.map(
                (s) => GestureDetector(
                  onLongPress: () => removeSkill(s),
                  child: _skillChip(s),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('إضافة مهارة'),
                onPressed: addSkill,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'قيد التعلم وموصى بها لسوق العمل',
            style: TextStyle(
              fontSize: 11,
              color: mutedColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            children: [
              _skillChip('Next.js', recommended: true),
              _skillChip('TypeScript', recommended: true),
            ],
          ),
        ],
      ),
    );
  }

  // Project item
  Widget _projectItem({
    required String title,
    required String description,
    required String footer,
    String? badge,
    String? date,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: lightSurfaceColor,
        borderRadius: BorderRadius.circular(10),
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
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCCF8E5),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 10,
                      color: secondaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (date != null)
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 10,
                    color: mutedColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 11,
              height: 1.6,
              color: mutedColor,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.terminal, size: 15, color: primaryColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  footer,
                  style: const TextStyle(
                    fontSize: 10,
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Projects and experience
  Widget _buildProjectsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.rocket_launch,
            title: 'المشاريع والخبرات',
          ),
          const SizedBox(height: 15),
          _projectItem(
            title: 'منصة تجارة إلكترونية متكاملة',
            badge: 'امتياز',
            description:
                'مشروع التخرج الجامعي: تطبيق متكامل باستخدام React و Firebase لإدارة المنتجات، سلة المشتريات، وبوابة دفع إلكتروني تدعم الدفع المحلي.',
            footer: 'React • Firebase • Context API',
          ),
          const SizedBox(height: 10),
          _projectItem(
            title: 'متدرب واجهات أمامية (Front-End Intern)',
            date: 'صيف 2023 (3 أشهر)',
            description:
                'شركة حلول برمجية بالقاهرة\nالمشاركة في إعادة بناء لوحات التحكم للمستخدمين وتحسين سرعة استجابة صفحات الويب عبر Tailwind CSS ومكونات React التفاعلية.',
            footer: 'Tailwind CSS • React',
          ),
        ],
      ),
    );
  }

  // Education row
  Widget _educationItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Color iconColor = primaryColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: lightSurfaceColor,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: iconColor, size: 21),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: mutedColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Education and certificates
  Widget _buildEducationCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.school,
            title: 'التعليم والشهادات',
          ),
          const SizedBox(height: 17),
          _educationItem(
            icon: Icons.account_balance,
            title: 'بكالوريوس علوم الحاسب والمعلومات',
            subtitle: 'جامعة القاهرة • دفعة 2024',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, color: Color(0xFFE2E7FF)),
          ),
          _educationItem(
            icon: Icons.verified,
            iconColor: secondaryColor,
            title: 'شهادة إتمام مسار تطوير الويب',
            subtitle: 'مبادرة مصر الرقمية (DEBI) • وزارة الاتصالات',
          ),
        ],
      ),
    );
  }

  // Action buttons
  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 49,
            child: ElevatedButton.icon(
              onPressed: () => handleAction('تحميل السيرة الذاتية PDF'),
              icon: const Icon(Icons.download, size: 21),
              label: const Text(
                'تحميل السيرة الذاتية PDF',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            height: 49,
            child: OutlinedButton.icon(
              onPressed: () => handleAction('مشاركة الرابط المهني'),
              icon: const Icon(Icons.share, size: 20),
              label: const Text(
                'مشاركة الرابط المهني',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: textColor,
                backgroundColor: Colors.white,
                side: BorderSide.none,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Bottom navigation
  Widget _buildBottomNavigation() {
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
        color: Colors.white.withValues(alpha: 0.97),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final selected = selectedNavIndex == index;
          final item = items[index];

          return Expanded(
            child: InkWell(
              onTap: () {
                if (index != 4) {
                  AppNav.seekerTab(context, index);
                }
              },
              child: SizedBox(
                height: 64,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      size: 21,
                      color: selected ? primaryColor : mutedColor,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['label'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                        color: selected ? primaryColor : mutedColor,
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
}
