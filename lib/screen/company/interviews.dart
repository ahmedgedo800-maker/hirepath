
import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import '../../navigation/app_layout.dart';
import '../../navigation/app_logo.dart';
import '../../services/link_opener.dart';

class CompanyInterviewsPage extends StatefulWidget {
  const CompanyInterviewsPage({super.key});

  @override
  State<CompanyInterviewsPage> createState() =>
      _CompanyInterviewsPageState();
}

class _CompanyInterviewsPageState extends State<CompanyInterviewsPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surfaceLow = Color(0xFFF2F3FF);
  static const Color surfaceHigh = Color(0xFFE2E7FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color secondary = Color(0xFF006C49);

  int selectedDay = DateTime.now().day;
  bool loading = true;
  int selectedTab = 0;
  int selectedNav = 3;

  static const List<String> _weekdays = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'
  ];

  String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime get selectedDate {
    final now = DateTime.now();
    for (var i = 0; i < 7; i++) {
      final d = now.add(Duration(days: i));
      if (d.day == selectedDay) return d;
    }
    return now;
  }

  void _buildDays() {
    final now = DateTime.now();
    days.clear();
    for (var i = 0; i < 7; i++) {
      final d = now.add(Duration(days: i));
      final has = interviews.any((x) => x['date'] == _iso(d));
      days.add({
        'day': i == 0 ? 'اليوم' : _weekdays[d.weekday - 1],
        'number': d.day,
        'dot': has ? primary : null,
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadInterviews();
  }

  Future<void> loadInterviews() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.get('/companies/interviews');
      final list = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (!mounted) return;
      const statusAr = {
        'upcoming': 'القادمة',
        'pending': 'انتظار التأكيد',
        'done': 'مكتملة',
        'cancelled': 'ملغاة',
      };
      setState(() {
        interviews
          ..clear()
          ..addAll(list.map((i) => <String, dynamic>{
                'id': i['id'],
                'title': i['title'],
                'candidate': (i['candidate'] ?? '').toString().isEmpty ? 'مرشح' : i['candidate'],
                'date': i['date'],
                'time': '${i['date']} • ${i['slot'] ?? ''}',
                'status': statusAr[i['status']] ?? i['status'],
                'rawStatus': i['status'],
                'meetingLink': (i['meetingLink'] ?? '').toString(),
                'statusLabel': i['status'] == 'pending' ? 'قيد تأكيد الشركة' : (i['status'] == 'done' ? 'تمت المقابلة' : 'موعد مؤكد'),
                'image': null,
                'committee': (i['committee'] ?? '').toString().isEmpty ? 'لم تُحدد' : i['committee'],
                'score': i['score'] ?? '—',
                'type': (i['type'] ?? '').toString().isEmpty ? 'مقابلة' : i['type'],
                'description': (i['description'] ?? '').toString().isEmpty ? 'لا توجد تفاصيل إضافية.' : i['description'],
              }));
        _buildDays();
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _buildDays();
        loading = false;
      });
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> setInterviewStatus(
    Map<String, dynamic> interview,
    String status, {
    String? meetingLink,
  }) async {
    try {
      await ApiService.patch('/companies/interviews/${interview['id']}/status', {
        'status': status,
        if (meetingLink != null) 'meetingLink': meetingLink,
      });
      if (!mounted) return;
      showMessage(status == 'upcoming'
          ? 'تم تأكيد المقابلة'
          : status == 'done'
              ? 'تم تسجيل المقابلة كمكتملة'
              : 'تم إلغاء المقابلة');
      loadInterviews();
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  /// حوار رابط المقابلة. null = ألغى، '' = تخطّى (لو allowSkip)، غير ذلك = الرابط.
  Future<String?> askMeetingLink({String initial = '', bool allowSkip = false}) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('رابط المقابلة'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              hintText: 'https://meet.google.com/xxx-xxxx-xxx',
              helperText: 'رابط Google Meet أو Zoom أو Teams',
            ),
            onSubmitted: (v) => Navigator.pop(dialogContext, v.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            if (allowSkip)
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, ''),
                child: const Text('تأكيد بدون رابط'),
              ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> confirmInterview(Map<String, dynamic> interview) async {
    final link = await askMeetingLink(
      initial: (interview['meetingLink'] ?? '').toString(),
      allowSkip: true,
    );
    if (link == null) return;
    await setInterviewStatus(
      interview,
      'upcoming',
      meetingLink: link.isEmpty ? null : link,
    );
  }

  Future<void> editMeetingLink(Map<String, dynamic> interview) async {
    final link = await askMeetingLink(
      initial: (interview['meetingLink'] ?? '').toString(),
    );
    if (link == null || link.isEmpty) return;
    try {
      await ApiService.patch(
        '/companies/interviews/${interview['id']}/link',
        {'meetingLink': link},
      );
      if (!mounted) return;
      showMessage('تم حفظ رابط المقابلة');
      loadInterviews();
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> joinInterview(Map<String, dynamic> interview) async {
    final link = (interview['meetingLink'] ?? '').toString();
    if (link.isEmpty) {
      await editMeetingLink(interview);
      return;
    }
    await openLink(context, link);
  }

  Future<void> createInterview(String candidate, String job, String slot) async {
    try {
      await ApiService.post('/companies/interviews', {
        'title': 'مقابلة $job',
        'candidate': candidate,
        'date': _iso(selectedDate),
        'slot': slot,
        'type': 'مقابلة تقنية',
      });
      if (!mounted) return;
      showMessage('تمت جدولة المقابلة');
      loadInterviews();
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  final List<Map<String, dynamic>> days = [];

  final List<Map<String, dynamic>> interviews = [];

  List<Map<String, dynamic>> get filteredInterviews {
    if (selectedTab == 0) {
      return interviews
          .where((item) => item['status'] == 'القادمة')
          .toList();
    }

    if (selectedTab == 1) {
      return interviews
          .where((item) => item['status'] == 'انتظار التأكيد')
          .toList();
    }

    return interviews
        .where((item) => item['status'] == 'مكتملة')
        .toList();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
        backgroundColor: textColor,
      ),
    );
  }

  void showInterviewDetails(Map<String, dynamic> interview) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(25),
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    interview['title'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _detailRow(Icons.person_outline, 'المرشح',
                      interview['candidate']),
                  _detailRow(Icons.schedule, 'الموعد', interview['time']),
                  _detailRow(
                      Icons.groups_outlined, 'اللجنة', interview['committee']),
                  _detailRow(Icons.stars_outlined, 'نسبة التطابق',
                      interview['score']),
                  const SizedBox(height: 12),
                  const Text(
                    'تفاصيل المقابلة',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    interview['description'],
                    style: const TextStyle(
                      color: Colors.black54,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        setInterviewStatus(interview, 'done');
                      },
                      icon: const Icon(Icons.check_circle_outline), label: const Text('تسجيل المقابلة كمكتملة'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 20),
          const SizedBox(width: 10),
          Text(
            '$title: ',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showScheduleDialog() {
    final candidateController = TextEditingController();
    final jobController = TextEditingController();
    final slotController = TextEditingController(text: '02:00 م');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'جدولة مقابلة جديدة',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: candidateController,
                  decoration: const InputDecoration(
                    labelText: 'اسم المرشح',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 13), TextField( controller: jobController, decoration: const InputDecoration( labelText: 'المسمى الوظيفي', border: OutlineInputBorder(), ), ), const SizedBox(height: 13), TextField( controller: slotController, decoration: const InputDecoration( labelText: 'الوقت (مثال: 02:00 م)', border: OutlineInputBorder(), ), ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (candidateController.text.trim().isEmpty ||
                      jobController.text.trim().isEmpty) {
                    return;
                  }

                  Navigator.pop(dialogContext);
                  createInterview(
                    candidateController.text.trim(),
                    jobController.text.trim(),
                    slotController.text.trim(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  void showEditTimeDialog() {
    String selectedTime = '02:00 مساءً';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                title: const Text('تعديل موعد المقابلة'),
                content: DropdownButtonFormField<String>(
                  value: selectedTime,
                  decoration: const InputDecoration(
                    labelText: 'اختر التوقيت',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: '02:00 مساءً',
                      child: Text('02:00 مساءً'),
                    ),
                    DropdownMenuItem(
                      value: '03:00 مساءً',
                      child: Text('03:00 مساءً'),
                    ),
                    DropdownMenuItem(
                      value: '05:30 مساءً',
                      child: Text('05:30 مساءً'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedTime = value);
                    }
                  },
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('إلغاء'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      showMessage('تم تعديل الموعد إلى $selectedTime');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('تأكيد'),
                  ),
                ],
              ),
            );
          },
        );
      },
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
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 25),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPageTitle(),
                          const SizedBox(height: 18),
                          _buildCalendar(),
                          const SizedBox(height: 18),
                          _buildTabs(),
                          const SizedBox(height: 18),
                          _buildAiBanner(),
                          const SizedBox(height: 22),
                          _buildSectionTitle(),
                          const SizedBox(height: 14),
                          if (loading)
                            const Padding(
                              padding: EdgeInsets.all(40),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          ...filteredInterviews.map(
                            (interview) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildInterviewCard(interview),
                            ),
                          ),
                          if (!loading && filteredInterviews.isEmpty) _buildEmptyState(),
                          const SizedBox(height: 5),
                          _buildSyncCard(),
                          const SizedBox(height: 20),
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

  Widget _buildHeader() {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        border: Border(
          bottom: BorderSide(color: surfaceHigh.withOpacity(0.8)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          const AppLogo(),
          const Spacer(),
          IconButton(
            onPressed: () => AppNav.openNotifications(context),
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xFF464555),
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageTitle() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'جدول المقابلات',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'إدارة وتنسيق لقاءات تقييم الكفاءات',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF777587),
                ),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: showScheduleDialog,
          icon: const Icon(Icons.add_circle_outline, size: 18),
          label: const Text('جدولة جديدة'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                color: primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'أكتوبر 2024',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => showMessage('الأسبوع السابق'),
                icon: const Icon(Icons.chevron_right, size: 20),
              ),
              const Text(
                'الأسبوع الحالي',
                style: TextStyle(
                  color: primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => showMessage('الأسبوع القادم'),
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: days.map((day) {
              final int number = day['number'];
              final bool isSelected = selectedDay == number;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => selectedDay = number);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: isSelected ? primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: primary.withOpacity(0.18),
                                blurRadius: 7,
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          day['day'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            color: isSelected
                                ? const Color(0xFFE2DFFF)
                                : const Color(0xFF777587),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$number',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : textColor,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: day['dot'] == null
                                ? Colors.transparent
                                : isSelected
                                    ? const Color(0xFF6FFBBE)
                                    : day['dot'],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = [
      {
        'title': 'القادمة',
        'icon': Icons.play_circle_outline,
        'count': '5',
      },
      {
        'title': 'في انتظار التأكيد',
        'icon': Icons.pending_actions,
        'count': '3',
      },
      {
        'title': 'المكتملة',
        'icon': Icons.check_circle_outline,
        'count': '14',
      },
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (index) {
          final bool active = selectedTab == index;
          final tab = tabs[index];

          return Padding(
            padding: const EdgeInsets.only(left: 7),
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: active ? primary : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.025),
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      tab['icon'] as IconData,
                      size: 16,
                      color: active ? Colors.white : Colors.black54,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      tab['title'] as String,
                      style: TextStyle(
                        color: active ? Colors.white : Colors.black54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: active ? Colors.white24 : surfaceLow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tab['count'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          color: active ? Colors.white : textColor,
                        ),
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

  Widget _buildAiBanner() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            Color(0xFFE4E0FF),
            Color(0xFFF2F3FF),
            Colors.white,
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.smart_toy_outlined,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'مساعد HirePath الذكي',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    SizedBox(width: 7),
                    Text(
                      'تلقائي',
                      style: TextStyle(
                        color: secondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Text(
                  'يقوم الذكاء الاصطناعي بتحليل الفجوة المهارية بين متطلبات المنصب وملف المرشح وتوليد 5 أسئلة تقنية متعمقة لتسهيل اتخاذ قرار التوظيف.',
                  style: TextStyle(
                    color: Color(0xFF646477),
                    fontSize: 11,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'جدول اليوم والمواعيد الأقرب',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        Text(
          '${filteredInterviews.length} مقابلات معروضة',
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildInterviewCard(Map<String, dynamic> interview) {
    final bool first = interview['candidate'] == 'أحمد محمود';
    final bool pending = interview['status'] == 'انتظار التأكيد';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (first)
            Container(
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primary, secondary, Color(0xFF4F46E5)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceLow,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule,
                        color: primary,
                        size: 15,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          interview['time'],
                          style: const TextStyle(
                            color: primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: pending
                        ? const Color(0xFFFFE8C7)
                        : first
                            ? const Color(0xFFFFDAD6)
                            : const Color(0xFF6FF8BB),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    interview['statusLabel'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: pending
                          ? const Color(0xFF653E00)
                          : first
                              ? const Color(0xFF93000A)
                              : secondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: interview['image'] == null ? Container(width: 52, height: 52, color: surfaceHigh, child: const Icon(Icons.person, color: primary, size: 28)) : Image.network( interview['image'],
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 52,
                    height: 52,
                    color: surfaceHigh,
                    child: const Icon(
                      Icons.person,
                      color: primary,
                      size: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      interview['title'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text.rich(
                      TextSpan(
                        text: pending ? 'المرشح: ' : 'المرشح: ',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                        children: [
                          TextSpan(
                            text: interview['candidate'],
                            style: const TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    if (first)
                      const Row(
                        children: [
                          Icon(
                            Icons.videocam,
                            color: primary,
                            size: 15,
                          ),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'عبر اتصال HirePath الذكي المباشر (HD Video)',
                              style: TextStyle(
                                color: primary,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      )
                    else if (!pending)
                      Wrap(
                        spacing: 6,
                        runSpacing: 5,
                        children: [
                          _skillChip('Figma System'),
                          _skillChip('UX Research'),
                        ],
                      )
                    else
                      const Text(
                        'تقييم الملاءمة الثقافية وتوقعات العرض الوظيفي',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (first) ...[
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: surfaceLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.engineering,
                      color: primary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'اللجنة الفنية',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          interview['committee'],
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'التطابق: ',
                          style: TextStyle(fontSize: 9),
                        ),
                        Text(
                          interview['score'],
                          style: const TextStyle(
                            color: secondary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _primaryButton(
              icon: Icons.videocam,
              title: (interview['meetingLink'] ?? '').toString().isEmpty
                  ? 'إضافة رابط المقابلة 🔗'
                  : 'انضمام للمقابلة المباشرة 🎥',
              onTap: () => joinInterview(interview),
            ),
            if ((interview['meetingLink'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 9),
              _secondaryButton(
                icon: Icons.edit_outlined,
                title: 'تعديل رابط المقابلة',
                onTap: () => editMeetingLink(interview),
              ),
            ],
          ] else if (!pending) ...[
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: surfaceLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                interview['description'],
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 11,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _secondaryButton(
              icon: Icons.psychology,
              title: 'تفاصيل الموعد والأسئلة المقترحة بالذكاء الاصطناعي',
              onTap: () => showInterviewDetails(interview),
            ),
          ] else ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _smallActionButton(
                    Icons.check_circle, 'تأكيد المقابلة', () => confirmInterview(interview),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _smallActionButton(
                    Icons.cancel_outlined, 'إلغاء المقابلة', () => setInterviewStatus(interview, 'cancelled'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _skillChip(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: surfaceHigh,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: primary,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _primaryButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: surfaceHigh,
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(vertical: 13),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _smallActionButton(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(
        title,
        style: const TextStyle(fontSize: 11),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: surfaceLow,
        foregroundColor: textColor,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(vertical: 11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_available,
            color: primary,
            size: 42,
          ),
          SizedBox(height: 12),
          Text(
            'لا توجد مقابلات في هذا القسم',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'ستظهر المقابلات هنا عند توفرها',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 7,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: secondary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sync,
              color: secondary,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مزامنة Google Calendar & Outlook',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'المواعيد تتحدث تلقائياً مع جداول فريق التوظيف',
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF6FFBBE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'نشط',
              style: TextStyle(
                color: Color(0xFF002113),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final items = [
      {'icon': Icons.dashboard_outlined, 'title': 'لوحة التحكم'},
      {'icon': Icons.business_center_outlined, 'title': 'الوظائف'},
      {'icon': Icons.groups_outlined, 'title': 'المرشحين'},
      {'icon': Icons.video_call_outlined, 'title': 'المقابلات'},
      {'icon': Icons.domain_outlined, 'title': 'ملف الشركة'},
    ];

    return Container(
      height: 68,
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
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final bool active = selectedNav == index;

            return Expanded(
              child: InkWell(
                onTap: () {
                  if (index != 3) {
                    AppNav.companyTab(context, index);
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      items[index]['icon'] as IconData,
                      size: 23,
                      color: active
                          ? primary
                          : const Color(0xFF777587),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items[index]['title'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight:
                            active ? FontWeight.bold : FontWeight.normal,
                        color: active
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
      ),
    );
  }
}
