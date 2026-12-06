
import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import '../../navigation/app_logo.dart';

class CompanyCandidatesPage extends StatefulWidget {
  final int? initialJobId;

  const CompanyCandidatesPage({super.key, this.initialJobId});

  @override
  State<CompanyCandidatesPage> createState() =>
      _CompanyCandidatesPageState();
}

class _CompanyCandidatesPageState extends State<CompanyCandidatesPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color secondary = Color(0xFF006C49);
  static const Color surface = Color(0xFFFAF8FF);
  static const Color surfaceLow = Color(0xFFF2F3FF);
  static const Color surfaceContainer = Color(0xFFEAEDFF);
  static const Color onSurface = Color(0xFF131B2E);
  static const Color muted = Color(0xFF464555);

  final List<String> jobs = ['كل الوظائف'];

  String selectedJob = 'كل الوظائف';
  final List<int?> jobIds = [null];
  bool loading = true;
  String selectedFilter = 'all';

  int _countOf(String id) => id == 'all'
      ? candidates.length
      : candidates.where((c) => (c['category'] as List<String>).contains(id)).length;

  int? get selectedJobId {
    final i = jobs.indexOf(selectedJob);
    return i < 0 ? null : jobIds[i];
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final res = await ApiService.get('/companies/jobs');
      final list = res['data'] as List;
      if (!mounted) return;
      setState(() {
        for (final j in list) {
          final m = Map<String, dynamic>.from(j as Map);
          jobs.add(m['title'].toString());
          jobIds.add(m['id'] as int);
          if (widget.initialJobId != null && m['id'] == widget.initialJobId) {
            selectedJob = m['title'].toString();
          }
        }
      });
    } catch (error) {
      if (mounted) showMessage(ApiService.messageOf(error));
    }
    await loadCandidates();
  }

  Future<void> loadCandidates() async {
    setState(() => loading = true);
    try {
      final id = selectedJobId;
      final res = await ApiService.get(
        '/companies/candidates',
        query: id == null ? null : {'jobId': id},
      );
      final list = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        candidates
          ..clear()
          ..addAll(list.map((c) => <String, dynamic>{
                'id': c['id'],
                'name': c['name'],
                'degree': c['degree'],
                'badge': c['jobTitle'],
                'score': (c['score'] as num).round(),
                'category': List<String>.from((c['category'] as List).map((e) => e.toString())),
                'skillsTitle': 'المهارات المتطابقة مع الوظيفة',
                'skillsCount': c['skillsCount'],
                'skills': List<String>.from((c['skills'] as List).map((e) => e.toString())),
                'gap': c['gap'],
                'image': null,
                'status': c['status'],
              }));
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage(ApiService.messageOf(error));
    }
  }

  final List<Map<String, dynamic>> candidates = [];

  List<Map<String, dynamic>> get filteredCandidates {
    if (selectedFilter == 'all') return candidates;

    return candidates.where((candidate) {
      final categories = candidate['category'] as List<String>;
      return categories.contains(selectedFilter);
    }).toList();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF283044),
      ),
    );
  }

  void selectJob() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'اختيار الوظيفة',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                ...jobs.map((job) {
                  final selected = job == selectedJob;
                  return ListTile(
                    title: Text(job, textAlign: TextAlign.right),
                    trailing: selected
                        ? const Icon(Icons.check_circle, color: primary)
                        : const Icon(Icons.circle_outlined),
                    onTap: () {
                      setState(() => selectedJob = job);
                      Navigator.pop(context);
                      loadCandidates();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> inviteCandidate(Map<String, dynamic> candidate) async {
    try {
      await ApiService.patch(
        '/companies/applications/${candidate['id']}/status',
        {'status': 'shortlisted'},
      );
      if (!mounted) return;
      showMessage('تم ترشيح ${candidate['name']} وإرسال دعوة لحجز موعد المقابلة');
      loadCandidates();
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  void showCandidate(Map<String, dynamic> candidate) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(candidate['name'].toString()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(candidate['degree'].toString()),
              const SizedBox(height: 8),
              Text('الوظيفة: ${candidate['badge']}'),
              Text('نسبة التوافق: ${candidate['score']}%'),
              const SizedBox(height: 8),
              Text('المهارات: ${(candidate['skills'] as List<String>).join('، ')}'),
              if (candidate['gap'] != null) ...[
                const SizedBox(height: 8),
                Text(candidate['gap'].toString()),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> hireCandidate(Map<String, dynamic> candidate) async {
    try {
      await ApiService.patch(
        '/companies/applications/${candidate['id']}/status',
        {'status': 'hired'},
      );
      if (!mounted) return;
      showMessage('تم قبول ${candidate['name']} وإرسال إشعار له 🎉');
      loadCandidates();
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  VoidCallback? primaryAction(Map<String, dynamic> c) {
    switch (c['status']) {
      case 'submitted':
      case 'reviewed':
        return () => inviteCandidate(c);
      case 'interview':
        return () => hireCandidate(c);
      default:
        return null; // shortlisted / hired / rejected
    }
  }

  IconData primaryIcon(Map<String, dynamic> c) {
    switch (c['status']) {
      case 'interview':
        return Icons.how_to_reg;
      case 'hired':
        return Icons.check_circle;
      case 'rejected':
        return Icons.block;
      case 'shortlisted':
        return Icons.hourglass_top;
      default:
        return Icons.calendar_month;
    }
  }

  String primaryLabel(Map<String, dynamic> c) {
    switch (c['status']) {
      case 'interview':
        return 'قبول المرشح';
      case 'hired':
        return 'تم القبول';
      case 'rejected':
        return 'تم الرفض';
      case 'shortlisted':
        return 'بانتظار حجز المقابلة';
      default:
        return 'دعوة للمقابلة';
    }
  }

  Future<void> rejectCandidate(Map<String, dynamic> candidate) async {
    try {
      await ApiService.patch(
        '/companies/applications/${candidate['id']}/status',
        {'status': 'rejected'},
      );
      if (!mounted) return;
      showMessage('تم رفض طلب ${candidate['name']}');
      loadCandidates();
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: surface,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.white,
          titleSpacing: 18,
          title: Row(
            children: [
          const AppLogo(),
            ],
          ),
          actions: [
            IconButton(
              onPressed: () => AppNav.openNotifications(context),
              icon: const Icon(Icons.notifications_none, color: muted),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: primary,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => showMessage('الملف الشخصي'),
                  icon: const Icon(Icons.person, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  _buildJobSelector(),
                  const SizedBox(height: 15),
                  _buildFilters(),
                  const SizedBox(height: 12),
                  if (loading)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ...filteredCandidates.map(
                    (candidate) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _buildCandidateCard(candidate),
                    ),
                  ),
                  if (!loading && filteredCandidates.isEmpty) const Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        'لا يوجد مرشحون في هذا التصنيف',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildJobSelector() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: primary, size: 17),
              const SizedBox(width: 5),
              const Expanded(
                child: Text(
                  'نظام الفرز والترشيح التلقائي',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF6CF8BB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: secondary, size: 7),
                    SizedBox(width: 5),
                    Text(
                      'نشط الآن',
                      style: TextStyle(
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
          const SizedBox(height: 13),
          InkWell(
            onTap: selectJob,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: surfaceLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.code, color: primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مرشحو وظيفة:',
                          style: TextStyle(color: muted, fontSize: 11),
                        ),
                        Text(
                          selectedJob,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.expand_more, color: muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.psychology, color: primary, size: 16),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  'تم تقييم الكفاءات بدقة الذكاء الاصطناعي',
                  style: TextStyle(fontSize: 10, color: muted),
                ),
              ),
              Text(
                '38 سيرة ذاتية',
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = [
      {'id': 'all', 'title': 'الكل', 'count': _countOf('all').toString()},
      {'id': 'top', 'title': 'أعلى مطابقة (90%+)', 'count': _countOf('top').toString()},
      {'id': 'ready', 'title': 'جاهز للمقابلة', 'count': _countOf('ready').toString()},
      {'id': 'reviewed', 'title': 'تمت المراجعة', 'count': _countOf('reviewed').toString()},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final active = selectedFilter == filter['id'];
          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => setState(
                () => selectedFilter = filter['id']!,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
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
                    Text(
                      filter['title']!,
                      style: TextStyle(
                        color: active ? Colors.white : onSurface,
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
                        color: active
                            ? Colors.white.withOpacity(0.2)
                            : surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        filter['count']!,
                        style: TextStyle(
                          color: active ? Colors.white : muted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCandidateCard(Map<String, dynamic> candidate) {
    final int score = candidate['score'];
    final bool top = score >= 90;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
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
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: candidate['image'] == null ? Container(width: 52, height: 52, color: surfaceContainer, child: const Icon(Icons.person, color: primary)) : Image.network( candidate['image'],
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 52,
                        height: 52,
                        color: surfaceContainer,
                        child: const Icon(Icons.person, color: primary),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: const BoxDecoration(
                        color: secondary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          candidate['name'],
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: onSurface,
                          ),
                        ),
                        _smallBadge(candidate['badge']),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      candidate['degree'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              _buildScore(score, top),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              const Icon(Icons.verified, color: secondary, size: 15),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  candidate['skillsTitle'],
                  style: const TextStyle(fontSize: 11, color: muted),
                ),
              ),
              Flexible(
                child: Text(
                  candidate['skillsCount'],
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: top ? secondary : primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 7,
            children: (candidate['skills'] as List<String>)
                .map((skill) => _skillChip(skill, top))
                .toList(),
          ),
          if (candidate['gap'] != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E7FF).withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.trending_up,
                    color: Color(0xFF885500),
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      candidate['gap'],
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: ElevatedButton.icon(
                  onPressed: primaryAction(candidate), icon: Icon(primaryIcon(candidate), size: 17), label: Text( primaryLabel(candidate), maxLines: 1, style: const TextStyle(fontSize: 11), ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: () => showCandidate(candidate),
                  icon: const Icon(Icons.description, size: 16),
                  label: const Text(
                    'عرض السيرة',
                    maxLines: 1,
                    style: TextStyle(fontSize: 10),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: surfaceContainer,
                    foregroundColor: onSurface,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              SizedBox(
                width: 42,
                height: 42,
                child: IconButton(
                  onPressed: () => rejectCandidate(candidate),
                  style: IconButton.styleFrom(
                    backgroundColor: surfaceContainer,
                    foregroundColor: primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  tooltip: 'رفض المرشح',
                  icon: const Icon(Icons.person_off_outlined, size: 19),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScore(int score, bool top) {
    final color = top ? secondary : primary;

    return Column(
      children: [
        SizedBox(
          width: 55,
          height: 55,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 55,
                height: 55,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 4,
                  backgroundColor: surfaceContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Text(
                '$score%',
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          top ? 'تطابق ذكي' : 'تطابق واعد',
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _smallBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: primary.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: primary,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _skillChip(String skill, bool top) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: top
            ? secondary.withOpacity(0.09)
            : primary.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check,
            size: 12,
            color: top ? secondary : primary,
          ),
          const SizedBox(width: 4),
          Text(
            skill,
            style: TextStyle(
              color: top ? secondary : primary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.dashboard_outlined, 'label': 'لوحة التحكم'},
      {'icon': Icons.business_center_outlined, 'label': 'الوظائف'},
      {'icon': Icons.groups, 'label': 'المرشحين'},
      {'icon': Icons.video_call_outlined, 'label': 'المقابلات'},
      {'icon': Icons.domain_outlined, 'label': 'ملف الشركة'},
    ];

    return Container(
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
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final active = index == 2;
              return InkWell(
                onTap: () {
                  if (!active) {
                    AppNav.companyTab(context, index);
                  }
                },
                child: SizedBox(
                  width: MediaQuery.of(context).size.width / 5,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[index]['icon'] as IconData,
                        color: active ? primary : muted,
                        size: 23,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        items[index]['label'] as String,
                        maxLines: 1,
                        style: TextStyle(
                          color: active ? primary : muted,
                          fontSize: 9,
                          fontWeight:
                              active ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
