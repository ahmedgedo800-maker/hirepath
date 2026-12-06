
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../navigation/app_nav.dart';
import '../../navigation/app_layout.dart';

class CompanyReviewPage extends StatefulWidget {
  const CompanyReviewPage({super.key});

  @override
  State<CompanyReviewPage> createState() => _CompanyReviewPageState();
}

class _CompanyReviewPageState extends State<CompanyReviewPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surfaceLow = Color(0xFFF2F3FF);
  static const Color surfaceContainer = Color(0xFFEAEDFF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF464555);

  bool isRefreshing = false;
  bool refreshed = false;
  Map<String, dynamic> profile = {};

  String get companyName => (profile['companyName'] ?? Session.name).toString();
  String get crNumber => _orDash(profile['commercialRegisterNumber']);
  String get workEmail => _orDash(profile['email']);
  bool get verified => profile['verificationStatus'] == 'verified';

  String _orDash(dynamic v) {
    final s = (v ?? '').toString().trim();
    return s.isEmpty ? '—' : s;
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await ApiService.get('/companies/profile');
      if (!mounted) return;
      setState(() {
        profile = Map<String, dynamic>.from(res['data'] as Map);
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage(ApiService.messageOf(error));
    }
  }

  static const String headerLogo =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDMrfM3CtPDdMB-YkIBqGPG_dxPYJo6PZizQ-6umWIYLttHlBPT8svxYyYt68kpR6hwqgQpa5WIGwOpiGoGZCNz4FQDJMTsirgY16M2ICLQh087mC7tcx9rgbYyVGySXJX7B9T2fkeh1M71T9g5dHst1A_TjFlOHQUOvPL9fDepcmYNrFIaLCW9BJYvcftm3nuEphsdUgnKf142hr7y1qllcHXjprbhZ8c_aCZMfF1D5fHbBC7jnqNx';

  static const String heroLogo =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuB5SFWPxmpksW1DL3s4gpN5H70Ce2gfxOuC_yNd6_-I2Rk8IFhNkdPv7qvyZwKIph5b_YXayD6kSti6KsAHI0dJZ98dRd36MGrDAEk7j5dyDO8Ekd7jd6Z-ue2k8CV83D0kwc5ud672KLBUFHo95MBkJYLAYJkPS5zE6P37NkXwbLhuCGb9hnYiCgae-QqzV16Kz7-sm18zzRSTYdyfmw4t5UsB8klgxvD8_lJWHRdhQ5bipBI27nzs';

  Future<void> _refreshStatus() async {
    if (isRefreshing) return;

    setState(() {
      isRefreshing = true;
      refreshed = false;
    });

    try {
      final res = await ApiService.get('/companies/review-status');
      final status = (res['data']?['status'] ?? 'pending').toString();

      if (!mounted) return;

      if (status == 'verified') {
        AppNav.toCompanyHome(context);
        return;
      }

      setState(() {
        isRefreshing = false;
        refreshed = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isRefreshing = false;
      });
      _showMessage(ApiService.messageOf(error));
      return;
    }

    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    setState(() {
      refreshed = false;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _logo(String url, {double size = 40}) {
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.business,
        size: size,
        color: primary,
      ),
    );
  }

  Widget _sectionIcon(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: surfaceContainer,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Icon(icon, color: primary, size: 19),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        _sectionIcon(icon),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
      child: child,
    );
  }

  Widget _timelineStep({
    required IconData icon,
    required Color circleColor,
    required String title,
    required String status,
    required String description,
    Color? statusColor,
    bool highlighted = false,
    bool faded = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 17),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Opacity(
            opacity: faded ? 0.65 : 1,
            child: Container(
              padding: highlighted
                  ? const EdgeInsets.all(10)
                  : EdgeInsets.zero,
              decoration: highlighted
                  ? BoxDecoration(
                      color: surfaceLow,
                      borderRadius: BorderRadius.circular(10),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 5,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: highlighted ? primary : textColor,
                        ),
                      ),
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor ?? muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.7,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value,
      {bool leftToRight = false, Color? valueColor}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: surfaceLow,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: muted),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Directionality(
              textDirection:
                  leftToRight ? TextDirection.ltr : TextDirection.rtl,
              child: Text(
                value,
                textAlign: leftToRight ? TextAlign.left : TextAlign.right,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: valueColor ?? textColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton({
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: primary, size: 20),
        label: Text(
          title,
          style: const TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide.none,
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
        body: SafeArea(
          child: Column(
            children: [
              Container(
                height: 64,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.indigo.shade50,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _logo(headerLogo, size: 38),
                    const SizedBox(width: 10),
                    const Text(
                      'HirePath',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxWidth =
                        kAppMaxWidth;

                    return Center(
                      child: SizedBox(
                        width: maxWidth,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
                          child: Column(
                            children: [
                              // Hero Card
                              _card(
                                child: Column(
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 88,
                                          height: 88,
                                          padding: const EdgeInsets.all(9),
                                          child: _logo(heroLogo, size: 70),
                                        ),
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            width: 29,
                                            height: 29,
                                            decoration: const BoxDecoration(
                                              color: primaryContainer,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.hourglass_top,
                                              color: Colors.white,
                                              size: 17,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'بيانات شركتكم قيد المراجعة',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'شكراً لانضمامكم إلى منصة HirePath. يقوم فريق الامتثال وموثوقية الشركاء حالياً بالتحقق من السجل التجاري والبيانات المؤسسية لضمان بيئة آمنة وموثوقة لطلابنا وخريجينا.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.9,
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(height: 17),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: surfaceLow,
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.schedule,
                                            color: primary,
                                            size: 19,
                                          ),
                                          SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              'الوقت المتوقع للرد: 24 - 48 ساعة عمل',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: muted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 15),

                              // Timeline
                              _card(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _sectionTitle(
                                            'مراحل التدقيق والتحقق',
                                            Icons.verified_outlined,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: surfaceContainer,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: const Text(
                                            'مرحلة 2 من 4',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: muted,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 25),
                                    _timelineStep(
                                      icon: Icons.check,
                                      circleColor: secondary,
                                      title: 'تم استلام الطلب وإنشاء الحساب',
                                      status: 'مكتمل',
                                      statusColor: secondary,
                                      description:
                                          'تم تسجيل المنشأة بنجاح ورفع كافة المرفقات الأولية',
                                    ),
                                    const SizedBox(height: 23),
                                    _timelineStep(
                                      icon: Icons.sync,
                                      circleColor: primary,
                                      title:
                                          'مراجعة السجل التجاري والبيانات الضريبية',
                                      status: 'قيد الفحص الآن',
                                      statusColor: primary,
                                      description:
                                          'يجري مطابقة السجل مع الهيئة الحكومية المختصة',
                                      highlighted: true,
                                    ),
                                    const SizedBox(height: 23),
                                    _timelineStep(
                                      icon: Icons.domain_verification,
                                      circleColor: const Color(0xFFDAE2FD),
                                      title:
                                          'التواصل والتحقق من الهوية المؤسسية',
                                      status: 'في الانتظار',
                                      description:
                                          'مكالمة هاتفية قصيرة أو رابط تحقق بريدي لمسؤول التوظيف',
                                      faded: true,
                                    ),
                                    const SizedBox(height: 23),
                                    _timelineStep(
                                      icon: Icons.rocket_launch,
                                      circleColor: const Color(0xFFDAE2FD),
                                      title: 'تفعيل الحساب وإطلاق الشواغر',
                                      status: 'في الانتظار',
                                      description:
                                          'نشر الفرص التدريبية والوظيفية والوصول لملفات الكفاءات',
                                      faded: true,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 15),

                              // Company Details
                              _card(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _sectionTitle(
                                            'ملخص بيانات المنشأة المقدمة',
                                            Icons.badge_outlined,
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: () => AppNav.companyTab(context, 4),
                                          icon: const Icon(
                                            Icons.edit,
                                            size: 16,
                                          ),
                                          label: const Text('تعديل'),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 15),
                                    _detailRow(
                                      'اسم الشركة',
                                      companyName,
                                    ),
                                    _detailRow(
                                      'رقم السجل التجاري', crNumber,
                                      leftToRight: true,
                                    ),
                                    _detailRow(
                                      'البريد الإلكتروني للعمل',
                                      workEmail,
                                      leftToRight: true,
                                    ),
                                    _detailRow(
                                      'حالة الطلب', verified ? 'تم التوثيق والاعتماد' : 'قيد المراجعة',
                                      valueColor: secondary,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 15),

                              // Notification
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(17),
                                decoration: BoxDecoration(
                                  color: surfaceContainer,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.notifications_active_outlined,
                                      color: primary,
                                      size: 23,
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'إشعار فوري عند التفعيل',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: textColor,
                                            ),
                                          ),
                                          SizedBox(height: 5),
                                          Text(
                                            'سنقوم بإرسال إشعار لحظي وبريد إلكتروني فور اعتماد الحساب وتفعيله رسمياً، ويمكنكم تعديل بياناتكم ومراجعة الشواغر المجهزة في أي وقت.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              height: 1.8,
                                              color: muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 22),

                              // Actions
                              _primaryButton(
                                title: isRefreshing
                                    ? 'جاري التحقق من أحدث حالة...'
                                    : refreshed
                                        ? 'تم التحديث (الطلب لا يزال قيد التدقيق)'
                                        : 'تحديث حالة الطلب',
                                icon: isRefreshing
                                    ? Icons.sync
                                    : Icons.refresh,
                                onPressed: _refreshStatus,
                              ),
                              const SizedBox(height: 10),
                              _secondaryButton(
                                title: 'الدخول إلى لوحة التحكم',
                                icon: Icons.dashboard_outlined,
                                onPressed: () => AppNav.toCompanyHome(context),
                              ),
                              const SizedBox(height: 10),
                              _secondaryButton(
                                title: 'تواصل مع فريق الاعتماد والدعم',
                                icon: Icons.headset_mic_outlined,
                                onPressed: () => _showMessage(
                                  'للدعم راسلنا على support@hirepath.com',
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextButton.icon(
                                onPressed: () => AppNav.logout(context),
                                icon: const Icon(
                                  Icons.logout,
                                  size: 18,
                                  color: muted,
                                ),
                                label: const Text(
                                  'تسجيل الخروج والعودة لاحقاً',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
