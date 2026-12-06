
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import 'job_application.dart' as apply_page;
import '../../navigation/app_nav.dart';
import '../../navigation/app_layout.dart';

const Color primaryColor = Color(0xFF3525CD);
const Color secondaryColor = Color(0xFF006C49);
const Color pageColor = Color(0xFFFAF8FF);
const Color textColor = Color(0xFF131B2E);
const Color mutedColor = Color(0xFF464555);
const Color surfaceColor = Color(0xFFF2F3FF);

class JobDetailsPage extends StatefulWidget {
  final int? jobId;

  const JobDetailsPage({super.key, this.jobId});

  @override
  State<JobDetailsPage> createState() => _JobDetailsPageState();
}

class _JobDetailsPageState extends State<JobDetailsPage> {
  bool isSaved = false;
  bool loading = true;
  String? loadError;
  Map<String, dynamic> job = {};

  String get jobTitle => (job['title'] ?? '').toString();
  String get companyName => (job['company'] ?? '').toString();
  String get workType => (job['workType'] ?? '').toString();
  String get jobLocation => (job['location'] ?? '').toString();
  String get salaryText => (job['salary'] ?? 'غير محدد').toString();
  int get matchValue =>
      job['match'] is num ? (job['match'] as num).round().clamp(0, 100) : 0;
  List<String> get skillsList => job['skills'] is List
      ? List<String>.from((job['skills'] as List).map((e) => e.toString()))
      : <String>[];
  List<String> get benefitsList => job['benefits'] is List
      ? List<String>.from((job['benefits'] as List).map((e) => e.toString()))
      : <String>[];
  Map<String, dynamic> get info => job['companyInfo'] is Map
      ? Map<String, dynamic>.from(job['companyInfo'] as Map)
      : <String, dynamic>{};

  String get levelText {
    switch ((job['experienceLevel'] ?? '').toString()) {
      case 'fresh_grad':
        return 'حديث التخرج';
      case 'intern':
        return 'متدرب';
      case 'junior':
        return 'مبتدئ (0 - 2 سنة)';
      case 'mid':
        return 'متوسط الخبرة';
      case 'senior':
        return 'خبير';
      default:
        return (job['experienceLevel'] ?? '').toString();
    }
  }

  String orDash(dynamic v) {
    final s = (v ?? '').toString().trim();
    return s.isEmpty ? '—' : s;
  }

  @override
  void initState() {
    super.initState();
    loadJob();
  }

