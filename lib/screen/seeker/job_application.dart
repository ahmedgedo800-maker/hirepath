
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/api_service.dart';
import '../../navigation/app_nav.dart';
import '../../navigation/app_layout.dart';

class JobApplicationPage extends StatefulWidget {
  final int? jobId;
  final String jobTitle;
  final String companyName;
  final String location;

  const JobApplicationPage({
    super.key,
    this.jobId,
    this.jobTitle = '',
    this.companyName = '',
    this.location = '',
  });

  @override
  State<JobApplicationPage> createState() => _JobApplicationPageState();
}

class _JobApplicationPageState extends State<JobApplicationPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFF0F4FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color softSurface = Color(0xFFF2F3FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF646579);

  final TextEditingController coverController = TextEditingController();

  final TextEditingController githubController = TextEditingController();

  String startTime = 'immediately';
  String experience = 'yes';
  String? selectedCv;
  bool generating = false;
  bool submitting = false;

  String get defaultCv => 'اختر ملف السيرة الذاتية (PDF)';

  @override
  void initState() {
    super.initState();
    loadProfile();
    coverController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    coverController.dispose();
    githubController.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      final res = await ApiService.get('/seeker/profile');
      final p = Map<String, dynamic>.from(res['data'] as Map);
      if (!mounted) return;
      setState(() {
        final cv = p['cvFileName'];
        if (cv != null && cv.toString().isNotEmpty) selectedCv = cv.toString();
        final gh = (p['githubUrl'] ?? '').toString();
        if (gh.isNotEmpty && githubController.text.isEmpty) {
          githubController.text = gh;
        }
      });
    } catch (_) {
      // التقديم ممكن حتى لو تعذّر تحميل الملف الشخصي
    }
  }

  Future<void> pickCv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: false,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedCv = result.files.first.name;
      });
    }
  }

  Future<void> generateCoverLetter() async {
    setState(() => generating = true);

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    coverController.text =
        'السادة فريق التوظيف في ${widget.companyName}،\n' 'يسرني التقدم لشغل منصب "${widget.jobTitle}". '
        'بعد دراستي لمشاريعكم التقنية المبتكرة، واثق تماماً من قدرتي '
        'على توظيف مهاراتي التقنية في React، وتطوير كود نظيف ومتجاوب '
        'مدعوم بـ Tailwind، لإثراء تجربة مستخدميكم بفاعلية ودقة.';

    setState(() => generating = false);
  }

  Future<void> submitApplication() async {
    if (selectedCv == null) {
      showMessage('من فضلك اختر السيرة الذاتية أولاً');
      return;
    }

    if (widget.jobId == null) {
      showMessage('الوظيفة غير محددة');
      return;
    }

    setState(() => submitting = true);

    try {
      await ApiService.post('/jobs/${widget.jobId}/apply', {
        'coverLetter': coverController.text.trim(),
        'githubUrl': githubController.text.trim(),
        'experience': experience,
        'cvFileName': selectedCv,
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => submitting = false);
      showMessage(ApiService.messageOf(error));
      return;
    }

    if (!mounted) return;

    setState(() => submitting = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: Color(0xFFD5F8E8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: secondary,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'تم إرسال طلبك بنجاح!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text( 'وصل ملفك إلى ${widget.companyName}. ' 'يمكنك متابعة مسار التوظيف من تبويب طلباتي.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.8,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext); Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryContainer,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'العودة إلى الوظائف المتاحة',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(15),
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

  Widget tag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: softSurface,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: muted),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: muted),
          ),
        ],
      ),
    );
  }

  Widget stepItem(int number, String label, bool active) {
    return Column(
      children: [
        Container(
          width: 33,
          height: 33,
          decoration: BoxDecoration(
            color: active ? primary : const Color(0xFFE2E7FF),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: TextStyle(
              color: active ? Colors.white : muted,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: active ? primary : muted,
          ),
        ),
      ],
    );
  }

  Widget choiceCard({
    required String title,
    required String subtitle,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final selected = value == groupValue;

    return Expanded(
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            color: selected ? primaryContainer : softSurface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? Colors.white : textColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected
                      ? Colors.white.withOpacity(0.85)
                      : muted,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget experienceChoice(String value, String label, IconData icon) {
    final selected = experience == value;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => experience = value),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
          decoration: BoxDecoration(
            color: selected ? secondary : softSurface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : muted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget contactRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E7FF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: primary, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 12,
                  color: textColor,
                ),
              ),
            ),
          ),
          const Icon(Icons.verified, color: secondary, size: 20),
        ],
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
            'التقديم على الوظيفة',
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => AppNav.openNotifications(context),
              icon: const Icon(Icons.notifications_none, color: textColor),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: primary,
                child: const Icon(Icons.person, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),

        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            decoration: BoxDecoration(
              color: surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitting ? null : submitApplication,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryContainer,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: primary.withOpacity(0.5),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: submitting
                        ? const SizedBox(
                            height: 21,
                            width: 21,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'تأكيد وإرسال طلب التقديم',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('🚀', style: TextStyle(fontSize: 18)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_active,
                      color: secondary,
                      size: 15,
                    ),
                    SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'سيتم إشعارك فور اطلاع مسؤول التوظيف على طلبك ومراجعته',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9, color: muted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
              children: [
                // Progress steps
                card(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      stepItem(1, 'التقديم', true),
                      const Expanded(
                        child: Divider(
                          color: Color(0xFFE2E7FF),
                          thickness: 2,
                        ),
                      ),
                      stepItem(2, 'الرد والمطابقة', false),
                      const Expanded(
                        child: Divider(
                          color: Color(0xFFE2E7FF),
                          thickness: 2,
                        ),
                      ),
                      stepItem(3, 'المقابلة', false),
                    ],
                  ),
                ),

                const SizedBox(height: 13),

                // Job summary
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E7FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.terminal,
                              color: primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded( child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( widget.jobTitle,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: textColor,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  '${widget.companyName} • ${widget.location}',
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
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDDF8EC),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              '✓ ٩٢٪',
                              style: TextStyle(
                                color: secondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Wrap(
                        spacing: 6,
                        runSpacing: 7,
                        children: [
                          tag(Icons.work_outline, 'دوام كامل (هجين)'),
                          tag(Icons.payments_outlined, '١٢,٠٠٠ - ١٥,٠٠٠ ج.م'),
                          tag(Icons.verified, 'فرصة متوافقة جداً'),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 19),

                // CV section
                sectionTitle('السيرة الذاتية المرفقة'),
                const SizedBox(height: 9),
                card(
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E7FF),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.picture_as_pdf,
                          color: primary,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedCv ?? defaultCv,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'آخر تحديث: منذ يومين • توافق ATS 88%',
                              style: TextStyle(fontSize: 10, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle,
                        color: secondary,
                        size: 22,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                OutlinedButton.icon(
                  onPressed: pickCv,
                  icon: const Icon(Icons.upload_file, size: 19),
                  label: const Text('رفع سيرة ذاتية بديلة (PDF)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: muted,
                    backgroundColor: softSurface,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Cover letter
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    sectionTitle('خطاب التقديم الذكي'),
                    const Text(
                      'اختياري ومستحسن',
                      style: TextStyle(fontSize: 10, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'رسالة مقترحة ومخصصة',
                              style: TextStyle(fontSize: 11, color: muted),
                            ),
                          ),
                          TextButton.icon(
                            onPressed:
                                generating ? null : generateCoverLetter,
                            icon: generating
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.auto_awesome, size: 16),
                            label: const Text(
                              'إعادة التوليد بالذكاء الاصطناعي',
                              style: TextStyle(fontSize: 10),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: primary,
                              backgroundColor: const Color(0xFFE2DFFF),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 7,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: coverController,
                        maxLines: 6,
                        minLines: 4,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.8,
                          color: textColor,
                        ),
                        decoration: InputDecoration(
                          hintText: 'اكتب خطاب التقديم هنا...',
                          filled: true,
                          fillColor: softSurface,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 14,
                            color: secondary,
                          ),
                          const SizedBox(width: 5),
                          const Expanded(
                            child: Text(
                              'تم ضبط الأسلوب ليتماشى مع متطلبات الوظيفة',
                              style: TextStyle(
                                fontSize: 9,
                                color: secondary,
                              ),
                            ),
                          ),
                          Text(
                            '${coverController.text.length} حرف',
                            style: const TextStyle(
                              fontSize: 10,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Screening questions
                sectionTitle(
                  'أسئلة مسؤول التوظيف',
                  subtitle: 'أجب بوضوح لزيادة سرعة معالجة ملفك',
                ),
                const SizedBox(height: 9),
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '١. متى يمكنك بدء العمل في الشركة؟',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 11),
                      Row(
                        children: [
                          choiceCard(
                            title: 'فوراً',
                            subtitle: 'متاح حالياً',
                            value: 'immediately',
                            groupValue: startTime,
                            onChanged: (v) =>
                                setState(() => startTime = v!),
                          ),
                          const SizedBox(width: 7),
                          choiceCard(
                            title: 'خلال أسبوعين',
                            subtitle: 'فترة إشعار',
                            value: 'two_weeks',
                            groupValue: startTime,
                            onChanged: (v) =>
                                setState(() => startTime = v!),
                          ),
                          const SizedBox(width: 7),
                          choiceCard(
                            title: 'بعد شهر',
                            subtitle: 'التزامات حالية',
                            value: 'month',
                            groupValue: startTime,
                            onChanged: (v) =>
                                setState(() => startTime = v!),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      const Text(
                        '٢. رابط معرض الأعمال أو GitHub:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 9),
                      TextField(
                        controller: githubController,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
                        keyboardType: TextInputType.url,
                        style: const TextStyle(
                          fontSize: 12,
                          color: textColor,
                        ),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.code,
                            color: muted,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: softSurface,
                          hintText: 'https://github.com/username',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      const Text(
                        '٣. هل لديك خبرة عملية سابقة في React.js و Tailwind CSS؟',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          experienceChoice(
                            'yes',
                            'نعم، لدي خبرة سابقة',
                            Icons.check_circle,
                          ),
                          const SizedBox(width: 9),
                          experienceChoice(
                            'no',
                            'لا، مبتدئ تماماً',
                            Icons.cancel,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Contact information
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    sectionTitle('معلومات التواصل السريعة'),
                    TextButton(
                      onPressed: () => showMessage(
                        'يمكنك تعديل بيانات التواصل من صفحة حسابي',
                      ),
                      child: const Text(
                        'تعديل',
                        style: TextStyle(
                          color: primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                card(
                  child: Column(
                    children: [
                      contactRow(Icons.mail_outline, 'ahmed.ali@example.com'),
                      const Divider(height: 8, color: Color(0xFFEAEAF2)),
                      contactRow(Icons.phone_outlined, '+20 101 234 5678'),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
