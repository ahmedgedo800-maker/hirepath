import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import 'application_match.dart' as match_page;
import '../../navigation/app_layout.dart';
import '../../services/link_opener.dart';

class ApplicationsView extends StatelessWidget {
  final List<Map<String, dynamic>> applications;
  final Map<String, dynamic> summary;
  final bool loading;
  final String? error;
  final VoidCallback onRefresh;
  final void Function(Map<String, dynamic> application) onOpen;

  const ApplicationsView({
    super.key,
    required this.applications,
    required this.summary,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onOpen,
  });

  static const Color primary = Color(0xFF3525CD);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFF0F4FA);
  static const Color surface = Color(0xFFFAF8FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF464555);
  static const Color lightSurface = Color(0xFFF2F3FF);

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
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
            width: 34,
            height: 34,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.work_outline,
              color: primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const Spacer(),
          Stack(
            children: [
              IconButton(
                onPressed: () => AppNav.openNotifications(context),
                icon: const Icon(
                  Icons.notifications_none,
                  color: muted,
                  size: 25,
                ),
              ),
              Positioned(
                top: 9,
                left: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFBA1A1A),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => _showMessage(context, 'صفحة حسابي'),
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
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric({
    required String title,
    required String value,
    required String subtitle,
    required Color valueColor,
    IconData? subtitleIcon,
  }) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 105),
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (subtitleIcon != null)
                  Icon(
                    subtitleIcon,
                    size: 12,
                    color: valueColor,
                  ),
                if (subtitleIcon != null) const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      color: valueColor == primary
                          ? muted
                          : valueColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(Color color, int completedSteps) {
    return Row(
      children: List.generate(3, (index) {
        return Expanded(
          child: Container(
            height: 6,
            margin: EdgeInsets.only(
              left: index == 2 ? 0 : 5,
            ),
            decoration: BoxDecoration(
              color: index < completedSteps
                  ? color
                  : const Color(0xFFDAE2FD),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        );
      }),
    );
  }

  String _responseRate() {
    if (applications.isEmpty) return '0%';
    final replied = applications.where((a) => a['status'] != 'submitted').length;
    return '${(replied * 100 / applications.length).round()}%';
  }

  int _progressOf(String status) {
    switch (status) {
      case 'submitted':
        return 1;
      case 'reviewed':
        return 2;
      case 'shortlisted':
      case 'interview':
      case 'hired':
        return 3;
      default:
        return 0;
    }
  }

  Color _colorOf(String status) {
    switch (status) {
      case 'interview':
      case 'hired':
        return secondary;
      case 'rejected':
        return const Color(0xFFBA1A1A);
      case 'shortlisted':
        return const Color(0xFFFFB95F);
      default:
        return primary;
    }
  }

  Map<String, dynamic>? _interviewOf(Map<String, dynamic> a) =>
      a['interview'] is Map ? Map<String, dynamic>.from(a['interview'] as Map) : null;

  bool _canJoin(Map<String, dynamic> a) {
    final iv = _interviewOf(a);
    return iv != null &&
        iv['status'] == 'upcoming' &&
        (iv['meetingLink'] ?? '').toString().isNotEmpty;
  }

  String _interviewHint(Map<String, dynamic> a) {
    final iv = _interviewOf(a);
    if (iv == null) return 'تم حجز المقابلة، بانتظار تأكيد الشركة.';
    final when = '${iv['date']}${(iv['slot'] ?? '').toString().isEmpty ? '' : ' • ${iv['slot']}'}';
    switch (iv['status']) {
      case 'pending':
        return 'تم حجز المقابلة ($when)، بانتظار تأكيد الشركة.';
      case 'upcoming':
        return _canJoin(a)
            ? 'المقابلة مؤكدة ($when). اضغط "انضمام للمقابلة" عند الموعد.'
            : 'المقابلة مؤكدة ($when). سيصلك رابط المقابلة قبل الموعد.';
      case 'done':
        return 'انتهت المقابلة، بانتظار قرار الشركة.';
      default:
        return 'تم حجز المقابلة، بانتظار تأكيد الشركة.';
    }
  }

  Widget _statusContent(Map<String, dynamic> a) {
    final status = a['status'].toString();
    final hint = status == 'shortlisted'
        ? 'تم ترشيحك! احجز موعد المقابلة الفنية الآن.'
        : status == 'interview'
            ? _interviewHint(a)
            : status == 'hired'
                ? 'مبروك! تم قبولك في هذه الوظيفة.'
                : status == 'rejected'
                    ? 'نأسف، لم يتم اختيارك لهذه الوظيفة.'
                    : 'طلبك قيد المراجعة من فريق التوظيف.';
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: _colorOf(status), size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الحالة: ${a['statusLabel']}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _colorOf(status),
                  ),
                ),
                const SizedBox(height: 3),
                Text(hint, style: const TextStyle(fontSize: 10, color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCards(BuildContext context) {
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (error != null) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              ElevatedButton(onPressed: onRefresh, child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      ];
    }
    if (applications.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(
            child: Text(
              'لم تقدّم على أي وظيفة بعد.\nتصفّح الوظائف وابدأ التقديم!',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          ),
        ),
      ];
    }
    final widgets = <Widget>[];
    for (final a in applications) {
      final status = a['status'].toString();
      widgets.add(
        _buildApplicationCard(
          context: context,
          title: a['title'].toString(),
          company: a['company'].toString(),
          location: (a['location'] ?? '').toString(),
          icon: Icons.work_outline,
          topColor: _colorOf(status),
          matchText: '${a['match']}% توافق مع متطلبات الوظيفة',
          dateText: a['appliedAgo'].toString(),
          progress: _progressOf(status),
          content: _statusContent(a),
          mutedCard: status == 'rejected',
          actionText: status == 'shortlisted'
              ? 'حجز موعد المقابلة'
              : _canJoin(a)
                  ? 'انضمام للمقابلة'
                  : 'عرض الرد والمطابقة',
          actionIcon: status == 'shortlisted'
              ? Icons.event_available
              : _canJoin(a)
                  ? Icons.videocam
                  : Icons.forum_outlined,
          onAction: () => onOpen(a),
        ),
      );
      widgets.add(const SizedBox(height: 16));
    }
    return widgets;
  }

  Widget _buildApplicationCard({
    required BuildContext context,
    required String title,
    required String company,
    required String location,
    required IconData icon,
    required Color topColor,
    required String matchText,
    required String dateText,
    required int progress,
    required Widget content,
    String actionText = 'عرض الرد والمقابلة',
    IconData actionIcon = Icons.forum_outlined,
    bool mutedCard = false,
    VoidCallback? onAction,
  }) {
    return Opacity(
      opacity: mutedCard ? 0.95 : 1,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -14,
              right: -14,
              left: -14,
              child: Container(
                height: 4,
                color: topColor,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),

                // بيانات الوظيفة والشركة
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E7FF),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        icon,
                        color: mutedCard
                            ? const Color(0xFF777587)
                            : primary,
                        size: 25,
                      ),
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
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: mutedCard
                                  ? muted
                                  : textColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$company  •  $location',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // نسبة التطابق والتقدم
                if (matchText.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: lightSurface,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                matchText,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: topColor == secondary
                                      ? secondary
                                      : textColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              dateText,
                              style: const TextStyle(
                                fontSize: 10,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildProgress(topColor, progress),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                content,

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onAction ??
                        () {
                          _showMessage(context, 'لا توجد تفاصيل إضافية');
                        },
                    icon: Icon(actionIcon, size: 18),
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            actionText,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.arrow_back,
                          size: 16,
                        ),
                      ],
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 1,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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
  }

  Widget _buildInterviewContent(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_month,
            color: primary,
            size: 22,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الموعد المؤكد:',
                  style: TextStyle(
                    fontSize: 10,
                    color: muted,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'الأربعاء 15 مايو • 01:00 ظهراً',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
                Text(
                  '(عبر Google Meet)',
                  style: TextStyle(
                    fontSize: 10,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              color: primary,
              size: 18,
            ),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'تم اعتماد ملفك ونقله إلى قائمة مراجعة المدير الفني وفريق المنتج.',
                style: TextStyle(
                  fontSize: 11,
                  color: muted,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text(
                'المرحلة: تقييم محفظة الأعمال',
                style: TextStyle(
                  fontSize: 10,
                  color: muted,
                ),
              ),
            ),
            Text(
              'في انتظار التأكيد',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThirdContent() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: lightSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.check_circle,
            color: secondary,
            size: 17,
          ),
          SizedBox(width: 7),
          Expanded(
            child: Text(
              'تم تسليم خطاب التقديم ورابط GitHub بنجاح',
              style: TextStyle(
                fontSize: 10,
                color: muted,
              ),
            ),
          ),
          SizedBox(width: 5),
          Text(
            'الخطوة 1 من 3',
            style: TextStyle(
              fontSize: 9,
              color: primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArchivedContent(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: lightSurface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: primary,
                size: 19,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'تحليل الذكاء الاصطناعي لتطوير فرصك',
                  style: TextStyle(
                    fontSize: 12,
                    color: primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'المرشحون المقبولون أظهروا خبرة عملية أعلى في اختبارات الوحدات (Unit Testing) وDocker. تعلّم هذه المهارات يرفع نسبة قبولك القادمة بمعدل +28%.',
            style: TextStyle(
              fontSize: 11,
              color: muted,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              _showMessage(context, 'مسار التعلم المقترح');
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerRight,
              foregroundColor: primary,
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'استعراض مسار التعلّم المقترح',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_back, size: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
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
        color: Colors.white.withOpacity(0.98),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final selected = index == 2;

          return Expanded(
            child: InkWell(
              onTap: () {
                if (index != 2) {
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
                        ? primary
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
                          ? primary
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
              _buildHeader(context),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kAppMaxWidth,
                    ),
                    child: Container(
                      color: background,
                      child: ListView(
                        padding: const EdgeInsets.only(
                          top: 8,
                          bottom: 20,
                        ),
                        children: [
                          // الإحصائيات
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 5,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: lightSurface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  _buildMetric(
                                    title: 'إجمالي الطلبات',
                                    value: '${summary['total'] ?? 0}', subtitle: 'طلب مُرسل',
                                    valueColor: primary,
                                  ),
                                  const SizedBox(width: 6),
                                  _buildMetric(
                                    title: 'نسبة الردود',
                                    value: _responseRate(), subtitle: 'من الشركات',
                                    valueColor: secondary,
                                    subtitleIcon: Icons.trending_up,
                                  ),
                                  const SizedBox(width: 6),
                                  _buildMetric(
                                    title: 'المقابلات',
                                    value: '${summary['interviews'] ?? 0}', subtitle: 'مقابلة',
                                    valueColor: const Color(0xFF885500),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // قائمة الطلبات
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              10,
                              16,
                              0,
                            ),
                            child: Column(
                              children: [
                                ..._buildCards(context),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _buildBottomNavigation(context),
            ],
          ),
        ),
      ),
    );
  }
}

class ApplicationsPage extends StatefulWidget {
  const ApplicationsPage({super.key});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> applications = [];
  Map<String, dynamic> summary = {};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final res = await ApiService.get('/seeker/applications');
      if (!mounted) return;
      setState(() {
        applications = (res['data'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        summary = res['summary'] is Map
            ? Map<String, dynamic>.from(res['summary'] as Map)
            : <String, dynamic>{};
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = ApiService.messageOf(e);
      });
    }
  }

  Future<void> open(Map<String, dynamic> a) async {
    final iv = a['interview'] is Map ? Map<String, dynamic>.from(a['interview'] as Map) : null;
    if (a['status'] == 'interview' &&
        iv != null &&
        iv['status'] == 'upcoming' &&
        (iv['meetingLink'] ?? '').toString().isNotEmpty) {
      await openLink(context, iv['meetingLink'].toString());
      return;
    }
    final page = match_page.ApplicationMatchPage(
      jobId: a['jobId'] as int?,
      jobTitle: a['title'].toString(),
      companyName: a['company'].toString(),
      location: (a['location'] ?? '').toString(),
      match: (a['match'] as num?)?.round() ?? 0,
      status: a['status'].toString(),
    );
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) load();
  }

  @override
  Widget build(BuildContext context) {
    return ApplicationsView(
      applications: applications,
      summary: summary,
      loading: loading,
      error: error,
      onRefresh: load,
      onOpen: open,
    );
  }
}