  Future<void> loadJob() async {
    if (widget.jobId == null) {
      setState(() {
        loading = false;
        loadError = 'الوظيفة غير محددة';
      });
      return;
    }
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final res = await ApiService.get('/jobs/${widget.jobId}');
      if (!mounted) return;
      setState(() {
        job = Map<String, dynamic>.from(res['data'] as Map);
        isSaved = job['saved'] == true;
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

  Future<void> toggleSave() async {
    try {
      final res = await ApiService.post('/jobs/${widget.jobId}/bookmark');
      if (!mounted) return;
      setState(() {
        isSaved = res['saved'] == true;
      });
      showMessage(isSaved ? 'تم حفظ الوظيفة' : 'تم إلغاء حفظ الوظيفة');
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  Widget errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              loadError ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Cairo', color: mutedColor),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadJob,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> descriptionBullets() {
    final lines = (job['description'] ?? '')
        .toString()
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      return [bulletPoint('لم تضف الشركة وصفاً تفصيلياً لهذه الوظيفة بعد.')];
    }
    return lines.map(bulletPoint).toList();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> copyText(String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    showMessage(message);
  }

  void shareJob() {
    copyText(
      'وظيفة: $jobTitle\n'
      '$companyName\n'
      'شاهد تفاصيل هذه الفرصة الوظيفية عبر HirePath!',
      'تم نسخ تفاصيل الوظيفة للمشاركة',
    );
  }

  Future<void> applyForJob() async {
    if (job['applied'] == true) {
      showMessage('سبق أن قدّمت على هذه الوظيفة');
      return;
    }
    final applied = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => apply_page.JobApplicationPage(
          jobId: widget.jobId,
          jobTitle: jobTitle,
          companyName: companyName,
          location: jobLocation,
        ),
      ),
    );
    if (applied == true && mounted) {
      loadJob();
    }
  }

  Widget sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 22),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget quickBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: primaryColor),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              color: mutedColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget companyInfoTile({
    required IconData icon,
    required String title,
    required String value,
    Color iconColor = primaryColor,
    Widget? action,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 21),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 8),
            action,
          ],
        ],
      ),
    );
  }

  Widget bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 9),
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                height: 1.8,
                color: mutedColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget skillChip(String text, {bool required = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: required
            ? const Color(0xFF6FFBBE)
            : const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (required) ...[
            const Icon(
              Icons.check_circle,
              color: secondaryColor,
              size: 16,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF005236),
            ),
          ),
        ],
      ),
    );
  }

  Widget benefitTile(
    IconData icon,
    String text, {
    Color color = secondaryColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget companyMetric(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFFEAEDFF),
            child: Icon(icon, color: primaryColor, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    color: mutedColor,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget matchIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 46,
                  height: 46,
                  child: CircularProgressIndicator(
                    value: matchValue / 100,
                    strokeWidth: 4,
                    backgroundColor: const Color(0xFFDAE2FD),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      secondaryColor,
                    ),
                  ),
                ),
                Text( '$matchValue%',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: secondaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'توافق ذكي',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10,
              color: secondaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget jobHeroCard() {
    return sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.business,
                  size: 34,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 11),
              Expanded( child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( jobTitle,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      companyName,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              matchIndicator(),
            ],
          ),
          const SizedBox(height: 17),
          Wrap(
            spacing: 7,
            runSpacing: 8,
            children: [
              if (workType.isNotEmpty) quickBadge(Icons.schedule, workType),
              if (jobLocation.isNotEmpty) quickBadge(Icons.location_on, jobLocation),
              if (levelText.isNotEmpty) quickBadge(Icons.military_tech, levelText),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAEDFF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.payments,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(width: 10), Expanded( child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( 'الراتب المتوقع شهرياً',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10,
                          color: mutedColor,
                        ),
                      ),
                      Text(
                        salaryText,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: textColor,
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
                    color: const Color(0xFF6FFBBE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'تنافسي',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      color: Color(0xFF005236),
                      fontWeight: FontWeight.bold,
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

  Widget companyOverview() {
    return sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: sectionTitle(
                  'نبذة عن الشركة',
                  Icons.apartment,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2DFFF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'شريك موثوق',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text( orDash(info['about']).replaceFirst('—', 'لم تضف الشركة نبذة تعريفية بعد.'),
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              height: 1.9,
              color: mutedColor,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: companyMetric(
                  Icons.groups,
                  'المجال', orDash(info['industry']),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: companyMetric(
                  Icons.groups, 'عدد المتقدمين', '${job['applicantsCount'] ?? 0}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          companyInfoTile(
            icon: Icons.location_on,
            title: 'المقر الجغرافي',
            value: orDash(info['address']),
            action: IconButton(
              onPressed: () {
                showMessage('يمكن ربط الموقع بخرائط Google لاحقاً');
              },
              icon: const Icon(
                Icons.directions,
                color: primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 9),
          companyInfoTile(
            icon: Icons.call,
            iconColor: secondaryColor,
            title: 'الموارد البشرية والتوظيف',
            value: orDash(info['phone']),
            action: TextButton(
              onPressed: () {
                copyText(orDash(info['phone']), 'تم نسخ رقم الهاتف');
              },
              child: const Text(
                'اتصال',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: secondaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          companyInfoTile(
            icon: Icons.mail,
            title: 'البريد الإلكتروني للتوظيف',
            value: orDash(info['email']),
            action: IconButton(
              onPressed: () {
                copyText( orDash(info['email']), 'تم نسخ البريد الإلكتروني', );
              },
              icon: const Icon(
                Icons.send,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget jobRequirements() {
    return sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(
            'المسؤوليات الأساسية',
            Icons.task_alt,
          ),
          const SizedBox(height: 14),
          ...descriptionBullets(),
          const SizedBox(height: 10),
          sectionTitle(
            'المهارات التقنية المطلوبة',
            Icons.terminal,
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 9,
            children: [
              ...skillsList.map((s) => skillChip(s)),
            ],
          ),
          const SizedBox(height: 20),
          sectionTitle(
            'المزايا والحوافز',
            Icons.stars,
          ),
          const SizedBox(height: 13),
          ...benefitsList.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: benefitTile(Icons.check_circle, b),
            ),
          ),
        ],
      ),
    );
  }

  Widget bottomActionBar() {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.97),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: applyForJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row( mainAxisAlignment: MainAxisAlignment.center, children: [ Flexible( child: Text( job['applied'] == true ? 'تم التقديم على هذه الوظيفة' : 'التقديم الآن على الوظيفة',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 7),
                      Icon(Icons.rocket_launch, size: 19),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _bottomIconButton(
              icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
              color: isSaved ? primaryColor : textColor,
              onPressed: toggleSave,
            ),
            const SizedBox(width: 8),
            _bottomIconButton(
              icon: Icons.share,
              onPressed: shareJob,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    Color color = textColor,
  }) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(12),
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: pageColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 1,
          centerTitle: true,
          leading: IconButton(
            onPressed: () {
              Navigator.maybePop(context);
            },
            icon: const Icon(
              Icons.arrow_forward,
              color: textColor,
            ),
          ),
          title: const Text(
            'تفاصيل الوظيفة',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                AppNav.openNotifications(context);
              },
              icon: const Icon(
                Icons.notifications_none,
                color: textColor,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: primaryColor,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    showMessage('الملف الشخصي');
                  },
                  icon: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar:
            (loading || loadError != null) ? null : bottomActionBar(),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : loadError != null
                ? errorView()
                : Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                jobHeroCard(),
                const SizedBox(height: 15),
                companyOverview(),
                const SizedBox(height: 15),
                jobRequirements(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
