
import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import 'candidates.dart' as cand_page;
import 'company_review.dart' as review_page;
import '../../navigation/app_logo.dart';

class CompanyProfilePage extends StatefulWidget {
  const CompanyProfilePage({super.key});

  @override
  State<CompanyProfilePage> createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends State<CompanyProfilePage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color secondary = Color(0xFF006C49);
  static const Color surface = Color(0xFFFAF8FF);
  static const Color lightSurface = Color(0xFFF2F3FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color mutedColor = Color(0xFF646477);

  int selectedNav = 4;
  Map<String, dynamic> profile = {};
  List<Map<String, dynamic>> companyJobs = [];

  String get companyName => (profile['companyName'] ?? Session.name).toString();
  String get about => (profile['about'] ?? '').toString();
  bool get verified => profile['verificationStatus'] == 'verified';
  String get initials {
    final latin = companyName.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (latin.length >= 2) return latin.substring(0, 2).toUpperCase();
    return companyName.isEmpty ? '؟' : companyName.substring(0, 1);
  }

  String orDash(dynamic v) {
    final s = (v ?? '').toString().trim();
    return s.isEmpty ? '—' : s;
  }

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  Future<void> loadAll() async {
    try {
      final p = await ApiService.get('/companies/profile');
      final j = await ApiService.get('/companies/jobs');
      if (!mounted) return;
      setState(() {
        profile = Map<String, dynamic>.from(p['data'] as Map);
        companyJobs = (j['data'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      });
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> editProfile() async {
    final fields = <String, TextEditingController>{
      'companyName': TextEditingController(text: companyName),
      'industry': TextEditingController(text: (profile['industry'] ?? '').toString()),
      'address': TextEditingController(text: (profile['address'] ?? '').toString()),
      'phone': TextEditingController(text: (profile['phone'] ?? '').toString()),
      'website': TextEditingController(text: (profile['website'] ?? '').toString()),
      'about': TextEditingController(text: about),
    };
    const labels = {
      'companyName': 'اسم الشركة',
      'industry': 'المجال',
      'address': 'العنوان',
      'phone': 'رقم الهاتف',
      'website': 'الموقع الإلكتروني',
      'about': 'نبذة عن الشركة',
    };

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تعديل الملف التعريفي'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: fields.entries
                  .map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextField(
                          controller: e.value,
                          maxLines: e.key == 'about' ? 4 : 1,
                          decoration: InputDecoration(labelText: labels[e.key], isDense: true),
                        ),
                      ))
                  .toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    final body = fields.map((k, v) => MapEntry(k, v.text.trim()));
    
    if (ok != true) return;
    try {
      final res = await ApiService.put('/companies/profile', body);
      if (!mounted) return;
      setState(() {
        profile = Map<String, dynamic>.from(res['data'] as Map);
        Session.user?['companyName'] = profile['companyName'];
      });
      showMessage('تم حفظ بيانات الشركة');
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF283044),
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: surface,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildCompanyHero(),
                      const SizedBox(height: 14),
                      _buildOverview(),
                      const SizedBox(height: 20),
                      _buildStatistics(),
                      const SizedBox(height: 20),
                      _buildJobs(),
                      const SizedBox(height: 20),
                      _buildSettings(),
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

  // Header
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFEEEEF4)),
        ),
      ),
      child: Row(
        children: [
          const AppLogo(),
          const Spacer(),
          IconButton(
            onPressed: () => AppNav.openNotifications(context),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: mutedColor,
              size: 25,
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            onTap: () => showMessage('الملف الشخصي للمستخدم'),
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Company Hero
  Widget _buildCompanyHero() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 128,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  primary,
                  Color(0xFF4F46E5),
                  Color(0xFF625BEA),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.94),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified,
                          color: secondary,
                          size: 17,
                        ),
                        SizedBox(width: 5),
                        Text(
                          verified ? 'موثقة ومعتمدة من HirePath' : 'قيد المراجعة من HirePath',
                          style: TextStyle(
                            color: secondary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 20,
                  top: 25,
                  child: Icon(
                    Icons.grid_4x4_rounded,
                    color: Colors.white.withOpacity(0.10),
                    size: 90,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Transform.translate(
                  offset: const Offset(0, -38),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 9,
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: TextStyle(
                                fontSize: 29,
                                fontWeight: FontWeight.w900,
                                color: primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: _statusPill(),
                      ),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        companyName,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'سجل تجاري: ${orDash(profile['commercialRegisterNumber'])}',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        about.isEmpty ? 'لم تضف الشركة نبذة تعريفية بعد. اضغط تعديل الملف التعريفي لإضافتها.' : about,
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 12,
                          height: 1.8,
                        ),
                      ),
                      const SizedBox(height: 13),
                      Wrap(
                        spacing: 7,
                        runSpacing: 8,
                        children: [
                          _metaTag(Icons.account_balance, orDash(profile['industry'])),
                          _metaTag(Icons.location_on, orDash(profile['address'])),
                          if ((profile['website'] ?? '').toString().isNotEmpty)
                            _metaTag(Icons.public, profile['website'].toString()),
                        ],
                      ),
                      const SizedBox(height: 19),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: editProfile,
                              icon: const Icon(Icons.edit_note, size: 19),
                              label: const Text(
                                'تعديل الملف التعريفي',
                                style: TextStyle(fontSize: 11),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                  horizontal: 5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const review_page.CompanyReviewPage()),
                              ),
                              icon: const Icon(
                                Icons.visibility_outlined,
                                size: 18,
                              ),
                              label: Text(
                                'حالة المراجعة',
                                style: TextStyle(fontSize: 11),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFF2F3FF),
                                foregroundColor: textColor,
                                side: BorderSide.none,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                  horizontal: 5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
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
          ),
        ],
      ),
    );
  }

  Widget _statusPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: secondary.withOpacity(0.09),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: secondary, size: 8),
          SizedBox(width: 5),
          Text(
            'توظيف نشط',
            style: TextStyle(
              color: secondary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFEAEDFF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Overview
  Widget _buildOverview() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(Icons.corporate_fare, primary),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'نبذة عن الشركة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              _smallBadge(verified ? 'موثق ومعتمد' : 'قيد المراجعة', primary),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            about.isEmpty ? 'لم تضف الشركة نبذة تعريفية بعد. اضغط تعديل الملف التعريفي لإضافتها.' : about,
            style: TextStyle(
              color: mutedColor,
              fontSize: 12,
              height: 1.9,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFEDEDF5)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 15,
            runSpacing: 12,
            children: [
              _contactItem(Icons.call, orDash(profile['phone'])),
              _contactItem(Icons.mail_outline, orDash(profile['email'])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactItem(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: primary, size: 17),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  // Statistics
  Widget _buildStatistics() {
    final stats = profile['stats'] is Map
        ? Map<String, dynamic>.from(profile['stats'] as Map)
        : <String, dynamic>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          Icons.analytics_outlined,
          'إحصائيات التوظيف في HirePath',
          trailing: 'الآن',
        ),
        const SizedBox(height: 11),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            _statCard(
              Icons.person_search,
              '${stats['applicants'] ?? 0}',
              'إجمالي المتقدمين',
              primary,
              trailing: Icons.trending_up,
            ),
            _statCard(
              Icons.work_outline,
              '${stats['activeJobs'] ?? 0}',
              'وظيفة نشطة',
              secondary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard(
    IconData icon,
    String number,
    String label,
    Color color, {
    IconData? trailing,
    String? badge,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _iconBox(icon, color),
              const Spacer(),
              if (trailing != null)
                Icon(trailing, color: secondary, size: 17),
              if (badge != null)
                _smallBadge(badge, secondary),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: mutedColor,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }









  // Job Openings
  Widget _buildJobs() {
    final shown = companyJobs.where((j) => j['status'] == 'active').take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          Icons.work_outline,
          'الوظائف الشاغرة الحالية',
          trailing: '${companyJobs.where((j) => j['status'] == 'active').length} وظائف متاحة',
          trailingColor: secondary,
        ),
        const SizedBox(height: 11),
        if (shown.isEmpty)
          _sectionCard(
            child: const Center(
              child: Text('لا توجد وظائف نشطة حالياً', style: TextStyle(color: mutedColor)),
            ),
          ),
        for (final j in shown) ...[
          _jobCard(
            title: j['title'].toString(),
            level: (j['type'] ?? '').toString(),
            location: (j['location'] ?? '').toString(),
            applicants: '${j['applicants']} متقدم حتى الآن',
            count: (j['applicants'] as num).toInt(),
            onReview: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => cand_page.CompanyCandidatesPage(initialJobId: j['id'] as int?),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 1),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => AppNav.companyTab(context, 1),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text(
              'إدارة كافة الوظائف',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAEDFF),
              foregroundColor: primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _jobCard({
    required String title,
    required String level,
    required String location,
    required String applicants,
    required int count,
    required VoidCallback onReview,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _smallBadge(level, primary),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => showMessage('تم نسخ رابط التقديم'),
                constraints: const BoxConstraints(
                  minWidth: 30,
                  minHeight: 30,
                ),
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.share_outlined,
                  color: mutedColor,
                  size: 19,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            location,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _applicantAvatars(count),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  applicants,
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 10,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.arrow_back, size: 14),
                label: const Text(
                  'مراجعة',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: primary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _applicantAvatars(int count) {
    return SizedBox(
      width: 72,
      height: 27,
      child: Stack(
        children: [
          _avatar('A', 0, const Color(0xFFE2DFFF)),
          _avatar('M', 17, const Color(0xFF6FFBBE)),
          Positioned(
            right: 34,
            child: Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                color: const Color(0xFFEAEDFF),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Center(
                child: Text(
                  '+${count - 2}',
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(String letter, double right, Color color) {
    return Positioned(
      right: right,
      child: Container(
        width: 27,
        height: 27,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Center(
          child: Text(
            letter,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
        ),
      ),
    );
  }

  // Account Settings
  Widget _buildSettings() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(Icons.admin_panel_settings_outlined, primary),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'إعدادات وإدارة حساب الشركة',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _settingItem(
            Icons.badge_outlined,
            'فريق التوظيف والصلاحيات',
            'إدارة صلاحيات الفريق (قريباً)',
            () => showMessage('فتح إدارة فريق التوظيف والصلاحيات'),
          ),
          _settingItem(
            Icons.notifications_active_outlined,
            'إشعارات المطابقة والتقديم الفوري',
            'قريباً',
            () => showMessage('فتح تفضيلات الإشعارات والمطابقة الفورية'),
            subtitleColor: secondary,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF6FFBBE).withOpacity(0.25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row( children: [ Icon( Icons.task_alt,
                  color: secondary,
                  size: 25,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'السجل التجاري والبيانات الضريبية',
                        style: TextStyle(
                          color: Color(0xFF002113),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'رقم السجل: ${orDash(profile['commercialRegisterNumber'])}',
                        style: TextStyle(
                          color: secondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.lock_outline, color: secondary, size: 19),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => AppNav.logout(context),
              icon: const Icon(Icons.switch_account, size: 18),
              label: const Text(
                'التبديل لحساب باحث عن عمل',
                style: TextStyle(fontSize: 11),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFEAEDFF),
                foregroundColor: mutedColor,
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => AppNav.logout(context),
              icon: const Icon(Icons.logout, size: 18),
              label: const Text(
                'تسجيل الخروج من المنشأة',
                style: TextStyle(fontSize: 11),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFBA1A1A),
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    Color subtitleColor = mutedColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
        child: Row(
          children: [
            _iconBox(icon, mutedColor),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left,
              color: Color(0xFFC7C4D8),
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Navigation
  Widget _buildBottomNavigation() {
    final items = [
      _NavItem(Icons.dashboard_outlined, 'لوحة التحكم'),
      _NavItem(Icons.business_center_outlined, 'الوظائف'),
      _NavItem(Icons.groups_outlined, 'المرشحين'),
      _NavItem(Icons.video_call_outlined, 'المقابلات'),
      _NavItem(Icons.domain_outlined, 'ملف الشركة'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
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
            children: List.generate(items.length, (index) {
              final item = items[index];
              final active = selectedNav == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (index != 4) {
                      AppNav.companyTab(context, index);
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        size: 23,
                        color: active ? primary : mutedColor,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight:
                              active ? FontWeight.bold : FontWeight.normal,
                          color: active ? primary : mutedColor,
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

  // Reusable Widgets
  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 9,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(
    IconData icon,
    String title, {
    String? trailing,
    Color trailingColor = mutedColor,
  }) {
    return Row(
      children: [
        Icon(icon, color: primary, size: 21),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: TextStyle(
              color: trailingColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _smallBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem(this.icon, this.label);
}
