
import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import 'job_details.dart' as details_page;
import '../../navigation/app_layout.dart';

const Color primaryColor = Color(0xFF4338CA);
const Color secondaryColor = Color(0xFF0D9488);
const Color backgroundColor = Color(0xFFF0F4FA);
const Color textColor = Color(0xFF0F172A);
const Color mutedColor = Color(0xFF64748B);

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final TextEditingController searchController = TextEditingController();

  int selectedNavIndex = 1;
  String searchQuery = '';
  String selectedFilter = 'الكل';

  final List<Map<String, dynamic>> jobs = [];

  final Set<int> savedJobs = {};
  bool loading = true;

  static const List<List<Color>> _palette = [
    [Color(0xFFE0E7FF), primaryColor],
    [Color(0xFFFFE4E6), Color(0xFFBE123C)],
    [Color(0xFFCCFBF1), Color(0xFF0F766E)],
    [Color(0xFFFEF3C7), Color(0xFFB45309)],
  ];

  @override
  void initState() {
    super.initState();
    loadJobs();
  }

  Future<void> loadJobs() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.get('/jobs', query: {'limit': 50});
      final list = (res['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      if (!mounted) return;
      setState(() {
        jobs.clear();
        savedJobs.clear();
        for (var i = 0; i < list.length; i++) {
          final j = list[i];
          final colors = _palette[i % _palette.length];
          final info = j['companyInfo'] is Map ? Map<String, dynamic>.from(j['companyInfo'] as Map) : <String, dynamic>{};
          jobs.add({
            'id': j['id'],
            'initials': j['initials'],
            'title': j['title'],
            'company': j['company'],
            'location': j['location'],
            'match': j['match'],
            'matchLabel': j['matchLabel'],
            'workType': j['workType'],
            'place': (info['address'] ?? j['location'] ?? '').toString(),
            'skills': j['skills'],
            'verifiedSkills': j['verifiedSkills'],
            'color': colors[0],
            'textColor': colors[1],
          });
          if (j['saved'] == true) savedJobs.add(j['id'] as int);
        }
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loading = false);
      showMessage(ApiService.messageOf(error));
    }
  }

  List<Map<String, dynamic>> get filteredJobs {
    return jobs.where((job) {
      final query = searchQuery.trim().toLowerCase();

      final matchesSearch = query.isEmpty ||
          job['title'].toString().toLowerCase().contains(query) ||
          job['company'].toString().toLowerCase().contains(query) ||
          job['location'].toString().toLowerCase().contains(query) ||
          (job['skills'] as List)
              .any((skill) => skill.toString().toLowerCase().contains(query));

      final matchesFilter = selectedFilter == 'الكل' ||
          (selectedFilter == 'عن بُعد' &&
              job['workType'].toString().contains('عن بُعد')) ||
          (selectedFilter == 'تدريب' &&
              job['workType'].toString().contains('تدريب')) ||
          (selectedFilter == 'دوام كامل' &&
              job['workType'].toString().contains('دوام كامل'));

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1E293B),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> toggleBookmark(int id) async {
    try {
      final res = await ApiService.post('/jobs/$id/bookmark');
      if (!mounted) return;
      setState(() {
        if (res['saved'] == true) {
          savedJobs.add(id);
        } else {
          savedJobs.remove(id);
        }
      });
      showMessage(res['message']?.toString() ?? 'تم التحديث');
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  void openFilters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filters = ['الكل', 'دوام كامل', 'عن بُعد', 'تدريب'];

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 30,
              ),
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
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'تصفية الوظائف',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'نوع العمل',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: filters.map((filter) {
                      final isSelected = selectedFilter == filter;

                      return ChoiceChip(
                        label: Text(filter),
                        selected: isSelected,
                        selectedColor: primaryColor,
                        backgroundColor: const Color(0xFFF1F5F9),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : mutedColor,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setSheetState(() {
                            selectedFilter = filter;
                          });
                          setState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'عرض النتائج',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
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
        backgroundColor: backgroundColor,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSearch(),
                          const SizedBox(height: 16),
                          _buildSmartMatchBanner(),
                          const SizedBox(height: 22),
                          _buildJobsTitle(),
                          const SizedBox(height: 14),
                          if (loading) const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: CircularProgressIndicator())) else if (filteredJobs.isEmpty) _buildEmptyState() else
                            ...filteredJobs.map(
                              (job) => Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _buildJobCard(job),
                              ),
                            ),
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
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE0E7FF).withValues(alpha: 0.8),
          ),
        ),
      ),
      child: Row(
        children: [
          Image.network(
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBWcaDSlLcLZ_jBl8mBwjaCfSwUsDZ7oAQIpgfFejRB6OBzpHdSEHYp-UbjgVq9HcWcHkXeBPl9tOXG0qOmvMr4VVYk1hjq8CNQ9h_A-1wET14yyKRcmDS64HlXP0AntEaS8opHMcHB6rL08Oy190WKNeYo1B-qgryIxkJKmWxFMcAoOwbKeSCHNuhPuFHLDEPNbcFyh7wm7LbMrlYfbOHi-b-GnZwFIIZbI2lcQoadStcAIA11W7Jk',
            width: 36,
            height: 36,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.work_outline,
              color: primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: -0.4,
            ),
          ),
          const Spacer(),
          _headerButton(
            icon: Icons.notifications_none_rounded,
            onTap: () => AppNav.openNotifications(context),
            showDot: true,
          ),
          const SizedBox(width: 9),
          InkWell(
            onTap: () => showMessage('الملف الشخصي'),
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF4338CA)],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE0E7FF), width: 2),
              ),
              child: const Icon(
                Icons.person_outline,
                color: Colors.white,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required VoidCallback onTap,
    bool showDot = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 37,
        height: 37,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 21, color: mutedColor),
            if (showDot)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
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
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'ابحث عن وظيفة، مهارة، أو شركة...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF64748B),
                  size: 21,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() => searchQuery = '');
                        },
                        icon: const Icon(Icons.close, size: 18),
                      )
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        InkWell(
          onTap: openFilters,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: textColor,
              size: 21,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartMatchBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3FF),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFCCFBF1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Color(0xFF0F766E),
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
                        'توفيق ذكي مخصص',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 7),
                    Text(
                      '+85%',
                      style: TextStyle(
                        color: Color(0xFF0F766E),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'وجّهنا الخوارزمية لفرص تناسب خلفيتك التقنية بدقة',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          const Icon(
            Icons.chevron_left,
            color: primaryColor,
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _buildJobsTitle() {
    return Row(
      children: [
        const Text(
          'أبرز الوظائف المتاحة',
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 7),
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: primaryColor,
            shape: BoxShape.circle,
          ),
        ),
        const Spacer(),
        Text(
          '${filteredJobs.length} فرص نشطة',
          style: const TextStyle(
            color: mutedColor,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    final int id = job['id'];
    final int match = job['match'];
    final bool isSaved = savedJobs.contains(id);
    final List<String> skills = List<String>.from(job['skills']);
    final List<String> verifiedSkills =
        List<String>.from(job['verifiedSkills']);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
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
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: job['color'],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    job['initials'],
                    style: TextStyle(
                      color: job['textColor'],
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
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
                      job['title'],
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${job['company']} • ${job['location']}',
                      style: const TextStyle(
                        color: mutedColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _buildMatchIndicator(match, job['matchLabel']),
            ],
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _infoTag(
                Icons.schedule_rounded,
                job['workType'],
              ),
              _infoTag(
                Icons.apartment_rounded,
                job['place'],
              ),
            ],
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 6,
            runSpacing: 7,
            children: skills.map((skill) {
              final bool verified = verifiedSkills.contains(skill);

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: verified
                      ? const Color(0xFFCCFBF1)
                      : const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (verified) ...[
                      const Icon(
                        Icons.check,
                        color: Color(0xFF0F766E),
                        size: 13,
                      ),
                      const SizedBox(width: 3),
                    ],
                    Text(
                      skill,
                      style: TextStyle(
                        color: verified
                            ? const Color(0xFF115E59)
                            : const Color(0xFF334155),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: const Color(0xFFF1F5F9),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: () => toggleBookmark(id),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? primaryColor : mutedColor,
                    size: 21,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => details_page.JobDetailsPage(jobId: id),
                        ),
                      );
                      if (mounted) loadJobs();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'عرض التفاصيل والتقديم',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_back, size: 17),
                      ],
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

  Widget _buildMatchIndicator(int match, String label) {
    return Column(
      children: [
        SizedBox(
          width: 45,
          height: 45,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 45,
                height: 45,
                child: CircularProgressIndicator(
                  value: match / 100,
                  strokeWidth: 3,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    secondaryColor,
                  ),
                ),
              ),
              Text(
                '$match%',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: secondaryColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: secondaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _infoTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: mutedColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                color: mutedColor,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            color: Color(0xFF94A3B8),
            size: 48,
          ),
          SizedBox(height: 12),
          Text(
            'لا توجد وظائف مطابقة',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'جرّب تغيير كلمات البحث أو الفلاتر',
            style: TextStyle(
              fontSize: 12,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final items = [
      {'icon': Icons.home_outlined, 'label': 'الرئيسية'},
      {'icon': Icons.work_outline, 'label': 'الوظائف'},
      {'icon': Icons.assignment_outlined, 'label': 'الطلبات'},
      {'icon': Icons.auto_awesome_outlined, 'label': 'المطابقة'},
      {'icon': Icons.description_outlined, 'label': 'السيرة'},
      {'icon': Icons.person_outline, 'label': 'حسابي'},
    ];

    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (index) {
            final bool active = selectedNavIndex == index;

            return Expanded(
              child: InkWell(
                onTap: () {
                  if (index != 1) {
                    AppNav.seekerTab(context, index);
                  }
                },
                child: SizedBox(
                  height: 62,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[index]['icon'] as IconData,
                        color: active ? primaryColor : mutedColor,
                        size: 21,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[index]['label'] as String,
                        style: TextStyle(
                          fontSize: 9,
                          color: active ? primaryColor : mutedColor,
                          fontWeight:
                              active ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
