
import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import 'create_job.dart' as create_page;
import 'candidates.dart' as cand_page;
import '../../navigation/app_logo.dart';

class CompanyJobsPage extends StatefulWidget {
  const CompanyJobsPage({super.key});

  @override
  State<CompanyJobsPage> createState() => _CompanyJobsPageState();
}

class _CompanyJobsPageState extends State<CompanyJobsPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surface = Colors.white;
  static const Color secondary = Color(0xFF006C49);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF777587);

  int selectedTab = 0;
  int selectedNav = 1;
  bool loading = true;

  static const List<IconData> _icons = [
    Icons.devices,
    Icons.design_services,
    Icons.terminal,
    Icons.work_outline,
  ];

  @override
  void initState() {
    super.initState();
    loadJobs();
  }

  Future<void> loadJobs() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.get('/companies/jobs');
      final list = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        jobs.clear();
        for (var i = 0; i < list.length; i++) {
          final j = list[i];
          j['icon'] = _icons[i % _icons.length];
          j['color'] = i.isEven ? primary : const Color(0xFF885500);
          jobs.add(j);
        }
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> openEditor([Map<String, dynamic>? job]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => create_page.CompanyCreateJobPage(job: job)),
    );
    if (changed == true && mounted) loadJobs();
  }

  Future<void> deleteJob(int index) async {
    final id = jobs[index]['id'];
    try {
      await ApiService.delete('/companies/jobs/$id');
      if (!mounted) return;
      setState(() => jobs.removeAt(index));
      showMessage('تم حذف الإعلان');
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> duplicateJob(int index) async {
    final j = jobs[index];
    try {
      await ApiService.post('/companies/jobs', {
        'title': '${j['title']} (نسخة)',
        'location': j['location'],
        'description': j['description'],
        'workType': j['type'],
        'experienceLevel': j['experienceLevel'],
        'minSalary': j['minSalary'],
        'maxSalary': j['maxSalary'],
        'skills': j['skills'],
        'benefits': j['benefits'],
        'status': 'draft',
      });
      if (!mounted) return;
      showMessage('تم نسخ الإعلان كمسودة');
      loadJobs();
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  void openApplicants(Map<String, dynamic> job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => cand_page.CompanyCandidatesPage(initialJobId: job['id'] as int?),
      ),
    );
  }

  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> jobs = [];

  List<Map<String, dynamic>> get filteredJobs {
    final query = searchController.text.trim().toLowerCase();

    return jobs.where((job) {
      final status = job['status'];

      final matchesTab = selectedTab == 0
          ? status == 'active'
          : selectedTab == 1
              ? status == 'closed'
              : status == 'draft';

      final skills = (job['skills'] as List).join(' ').toLowerCase();

      final matchesSearch = query.isEmpty ||
          job['title'].toString().toLowerCase().contains(query) ||
          job['location'].toString().toLowerCase().contains(query) ||
          skills.contains(query);

      return matchesTab && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> changeJobStatus(int index, String status) async {
    final id = jobs[index]['id'];
    try {
      await ApiService.patch('/companies/jobs/$id/status', {'status': status});
      if (!mounted) return;
      setState(() {
        jobs[index]['status'] = status;
      });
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
        backgroundColor: background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPageBanner(),
                      const SizedBox(height: 16),
                      _buildTabs(),
                      const SizedBox(height: 16),
                      _buildSearch(),
                      const SizedBox(height: 16),
                      ..._buildJobList(),
                      const SizedBox(height: 18),
                      _buildGrowthCard(),
                    ],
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
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: surface,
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
          const AppLogo(),
          const Spacer(),
          IconButton(
            onPressed: () => AppNav.openNotifications(context),
            icon: const Icon(Icons.notifications_none),
            color: muted,
          ),
          Container(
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
        ],
      ),
    );
  }

  Widget _buildPageBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.09),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.work_history,
              color: primary,
              size: 25,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إدارة الوظائف المعلنة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'متابعة الفرص والكوادر الشابة المتقدمة',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          ElevatedButton.icon(
            onPressed: () => openEditor(),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('نشر'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              minimumSize: const Size(0, 42),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = [
      {'title': 'النشطة', 'count': '4'},
      {'title': 'المغلقة', 'count': '2'},
      {'title': 'المسودات', 'count': '1'},
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedTab = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? surface : Colors.transparent,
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tabs[index]['title']!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? primary : muted,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? primary.withOpacity(0.1)
                            : const Color(0xFFDAE2FD),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tabs[index]['count']!,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected ? primary : muted,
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

  Widget _buildSearch() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.025),
                  blurRadius: 4,
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'البحث في المسمى، المهارة أو الموقع...',
                hintStyle: TextStyle(fontSize: 11, color: muted),
                prefixIcon: Icon(Icons.search, color: muted, size: 21),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(9),
          ),
          child: IconButton(
            onPressed: _showFilters,
            icon: const Icon(Icons.tune, color: muted),
          ),
        ),
      ],
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تصفية الوظائف',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('يمكنك البحث باستخدام المسمى أو المهارة أو الموقع'),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      searchController.clear();
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('مسح البحث'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildJobList() {
    final list = filteredJobs;

    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (list.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              const Icon(Icons.work_off_outlined, size: 42, color: muted),
              const SizedBox(height: 12),
              Text(
                selectedTab == 2
                    ? 'لا توجد مسودات حالياً'
                    : 'لا توجد وظائف مطابقة للبحث',
                style: const TextStyle(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ];
    }

    return list.map((job) {
      final index = jobs.indexOf(job);
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: _buildJobCard(job, index),
      );
    }).toList();
  }

  Widget _buildJobCard(Map<String, dynamic> job, int index) {
    final isActive = job['status'] == 'active';
    final skills = job['skills'] as List;

    return Container(
      decoration: BoxDecoration(
        color: isActive ? surface : const Color(0xFFF7F7FC),
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 7,
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (job['color'] as Color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        job['icon'] as IconData,
                        color: job['color'] as Color,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            job['title'],
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 10,
                            runSpacing: 5,
                            children: [
                              _smallInfo(
                                Icons.location_on_outlined,
                                job['location'],
                              ),
                              _smallInfo(
                                Icons.work_outline,
                                job['type'],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    _statusBadge(isActive),
                  ],
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _metric(
                      Icons.group,
                      '${job['applicants']} متقدماً',
                      primary,
                    ),
                    if (isActive)
                      _metric(
                        Icons.verified,
                        '${job['matches']} تطابق 90%+',
                        secondary,
                      ),
                    _metric(
                      Icons.schedule,
                      job['published'],
                      muted,
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Wrap(
                  spacing: 6,
                  runSpacing: 7,
                  children: skills.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAEDFF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        skill,
                        style: const TextStyle(
                          fontSize: 10,
                          color: muted,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFF2F3FF),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(13),
              ),
            ),
            child: Row(
              children: [
                _actionIcon(
                  Icons.more_vert,
                  'خيارات إضافية',
                  () => _showJobOptions(index),
                ),
                if (isActive)
                  _actionIcon(
                    Icons.pause_circle_outline,
                    'إيقاف مؤقت',
                    () {
                      changeJobStatus(index, 'closed');
                      showMessage('تم إيقاف الوظيفة مؤقتاً');
                    },
                  )
                else
                  _actionIcon(
                    Icons.play_circle_outline,
                    'إعادة التنشيط',
                    () {
                      changeJobStatus(index, 'active');
                      showMessage('تمت إعادة تنشيط الوظيفة');
                    },
                    color: secondary,
                  ),
                if (isActive)
                  _actionIcon(
                    Icons.edit_outlined,
                    'تعديل الإعلان',
                    () => openEditor(job),
                  ),
                const Spacer(),
                Flexible(
                  child: ElevatedButton(
                    onPressed: () => openApplicants(job),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isActive
                          ? primary
                          : const Color(0xFFDAE2FD),
                      foregroundColor: isActive ? Colors.white : textColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 10,
                      ),
                      minimumSize: const Size(0, 36),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      '${isActive ? 'إدارة' : 'مراجعة'} المتقدمين (${job['applicants']})',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10),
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

  Widget _smallInfo(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: muted),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: muted),
        ),
      ],
    );
  }

  Widget _statusBadge(bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: active
            ? const Color(0xFFE0F5EB)
            : const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'نشطة' : 'مغلقة مؤقتاً',
        style: TextStyle(
          fontSize: 9,
          color: active ? secondary : muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _metric(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionIcon(
    IconData icon,
    String tooltip,
    VoidCallback onTap, {
    Color color = muted,
  }) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(
        minWidth: 34,
        minHeight: 36,
      ),
      icon: Icon(icon, size: 20, color: color),
    );
  }

  void _showJobOptions(int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('تعديل الإعلان'),
                  onTap: () {
                    Navigator.pop(context);
                    openEditor(jobs[index]);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.copy),
                  title: const Text('نسخ الإعلان'),
                  onTap: () {
                    Navigator.pop(context);
                    duplicateJob(index);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('حذف الإعلان'),
                  onTap: () {
                    Navigator.pop(context);
                    deleteJob(index);
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrowthCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primary.withOpacity(0.1),
            const Color(0xFFF2F3FF),
            surface,
          ],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: const BoxDecoration(
              color: primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تحليل ذكي للمهارات التنافسية',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'يقوم HirePath بمقارنة متطلبات وظائفك بكوادر الجامعات المصرية آلياً.',
                  style: TextStyle(
                    fontSize: 10,
                    color: muted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.insights, color: primary, size: 25),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final items = [
      {'title': 'لوحة التحكم', 'icon': Icons.dashboard_outlined},
      {'title': 'الوظائف', 'icon': Icons.business_center_outlined},
      {'title': 'المرشحين', 'icon': Icons.groups_outlined},
      {'title': 'المقابلات', 'icon': Icons.video_call_outlined},
      {'title': 'ملف الشركة', 'icon': Icons.domain_outlined},
    ];

    return Container(
      decoration: BoxDecoration(
        color: surface.withOpacity(0.97),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
              final active = selectedNav == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index != 1) {
                      AppNav.companyTab(context, index);
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[index]['icon'] as IconData,
                        size: 23,
                        color: active ? primary : muted,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[index]['title'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9,
                          color: active ? primary : muted,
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
