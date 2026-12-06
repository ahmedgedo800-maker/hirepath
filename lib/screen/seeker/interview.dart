
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../navigation/app_nav.dart';
import '../../navigation/app_layout.dart';

class InterviewPage extends StatefulWidget {
  final int? jobId;
  final String jobTitle;
  final String companyName;

  const InterviewPage({super.key, this.jobId, this.jobTitle = '', this.companyName = ''});

  @override
  State<InterviewPage> createState() => _InterviewPageState();
}

class _InterviewPageState extends State<InterviewPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFF0F4FA);
  static const Color surface = Colors.white;
  static const Color soft = Color(0xFFF2F3FF);
  static const Color muted = Color(0xFF646579);
  static const Color textColor = Color(0xFF131B2E);

  int selectedDate = 0;
  int selectedSlot = 0;
  bool questionsExpanded = true;
  bool confirmed = false;
  bool loading = true;
  bool booking = false;
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadOptions();
  }

  Future<void> loadOptions() async {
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
      final res = await ApiService.get('/jobs/${widget.jobId}/interview-options');
      final data = Map<String, dynamic>.from(res['data'] as Map);
      if (!mounted) return;
      setState(() {
        dates
          ..clear()
          ..addAll((data['dates'] as List).map((e) {
            final m = Map<String, dynamic>.from(e as Map);
            return <String, String>{
              'day': m['day'].toString(),
              'date': m['date'].toString(),
              'iso': m['iso'].toString(),
            };
          }));
        slots
          ..clear()
          ..addAll((data['slots'] as List).map((e) => e.toString()));
        questions = (data['questions'] as List).map((e) => e.toString()).toList();
        selectedDate = 0;
        selectedSlot = 0;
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

  final List<Map<String, String>> dates = [];

  final List<String> slots = [];

  List<String> questions = [];

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void regenerateQuestions() {
    setState(() {
      questions = List<String>.from(questions)..shuffle();
    });

    showMessage('تم تحديث ترتيب الأسئلة المقترحة ✨');
  }

  Future<void> confirmBooking() async {
    if (booking || dates.isEmpty || slots.isEmpty) return;
    setState(() => booking = true);
    try {
      await ApiService.post('/seeker/interviews', {
        'jobId': widget.jobId,
        'date': dates[selectedDate]['iso'],
        'slot': slots[selectedSlot],
      });
      if (!mounted) return;
      setState(() {
        confirmed = true;
        booking = false;
      });
      showMessage('تم حجز المقابلة الفنية بنجاح 📅');
    } catch (error) {
      if (!mounted) return;
      setState(() => booking = false);
      showMessage(ApiService.messageOf(error));
    }
  }

  Widget card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
    Color color = surface,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(17),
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

  Widget heading(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primary, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget step({
    required String title,
    required int number,
    bool completed = false,
    bool active = false,
  }) {
    return Column(
      children: [
        Container(
          width: 33,
          height: 33,
          decoration: BoxDecoration(
            color: completed
                ? secondary
                : active
                    ? primary
                    : const Color(0xFFDAE2FD),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: completed
              ? const Icon(Icons.check, color: Colors.white, size: 19)
              : Text(
                  '$number',
                  style: TextStyle(
                    color: active ? Colors.white : muted,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? primary : muted,
            fontSize: 9,
            fontWeight: active ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget infoBox(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 21),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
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

  Widget panelMember(String initial, String name, String role,
      {bool alternate = false}) {
    return Row(
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: alternate ? const Color(0xFFE2E7FF) : primary,
          child: Text(
            initial,
            style: TextStyle(
              color: alternate ? textColor : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 11,
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          role,
          style: const TextStyle(fontSize: 10, color: muted),
        ),
      ],
    );
  }

  Widget topic(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: secondary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: secondary, size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget dateButton(int index) {
    final bool selected = selectedDate == index;

    return InkWell(
      onTap: () => setState(() => selectedDate = index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? primary : const Color(0xFFEAEAFF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              dates[index]['day']!,
              style: TextStyle(
                color: selected ? Colors.white : muted,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              dates[index]['date']!,
              style: TextStyle(
                color: selected ? Colors.white : textColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget timeButton(int index) {
    final bool selected = selectedSlot == index;

    return InkWell(
      onTap: () => setState(() => selectedSlot = index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE2E7FF) : soft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? primary : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.schedule,
              color: selected ? primary : muted,
              size: 19,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                slots[index],
                style: const TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'المختار',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget questionItem(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: index == 4 ? const Color(0xFFFFF8F0) : soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${index + 1}. ${questions[index]}',
              style: TextStyle(
                color: index == 4 ? const Color(0xFF9A3412) : textColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
          Icon(
            index == 4 ? Icons.tips_and_updates : Icons.help_outline,
            size: 18,
            color: index == 4 ? Colors.deepOrange : muted,
          ),
        ],
      ),
    );
  }

  Widget checklistItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: secondary, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: muted,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (loadError != null) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(loadError!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: loadOptions, child: const Text('إعادة المحاولة')),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return buildContent(context);
  }

  Widget buildContent(BuildContext context) {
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
            'المقابلة',
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => AppNav.openNotifications(context),
              icon: const Icon(Icons.notifications, color: textColor),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: primary,
                child: Icon(Icons.person, color: Colors.white, size: 19),
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 30),
              children: [
                // Progress
                card(
                  child: Row(
                    children: [
                      step(title: 'التقديم', number: 1, completed: true),
                      const Expanded(
                        child: Divider(color: secondary, thickness: 2),
                      ),
                      step(
                        title: 'المطابقة المبدئية',
                        number: 2,
                        completed: true,
                      ),
                      const Expanded(
                        child: Divider(color: primary, thickness: 2),
                      ),
                      step(title: 'المقابلة', number: 3, active: true),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Hero banner
                card(
                  color: const Color(0xFFE9E9FF),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '⭐ المرحلة الحاسمة للقبول',
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'تهانينا! تأهلت للمقابلة الفنية المباشرة',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'خطوتك التالية نحو مقعدك الوظيفي كمهندس واجهات محترف.',
                              style: TextStyle(
                                color: muted,
                                fontSize: 11,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 72,
                        height: 85,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.stairs,
                          color: primary,
                          size: 47,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Interview details
                card(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF2F3FF),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(17),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 47,
                              height: 47,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2E7FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.video_call,
                                color: primary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 10), Expanded( child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( 'المقابلة الفنية المباشرة',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: textColor,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    '${widget.jobTitle} • ${widget.companyName}',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Text(
                              'عن بُعد',
                              style: TextStyle(
                                color: secondary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: infoBox(
                                    Icons.timer,
                                    'المدة المقدرة',
                                    '45 دقيقة',
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: infoBox(
                                    Icons.laptop_mac,
                                    'المنصة',
                                    'رابط يصلك بعد التأكيد',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 17),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'لجنة المقابلة الفنية:',
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            panelMember(
                              'ك',
                              'م. كريم عبد الرحمن',
                              'Tech Lead',
                            ),
                            const SizedBox(height: 12),
                            panelMember(
                              'م',
                              'أ. منى الشاذلي',
                              'People Partner',
                              alternate: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Date and time picker
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading('حدد الموعد الأنسب لك', Icons.calendar_month),
                      const SizedBox(height: 8),
                      const Text(
                        'توقيت مكة المكرمة (GMT+3)',
                        style: TextStyle(color: primary, fontSize: 10),
                      ),
                      const SizedBox(height: 17),
                      const Text(
                        'الأيام المتاحة:',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: List.generate(
                          dates.length,
                          (index) => Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: index == 0 ? 0 : 5,
                              ),
                              child: dateButton(index),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'الأوقات المتاحة لهذا اليوم:',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                      const SizedBox(height: 9),
                      ...List.generate(
                        slots.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: timeButton(index),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // AI preparation
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: heading(
                              'محاور التقييم المقترحة',
                              Icons.psychology,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDDF8EC),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'جاهزية 92% ↑',
                              style: TextStyle(
                                color: secondary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text( 'تم اقتراح هذه الأسئلة من المهارات المطلوبة في وظيفة ${widget.jobTitle} لمساعدتك في الاستعداد:',
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 15),
                      topic(
                        Icons.code,
                        'أساسيات JavaScript المعاصرة',
                        'التركيز على ES6+، الدوال اللاتزامنية Async/Await ومفهوم Promises.',
                      ),
                      const SizedBox(height: 9),
                      topic(
                        Icons.widgets,
                        'إدارة الحالة في React.js',
                        'استخدام Hooks (useState, useEffect) ومبادئ إعادة التصيير Render.',
                      ),
                      const SizedBox(height: 9),
                      topic(
                        Icons.style,
                        'تحويل تصميمات Figma إلى Tailwind CSS',
                        'التصميم المتجاوب Mobile-First وسرعة بناء واجهات دقيقة.',
                      ),
                      const SizedBox(height: 9),
                      topic(
                        Icons.terminal,
                        'مناقشة مشروع التخرج ومستودع GitHub',
                        'كن مستعداً لشرح هيكلة الكود وأصعب التحديات التقنية التي تجاوزتها.',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Questions
                card(
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            questionsExpanded = !questionsExpanded;
                          });
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      '✨ مساعد المقابلات',
                                      style: TextStyle(
                                        color: primary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  const Text(
                                    '5 أسئلة أكثر صلة بالوظيفة',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text( 'مُخصصة لـ ${Session.name} حسب مهارات وظيفة ${widget.jobTitle}.',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              questionsExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 27,
                              color: muted,
                            ),
                          ],
                        ),
                      ),
                      if (questionsExpanded) ...[
                        const SizedBox(height: 16),
                        ...List.generate(
                          questions.length,
                          (index) => questionItem(index),
                        ),
                        const SizedBox(height: 7),
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton.icon(
                            onPressed: regenerateQuestions,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text(
                              'إعادة توليد 5 أسئلة',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'أسئلة إرشادية تساعدك، ولا تستبدل تقييمك البشري.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted, fontSize: 9),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Checklist
                card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading('قائمة التحقق قبل الدخول', Icons.checklist),
                      const SizedBox(height: 16),
                      checklistItem(
                        'اختبر جودة الميكروفون والكاميرا قبل المكالمة',
                      ),
                      checklistItem(
                        'افتح روابط مشاريعك وGitHub في متصفح جاهز للمشاركة',
                      ),
                      checklistItem(
                        'الانضمام للغرفة قبل الموعد بـ 5 دقائق في مكان هادئ',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 17),

                // Confirm button
                SizedBox(
                  height: 53,
                  child: ElevatedButton.icon(
                    onPressed: (confirmed || booking) ? null : confirmBooking,
                    icon: Icon(
                      confirmed ? Icons.check_circle : Icons.event_available,
                    ),
                    label: Text(
                      confirmed
                          ? 'تم تأكيد حجز الموعد'
                          : 'تأكيد حجز الموعد وإضافة للتقويم',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: secondary,
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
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
