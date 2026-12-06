
import 'package:flutter/material.dart';
import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';
import '../../navigation/app_layout.dart';

const Color primary = Color(0xFF3525CD);
const Color secondary = Color(0xFF006C49);
const Color pageBackground = Color(0xFFF0F4FA);
const Color textDark = Color(0xFF131B2E);
const Color textMuted = Color(0xFF646779);
const Color lightBackground = Color(0xFFF2F3FF);

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool instantMatching = true;
  bool interviewNotifications = true;
  Map<String, dynamic> profile = {};

  String get fullName => (profile['fullName'] ?? Session.name).toString();
  String get email => (profile['email'] ?? '').toString();
  String get phone => (profile['phone'] ?? '').toString();
  int get completion => (profile['completion'] as num?)?.round() ?? 0;
  String get headlineLine {
    final parts = <String>[
      (profile['headline'] ?? '').toString(),
      (profile['major'] ?? '').toString(),
    ].where((e) => e.trim().isNotEmpty).toList();
    return parts.isEmpty ? 'أكمل بياناتك لتظهر هنا' : parts.join(' • ');
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final res = await ApiService.get('/seeker/profile');
      if (!mounted) return;
      setState(() {
        profile = Map<String, dynamic>.from(res['data'] as Map);
      });
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }

  Future<void> editProfile() async {
    final name = TextEditingController(text: fullName);
    final phoneC = TextEditingController(text: phone);
    final headline = TextEditingController(text: (profile['headline'] ?? '').toString());
    final major = TextEditingController(text: (profile['major'] ?? '').toString());
    final grad = TextEditingController(text: (profile['graduationYear'] ?? '').toString());

    Widget field(TextEditingController c, String label, {TextInputType? type}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: c,
            keyboardType: type,
            decoration: InputDecoration(labelText: label, isDense: true),
          ),
        );

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تعديل البيانات الشخصية'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                field(name, 'الاسم الكامل'),
                field(phoneC, 'رقم الهاتف', type: TextInputType.phone),
                field(headline, 'المسمى الوظيفي (مثال: Frontend Developer)'),
                field(major, 'التخصص'),
                field(grad, 'سنة التخرج', type: TextInputType.number),
              ],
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

    final body = {
      'fullName': name.text.trim(),
      'phone': phoneC.text.trim(),
      'headline': headline.text.trim(),
      'major': major.text.trim(),
      'graduationYear': grad.text.trim(),
    };
    

    if (ok != true) return;
    try {
      final res = await ApiService.put('/seeker/profile', body);
      if (!mounted) return;
      setState(() {
        profile = Map<String, dynamic>.from(res['data'] as Map);
        Session.user?['fullName'] = profile['fullName'];
      });
      showMessage('تم حفظ البيانات');
    } catch (error) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(error));
    }
  }
  int selectedNavIndex = 5;

  final String profileImage =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDKf_cUJlZNubpJmgJt2dJX1BAmN5nKNwJYu66AsaU7uBePfj0Zv6t6rEZRPe9zW67iOpxTPyQrmU6X9Ss1q-sPFbgfLpg2kA-uLxTf_fCLNOnJnmcdhIX_4JZDV6fMjW1ci3K9iTlRQRD7C9KaTCCoXQer9G816dDB_1ipHNAVtNTUIX5pcUHZpEATHwIDziXw60TBDUDnSYgrOdDqHgrZnrSkH_84Oh6k2qJ0WI3PxPJU4-46DyPN8zMaayinVJj68uFZ-jr8vM5lGA';

  final String logoUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA8687pgpUjhwZaKSIrYcALZKEsq2XdNcFRB13Xlgi83hfR8zjwLJScr3aDN0Dd5XCUyK7tLqjM9pz75vUzGmaCCIpYMzNGJPuTFJ2eEkLkqRIprAR9Mam8UTROpr0ZGZXjil0QYk6PhzVJgF_AWYCQJlhBjNm4f4uylywVMgG5TZ36hNRHuOs27n-qjS28iDAUHdTLZ7dDp5ss_ocqN3FXVYjjHq8ReuQC4B1ENRoS-4_KU2g72ais';

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void openSetting(String title) {
    showMessage('صفحة $title سيتم ربطها لاحقاً');
  }

  Future<void> confirmLogout() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تسجيل الخروج'),
            content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        );
      },
    );

    if (result == true && mounted) {
      AppNav.logout(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: pageBackground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            _buildProfileHero(),
                            _buildStatistics(),
                            _buildProfessionalSection(),
                            _buildNotificationsSection(),
                            _buildSecuritySection(),
                            _buildLogoutSection(),
                          ],
                        ),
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

  // Header
  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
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
            logoUrl,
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
              color: textDark,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => AppNav.openNotifications(context),
            icon: const Icon(
              Icons.notifications_none,
              color: textMuted,
              size: 25,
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
              Icons.person,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // Profile hero
  Widget _buildProfileHero() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 9,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Image.network(
                      profileImage,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: lightBackground,
                        child: const Icon(
                          Icons.person,
                          size: 42,
                          color: primary,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -5,
                    left: -5,
                    child: Material(
                      color: primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => openSetting('تعديل الصورة الشخصية'),
                        child: const SizedBox(
                          width: 29,
                          height: 29,
                          child: Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        Icon(
                          Icons.verified,
                          color: secondary,
                          size: 20,
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    Text(
                      headlineLine,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.5,
                        color: textMuted,
                      ),
                    ),
                    SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: [
                        _ProfileBadge(
                          text: 'باحث عن عمل بنشاط',
                          active: true,
                        ),
                        if ((profile['graduationYear'] ?? '').toString().isNotEmpty)
                          _ProfileBadge(text: 'دفعة ${profile['graduationYear']}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildCompletionTracker(),
        ],
      ),
    );
  }

  Widget _buildCompletionTracker() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: lightBackground,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.data_exploration,
                color: primary,
                size: 19,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'اكتمال الملف المهني',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
              ),
              Text( '$completion%',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator( value: completion / 100,
              minHeight: 9,
              backgroundColor: Color(0xFFDAE2FD),
              valueColor: AlwaysStoppedAnimation(primary),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'تبقّى إضافة خطابات التوصية',
                  style: TextStyle(
                    fontSize: 10,
                    color: textMuted,
                  ),
                ),
              ),
              InkWell(
                onTap: () => AppNav.seekerTab(context, 4),
                child: const Row(
                  children: [
                    Text(
                      'استكمال البيانات',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                    SizedBox(width: 3),
                    Icon(
                      Icons.arrow_back,
                      size: 15,
                      color: primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Statistics
  Widget _buildStatistics() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              icon: Icons.send,
              value: '12',
              label: 'طلب مُقدّم',
              iconColor: primary,
              iconBackground: const Color(0xFFEAE7FF),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              icon: Icons.auto_awesome,
              value: '92%',
              label: 'توافق ذكي',
              iconColor: secondary,
              iconBackground: const Color(0xFFD9F8E9),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _statCard(
              icon: Icons.calendar_month,
              value: '5',
              label: 'مقابلات قادمة',
              iconColor: const Color(0xFF885500),
              iconBackground: const Color(0xFFFFE8C8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color iconColor,
    required Color iconBackground,
  }) {
    return Container(
      height: 118,
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 21),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: iconColor == primary ? textDark : iconColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              color: textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // Section heading
  Widget _sectionHeading(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 19, 4, 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: textMuted,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  // Settings group container
  Widget _settingsGroup({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 15),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFF0F1F8),
      ),
    );
  }

  // Settings row
  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    String? trailingText,
    Color iconColor = primary,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () => openSetting(title),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        child: Row(
          children: [
            Container(
              width: 41,
              height: 41,
              decoration: BoxDecoration(
                color: const Color(0xFFEAEAFF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                      ),
                      if (trailingText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9F8E9),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            trailingText,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: secondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.arrow_back_ios,
              color: textMuted,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // Professional settings
  Widget _buildProfessionalSection() {
    return Column(
      children: [
        _sectionHeading(
          'الملف المهني والشخصي',
          trailing: const Text(
            'محدّث مؤخراً',
            style: TextStyle(fontSize: 10, color: textMuted),
          ),
        ),
        _settingsGroup(
          children: [
            _settingTile(
              icon: Icons.contact_mail,
              title: 'البيانات الشخصية والاتصال',
              subtitle: [email, phone].where((e) => e.isNotEmpty).join(' • '),
              onTap: editProfile,
            ),
            _divider(),
            _settingTile(
              icon: Icons.tune,
              title: 'تفضيلات العمل والفرص',
              subtitle: 'دوام كامل • هجين • القاهرة والجيزة • 15,000 ج.م',
            ),
            _divider(),
            _settingTile(
              icon: Icons.description,
              title: 'السيرة الذاتية والمرفقات',
              subtitle: (profile['cvFileName'] ?? 'لم يتم رفع ملف بعد').toString(),
              trailingText: 'اكتمال $completion%',
              iconColor: secondary,
              onTap: () => AppNav.seekerTab(context, 4),
            ),
          ],
        ),
      ],
    );
  }

  // Notification switch row
  Widget _notificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 41,
            height: 41,
            decoration: BoxDecoration(
              color: const Color(0xFFEAEAFF),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: primary, size: 22),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: primary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD8DCE8),
          ),
        ],
      ),
    );
  }

  // AI and notification settings
  Widget _buildNotificationsSection() {
    return Column(
      children: [
        _sectionHeading(
          'الذكاء الاصطناعي والإشعارات',
          trailing: const Icon(
            Icons.smart_toy,
            color: primary,
            size: 19,
          ),
        ),
        _settingsGroup(
          children: [
            _notificationTile(
              icon: Icons.bolt,
              title: 'تنبيهات المطابقة الفورية',
              subtitle: 'إشعار فوري عند توفر وظيفة تلائم مهاراتك',
              value: instantMatching,
              onChanged: (value) {
                setState(() => instantMatching = value);
              },
            ),
            _divider(),
            _notificationTile(
              icon: Icons.notifications_active,
              title: 'إشعارات المقابلات والشركات',
              subtitle: 'تحديثات حالة الطلبات والدعوات',
              value: interviewNotifications,
              onChanged: (value) {
                setState(() => interviewNotifications = value);
              },
            ),
            _divider(),
            _settingTile(
              icon: Icons.translate,
              title: 'لغة التطبيق',
              subtitle: 'تغيير لغة العرض الرئيسية',
              trailingText: 'العربية',
            ),
          ],
        ),
      ],
    );
  }

  // Security and support
  Widget _buildSecuritySection() {
    return Column(
      children: [
        _sectionHeading(
          'الأمان والدعم',
          trailing: const Icon(
            Icons.verified_user,
            color: textMuted,
            size: 19,
          ),
        ),
        _settingsGroup(
          children: [
            _settingTile(
              icon: Icons.lock_reset,
              title: 'كلمة المرور والأمان',
              subtitle: 'التحقق بخطوتين، مفاتيح الدخول',
              iconColor: textDark,
            ),
            _divider(),
            _settingTile(
              icon: Icons.support_agent,
              title: 'مركز المساعدة والدعم الفني',
              subtitle: 'الأسئلة الشائعة والمحادثة الحية',
              iconColor: textDark,
            ),
            _divider(),
            _settingTile(
              icon: Icons.policy,
              title: 'سياسة الخصوصية والشروط',
              subtitle: 'حماية بياناتك وحقوق الاستخدام',
              iconColor: textDark,
            ),
          ],
        ),
      ],
    );
  }

  // Logout and version
  Widget _buildLogoutSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: confirmLogout,
              icon: const Icon(Icons.logout, size: 21),
              label: const Text(
                'تسجيل الخروج',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFDAD6),
                foregroundColor: const Color(0xFF93000A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 17),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.circle,
                size: 8,
                color: secondary,
              ),
              SizedBox(width: 6),
              Text(
                'HirePath v1.0.0',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'صُنع بحب لدعم مسار الشباب والخريجين الجدد 🚀',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // Bottom navigation
  Widget _buildBottomNavigation() {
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
        color: Colors.white.withOpacity(0.97),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = selectedNavIndex == index;
          final item = items[index];

          return Expanded(
            child: InkWell(
              onTap: () {
                if (index != 5) {
                  AppNav.seekerTab(context, index);
                }
              },
              child: SizedBox(
                height: 66,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      size: 21,
                      color: selected ? primary : textMuted,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['label'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                        color: selected ? primary : textMuted,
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
}

class _ProfileBadge extends StatelessWidget {
  final String text;
  final bool active;

  const _ProfileBadge({
    required this.text,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: active
            ? const Color(0xFFD9F8E9)
            : const Color(0xFFEAEAFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active) ...[
            const Icon(
              Icons.circle,
              size: 7,
              color: secondary,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: active ? secondary : textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
