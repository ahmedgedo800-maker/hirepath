
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'job_details.dart' as details_page;
import 'interview.dart' as interview_page;
import '../../navigation/app_nav.dart';
import '../../navigation/app_layout.dart';

class ApplicationMatchPage extends StatefulWidget {
  final int? jobId;
  final String jobTitle;
  final String companyName;
  final String location;
  final int match;
  final String status;

  const ApplicationMatchPage({
    super.key,
    this.jobId,
    this.jobTitle = '',
    this.companyName = '',
    this.location = '',
    this.match = 0,
    this.status = 'submitted',
  });

  @override
  State<ApplicationMatchPage> createState() => _ApplicationMatchPageState();
}

class _ApplicationMatchPageState extends State<ApplicationMatchPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFF0F4FA);
  static const Color surface = Colors.white;
  static const Color softSurface = Color(0xFFF2F3FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF646579);

  bool scheduling = false;
  bool schedulePrepared = false;
  bool chatting = false;
  bool showingDetails = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> scheduleInterview() async {
    if (widget.status != 'shortlisted') {
      showMessage(widget.status == 'interview'
          ? 'لديك مقابلة محجوزة بالفعل لهذه الوظيفة'
          : 'يمكنك حجز المقابلة بعد ترشيح الشركة لك');
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => interview_page.InterviewPage(
          jobId: widget.jobId,
          jobTitle: widget.jobTitle,
          companyName: widget.companyName,
        ),
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> openChat() async {
    if (chatting) return;

    setState(() => chatting = true);

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    setState(() => chatting = false);
    showMessage('سيتم فتح المحادثة عند ربط نظام الرسائل');
  }

  Future<void> showJobDetails() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => details_page.JobDetailsPage(jobId: widget.jobId),
      ),
    );
  }

  Widget sectionCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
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

  Widget sectionHeading(String title, IconData icon, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 21, color: color ?? primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget progressStep({
    required String number,
    required String title,
    required int status,
  }) {
    final Color circleColor = status == 1
        ? secondary
        : status == 2
            ? primary
            : const Color(0xFFE2E7FF);

    final Color labelColor = status == 1
        ? secondary
        : status == 2
            ? primary
            : muted;

    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: status == 1
              ? const Icon(Icons.check, color: Colors.white, size: 20)
              : Text(
                  number,
                  style: TextStyle(
                    color: status == 2 ? Colors.white : muted,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: status == 2 ? FontWeight.bold : FontWeight.w500,
            color: labelColor,
          ),
        ),
      ],
    );
  }

  Widget progressBar({
    required String title,
    required int percentage,
    required Color color,
    required IconData icon,
    String? description,
    List<String> tags = const [],
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: textColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$percentage%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 8,
            backgroundColor: const Color(0xFFE2E7FF),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 10,
              height: 1.5,
              color: muted,
            ),
          ),
        ],
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 9),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF8EC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$tag ✓',
                  style: const TextStyle(
                    color: secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget strengthChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: softSurface,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: secondary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool filled = false,
    bool loading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 47,
      child: ElevatedButton.icon(
        onPressed: loading ? null : onPressed,
        icon: loading
            ? const SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Icon(icon, size: 19),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: filled ? primary : surface,
          foregroundColor: filled ? Colors.white : textColor,
          disabledBackgroundColor: primary.withOpacity(0.6),
          elevation: filled ? 2 : 0.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 1,
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_forward, color: textColor),
          ),
          title: const Text(
            'الرد والمطابقة',
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => AppNav.openNotifications(context),
              icon: const Icon(
                Icons.notifications_none,
                color: textColor,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: primary,
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 25),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
                  child: sectionCard(
                    child: Row(
                      children: [
                        progressStep(
                          number: '1',
                          title: 'التقديم',
                          status: 1,
                        ),
                        const Expanded(
                          child: Divider(
                            color: secondary,
                            thickness: 2,
                          ),
                        ),
                        progressStep(
                          number: '٢',
                          title: 'الرد والمطابقة',
                          status: 2,
                        ),
                        const Expanded(
                          child: Divider(
                            color: Color(0xFFE2E7FF),
                            thickness: 2,
                          ),
                        ),
                        progressStep(
                          number: '٣',
                          title: 'المقابلة',
                          status: 0,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      sectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDDF8EC),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified,
                                        color: secondary,
                                        size: 16,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'تم قبول مراجعة الطلب مبدئياً بنجاح ✨',
                                        style: TextStyle(
                                          color: secondary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.timer_outlined,
                                      size: 15,
                                      color: muted,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'تقييم آلي: خلال ٤ ساعات',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 23),
                            Row(
                              children: [
                                SizedBox(
                                  width: 86,
                                  height: 86,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      SizedBox.expand(
                                        child: CircularProgressIndicator(
                                          value: 0.94,
                                          strokeWidth: 7,
                                          backgroundColor:
                                              const Color(0xFFE2E7FF),
                                          valueColor:
                                              const AlwaysStoppedAnimation(
                                            secondary,
                                          ),
                                          strokeCap: StrokeCap.round,
                                        ),
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${widget.match}%',
                                            style: TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.bold,
                                              color: textColor,
                                            ),
                                          ),
                                          Text(
                                            'تطابق',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: secondary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.jobTitle,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.apartment,
                                            size: 16,
                                            color: primary,
                                          ),
                                          SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              widget.companyName,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: muted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            size: 15,
                                            color: muted,
                                          ),
                                          SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              widget.location,
                                              style: TextStyle(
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
                              ],
                            ),
                            const SizedBox(height: 20),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: softSurface,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'مؤشر HirePath التنبؤي:',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: textColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'توافق وظيفي استثنائي 🚀',
                                      textAlign: TextAlign.left,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: secondary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      sectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: sectionHeading(
                                    'تحليل معايير المطابقة الفنية',
                                    Icons.analytics_outlined,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Text(
                                  '٣ من ٣',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 23),
                            progressBar(
                              title: 'المهارات البرمجية المطلوبة',
                              percentage: 95,
                              color: secondary,
                              icon: Icons.code,
                              tags: [
                                'React.js',
                                'JavaScript (ES6+)',
                                'HTML5 & CSS3',
                              ],
                            ),
                            const SizedBox(height: 23),
                            progressBar(
                              title: 'توافق السيرة الذاتية (ATS Score)',
                              percentage: 88,
                              color: primary,
                              icon: Icons.description_outlined,
                              description:
                                  'مطابق لمعايير فرز الكفاءات المصرية والدولية',
                            ),
                            const SizedBox(height: 23),
                            progressBar(
                              title: 'التفرغ والراتب المتوقع',
                              percentage: 100,
                              color: secondary,
                              icon: Icons.payments_outlined,
                            ),
                            const SizedBox(height: 9),
                            const Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'نطاق الراتب: 12,000 - 15,000 ج.م',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: muted,
                                    ),
                                  ),
                                ),
                                Text(
                                  'متاح للانضمام الفوري',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      sectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            sectionHeading(
                              'نقاط القوة المكتشفة في ملفك',
                              Icons.auto_awesome,
                              color: const Color(0xFF885500),
                            ),
                            const SizedBox(height: 15),
                            Wrap(
                              spacing: 8,
                              runSpacing: 9,
                              children: [
                                strengthChip(
                                  'مشاريع عملية سريعة الاستجابة',
                                  Icons.check_circle,
                                ),
                                strengthChip(
                                  'خبرة متميزة في Tailwind CSS',
                                  Icons.check_circle,
                                ),
                                strengthChip(
                                  'قرب النطاق الجغرافي (المعادي)',
                                  Icons.location_on,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      sectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: Image.network(
                                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBt2VU9oHL8NIWHTPz1m80b7UFlcBP5Whvzm-9oc8Je-lm0e5ZgI4SyNbrIswVOcIpX3l_yeC38unHWOOjeUzDnbadfDUcCFS_CdVkVhl5m0ElOsgg8ZkbLInKoUWO7SE9XX4gozk8mlMqrxh5dVLpoNw2APXRW11rZDS3vz_HxZJqKs5MZJZz1LtbF9Vm90HZhwzg98QjoVmJ4G0Rkg7GNO7mFID3L9Ds2w8gMjDo',
                                    width: 43,
                                    height: 43,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return Container(
                                        width: 43,
                                        height: 43,
                                        decoration: const BoxDecoration(
                                          color: softSurface,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.person,
                                          color: primary,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'أ. منى الشاذلي',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'مسؤولة الموارد البشرية • حلول التقنية',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text(
                                  'منذ 25 دقيقة',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: softSurface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                '«أهلاً أحمد، تم الاطلاع على ملفك وسيرتك الذاتية ومعرض أعمالك على GitHub بعناية، ويسعدنا إبلاغك بتجاوزك مرحلة الفرز الأولي بنجاح نظراً لتوافق خبراتك مع متطلبات الفريق. ندعوك لتحديد موعد المقابلة الفنية الأولى المناسب لجدولك.»',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.9,
                                  color: textColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 17),

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.schedule,
                            color: Color(0xFF885500),
                            size: 16,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'العرض الأولي ساري لمدة ٤٨ ساعة لتأكيد الموعد',
                            style: TextStyle(
                              fontSize: 10,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      actionButton(
                        label: schedulePrepared
                            ? 'تم تجهيز جدول المواعيد'
                            : 'تحديد موعد المقابلة الفنية (الخطوة ٣)',
                        icon: schedulePrepared
                            ? Icons.done
                            : Icons.calendar_month,
                        filled: true,
                        loading: scheduling,
                        onPressed: scheduleInterview,
                      ),

                      const SizedBox(height: 9),

                      Row(
                        children: [
                          Expanded(
                            child: actionButton(
                              label: chatting
                                  ? 'فتح المحادثة...'
                                  : 'مراسلة المسؤول',
                              icon: chatting ? Icons.check : Icons.chat,
                              onPressed: openChat,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: actionButton(
                              label: showingDetails
                                  ? 'عرض البطاقة...'
                                  : 'تفاصيل الوظيفة',
                              icon: Icons.info_outline,
                              onPressed: showJobDetails,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
