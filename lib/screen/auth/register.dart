
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/api_service.dart';
import '../../navigation/app_nav.dart';
import '../../navigation/app_layout.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _majorController = TextEditingController();
  final _graduationController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isStudent = true;
  bool _obscurePassword = true;
  bool _agreeTerms = false;
  bool _hasExperience = true;
  bool _isLoading = false;

  String _country = 'EG';
  String? _education;
  String _passwordStrength = '';
  int _passwordScore = 0;

  String? _certificateName;

  final List<ExperienceData> _experiences = [
    ExperienceData(),
  ];

  static const Color primary = Color(0xFF4F46E5);
  static const Color background = Color(0xFFF2F8FD);
  static const Color darkText = Color(0xFF0F172A);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _majorController.dispose();
    _graduationController.dispose();
    _passwordController.dispose();

    for (final experience in _experiences) {
      experience.dispose();
    }

    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickCertificate() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (!mounted || result == null || result.files.isEmpty) {
        return;
      }

      final file = result.files.first;

      if (file.size > 10 * 1024 * 1024) {
        _showMessage('حجم الملف يجب ألا يتجاوز 10MB');
        return;
      }

      setState(() {
        _certificateName = file.name;
      });

      _showMessage('تم اختيار الشهادة بنجاح');
    } catch (e) {
      if (!mounted) return;
      _showMessage('تعذر اختيار الملف');
    }
  }

  void _checkPasswordStrength(String value) {
    int score = 0;

    if (value.isEmpty) {
      setState(() {
        _passwordScore = 0;
        _passwordStrength = '';
      });
      return;
    }

    if (value.length >= 6) score++;

    if (value.length >= 8 && RegExp(r'[0-9]').hasMatch(value)) {
      score++;
    }

    if (RegExp(r'[A-Z]').hasMatch(value) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      score++;
    }

    if (value.length >= 10 &&
        RegExp(r'[^A-Za-z0-9]').hasMatch(value) &&
        RegExp(r'[0-9]').hasMatch(value)) {
      score++;
    }

    setState(() {
      _passwordScore = score;

      if (score <= 1) {
        _passwordStrength = 'ضعيفة';
      } else if (score == 2) {
        _passwordStrength = 'متوسطة';
      } else if (score == 3) {
        _passwordStrength = 'جيدة';
      } else {
        _passwordStrength = 'قوية جداً';
      }
    });
  }

  Color get _strengthColor {
    if (_passwordScore <= 1) return Colors.red;
    if (_passwordScore == 2) return Colors.orange;
    return Colors.green;
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeTerms) {
      _showMessage('يجب الموافقة على شروط الاستخدام وسياسة الخصوصية');
      return;
    }

    if (_hasExperience) {
      for (final experience in _experiences) {
        if (experience.jobTitle.text.trim().isEmpty) {
          _showMessage('أدخل المسمى الوظيفي أو اختر بدون خبرة');
          return;
        }
      }
    }

    setState(() => _isLoading = true);

    try {
      final data = await ApiService.post('/auth/register', {
        'fullName': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'password': _passwordController.text,
        'isStudent': _isStudent,
        'major': _majorController.text.trim(),
        'graduationYear': _graduationController.text.trim(),
      });
      Session.save(data);

      if (!mounted) return;
      _showMessage('تم إنشاء حسابك بنجاح');
      AppNav.toSeekerHome(context);
    } catch (error) {
      _showMessage(ApiService.messageOf(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          const SizedBox(height: 22),
                          _buildWelcome(),
                          const SizedBox(height: 20),
                          _buildFormCard(),
                          const SizedBox(height: 12),
                          _buildLoginFooter(),
                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE0E7FF)),
        ),
      ),
      child: Row(
        children: [
          _logo(34),
          const SizedBox(width: 10),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _logo(double size) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.network(
        'https://lh3.googleusercontent.com/aida-public/AB6AXuA8687pgpUjhwZaKSIrYcALZKEsq2XdNcFRB13Xlgi83hfR8zjwLJScr3aDN0Dd5XCUyK7tLqjM9pz75vUzGmaCCIpYMzNGJPuTFJ2eEkLkqRIprAR9Mam8UTROpr0ZGZXjil0QYk6PhzVJgF_AWYCQJlhBjNm4f4uylywVMgG5TZ36hNRHuOs27n-qjS28iDAUHdTLZ7dDp5ss_ocqN3FXVYjjHq8ReuQC4B1ENRoS-4_KU2g72ais',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.work_outline,
          color: primary,
          size: 30,
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            _logo(80),
            Positioned(
              bottom: -3,
              left: -5,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.verified,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'إنشاء حساب جديد',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: darkText,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'ابدأ مستقبلك المهني معنا واكتشف فرصك المناسبة',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildUserId(),
            const SizedBox(height: 17),
            _buildRoleSelector(),
            const SizedBox(height: 17),

            _fieldLabel('الاسم الكامل', 'FullName'),
            _textField(
              controller: _nameController,
              hint: 'أدخل اسمك الكامل',
              icon: Icons.person_outline,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'أدخل الاسم الكامل' : null,
            ),

            _fieldLabel('البريد الإلكتروني', 'Email'),
            _textField(
              controller: _emailController,
              hint: 'name@example.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'أدخل البريد الإلكتروني';
                }
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(v.trim())) {
                  return 'البريد الإلكتروني غير صحيح';
                }
                return null;
              },
            ),

            _fieldLabel('رقم الهاتف', 'Phone'),
            _textField(
              controller: _phoneController,
              hint: '+20 10 1234 5678',
              icon: Icons.call_outlined,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'أدخل رقم الهاتف' : null,
            ),

            _fieldLabel('الدولة', 'Country'),
            _dropdownField<String>(
              value: _country,
              icon: Icons.public,
              items: const [
                DropdownMenuItem(value: 'EG', child: Text('مصر (Egypt)')),
                DropdownMenuItem(value: 'SA', child: Text('السعودية (KSA)')),
                DropdownMenuItem(value: 'AE', child: Text('الإمارات (UAE)')),
                DropdownMenuItem(value: 'KW', child: Text('الكويت (Kuwait)')),
                DropdownMenuItem(value: 'JO', child: Text('الأردن (Jordan)')),
                DropdownMenuItem(value: 'OTHER', child: Text('أخرى (Other)')),
              ],
              onChanged: (v) => setState(() => _country = v!),
            ),

            _fieldLabel('المستوى التعليمي', 'Education Level'),
            _dropdownField<String>(
              value: _education,
              hint: 'اختر المؤهل أو المستوى الدراسي',
              icon: Icons.school_outlined,
              items: const [
                DropdownMenuItem(
                  value: 'bachelor',
                  child: Text('بكالوريوس / ليسانس (Bachelor)'),
                ),
                DropdownMenuItem(
                  value: 'master',
                  child: Text('ماجستير (Master Degree)'),
                ),
                DropdownMenuItem(
                  value: 'diploma',
                  child: Text('دبلوم عالي / فني (Higher Diploma)'),
                ),
                DropdownMenuItem(
                  value: 'student',
                  child: Text('طالب جامعي حالي (Undergraduate)'),
                ),
                DropdownMenuItem(
                  value: 'doctorate',
                  child: Text('دكتوراه (PhD / Doctorate)'),
                ),
              ],
              onChanged: (v) => setState(() => _education = v),
              validator: (v) => v == null ? 'اختر المستوى التعليمي' : null,
            ),

            _fieldLabel('التخصص الأكاديمي', 'Major / Field'),
            _textField(
              controller: _majorController,
              hint: 'مثال: علوم الحاسب، هندسة البرمجيات...',
              icon: Icons.history_edu,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'أدخل التخصص الأكاديمي' : null,
            ),

            _fieldLabel('تاريخ التخرج / المتوقع', 'Graduation Date'),
            _textField(
              controller: _graduationController,
              hint: 'مثال: يونيو 2024',
              icon: Icons.calendar_month,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'أدخل تاريخ التخرج' : null,
            ),

            const SizedBox(height: 16),
            _buildCertificate(),

            const SizedBox(height: 18),
            _buildExperienceSection(),

            const SizedBox(height: 18),
            _buildPasswordSection(),

            const SizedBox(height: 17),
            _buildTerms(),

            const SizedBox(height: 20),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserId() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        border: Border.all(color: const Color(0xFFC7D2FE)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const Icon(Icons.badge_outlined, color: primary, size: 19),
          const SizedBox(width: 7),
          const Expanded(
            child: Text(
              'معرف المستخدم (User_ID PK)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '#USR-1050 تلقائي',
              style: TextStyle(
                color: primary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'نوع الحساب:',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              _roleButton(
                title: 'طالب / خريج',
                icon: Icons.school_outlined,
                selected: _isStudent,
                onTap: () => setState(() => _isStudent = true),
              ),
              _roleButton(
                title: 'شركة / جهة عمل',
                icon: Icons.domain,
                selected: !_isStudent,
                onTap: () => setState(() => _isStudent = false),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _roleButton({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? Border.all(color: const Color(0xFFC7D2FE))
                : null,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 5,
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? primary : const Color(0xFF64748B),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? primary : const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String arabic, String english) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 7),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$arabic ',
              style: const TextStyle(
                color: Color(0xFF334155),
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: '($english)',
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextDirection? textDirection,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: textDirection,
      textAlign: TextAlign.right,
      validator: validator,
      style: const TextStyle(fontSize: 13),
      decoration: _decoration(hint, icon),
    );
  }

  InputDecoration _decoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Color(0xFF94A3B8),
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF94A3B8),
        size: 19,
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _dropdownField<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required IconData icon,
    required ValueChanged<T?> onChanged,
    String? hint,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: _decoration(hint ?? '', icon),
      hint: hint == null
          ? null
          : Text(
              hint,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
              ),
            ),
      items: items,
      onChanged: onChanged,
      validator: validator,
      style: const TextStyle(
        fontSize: 12,
        color: darkText,
      ),
    );
  }

  Widget _buildCertificate() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'شهادة التخرج أو إفادة النجاح (Certificate)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'اختياري',
                style: TextStyle(fontSize: 10, color: primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        InkWell(
          onTap: _pickCertificate,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              border: Border.all(
                color: const Color(0xFFCBD5E1),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFC7D2FE)),
                  ),
                  child: const Icon(
                    Icons.cloud_upload_outlined,
                    color: primary,
                    size: 23,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  _certificateName ?? 'اضغط هنا لاختيار الملف',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'PDF, JPG, PNG - الحد الأقصى 10MB',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExperienceSection() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.work_outline, color: primary, size: 19),
              SizedBox(width: 7),
              Text(
                'الخبرات العملية (Work Experience)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _experienceChoice(
                title: 'بدون خبرة',
                selected: !_hasExperience,
                onTap: () => setState(() => _hasExperience = false),
              ),
              const SizedBox(width: 7),
              _experienceChoice(
                title: 'لدي خبرات عملية',
                selected: _hasExperience,
                onTap: () => setState(() => _hasExperience = true),
              ),
            ],
          ),
          if (_hasExperience) ...[
            const SizedBox(height: 14),
            ...List.generate(
              _experiences.length,
              (index) => _buildExperienceFields(index),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _experiences.add(ExperienceData());
                });
              },
              icon: const Icon(Icons.add_circle_outline, size: 17),
              label: const Text(
                'إضافة خبرة عملية أخرى',
                style: TextStyle(fontSize: 12),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: const BorderSide(
                  color: Color(0xFFC7D2FE),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _experienceChoice({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            color: selected ? Colors.white : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? const Color(0xFFC7D2FE)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected ? primary : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExperienceFields(int index) {
    final experience = _experiences[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_experiences.length > 1)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    final removedExperience =
                        _experiences.removeAt(index);
                    removedExperience.dispose();
                  });
                },
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 20,
                ),
              ),
            ),
          _smallLabel('المسمى الوظيفي (Job Title)'),
          _smallField(
            controller: experience.jobTitle,
            hint: 'مثال: مطور واجهات أمامية',
            icon: Icons.business_center_outlined,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _smallLabel('جهة العمل (Company)'),
                    _smallField(
                      controller: experience.company,
                      hint: 'اسم الشركة',
                      icon: Icons.apartment,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _smallLabel('سنوات الخبرة'),
                    DropdownButtonFormField<String>(
                      value: experience.years,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'less_1',
                          child: Text('أقل من سنة'),
                        ),
                        DropdownMenuItem(
                          value: '1_3',
                          child: Text('1 - 3 سنوات'),
                        ),
                        DropdownMenuItem(
                          value: '3_5',
                          child: Text('3 - 5 سنوات'),
                        ),
                        DropdownMenuItem(
                          value: 'more_5',
                          child: Text('أكثر من 5'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => experience.years = v);
                        }
                      },
                      style: const TextStyle(
                        fontSize: 10,
                        color: darkText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _smallLabel('نبذة عن المهام أو المهارات'),
          TextFormField(
            controller: experience.responsibilities,
            maxLines: 2,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11),
            decoration: InputDecoration(
              hintText: 'أبرز المهام والأدوات والتقنيات المستخدمة...',
              hintStyle: const TextStyle(fontSize: 10),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF475569),
        ),
      ),
    );
  }

  Widget _smallField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.right,
      style: const TextStyle(fontSize: 11),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 10),
        prefixIcon: Icon(icon, size: 17),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 9,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
    );
  }

  Widget _buildPasswordSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'كلمة المرور (Password)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              _passwordStrength,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _strengthColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          textAlign: TextAlign.right,
          onChanged: _checkPasswordStrength,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'أدخل كلمة المرور';
            }
            if (value.length < 6) {
              return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
            }
            return null;
          },
          decoration: _decoration(
            '••••••••',
            Icons.lock_outline,
          ).copyWith(
            prefixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: const Color(0xFF94A3B8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Row(
          children: List.generate(4, (index) {
            return Expanded(
              child: Container(
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: index < _passwordScore
                      ? _strengthColor
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTerms() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _agreeTerms,
          activeColor: primary,
          onChanged: (value) {
            setState(() => _agreeTerms = value ?? false);
          },
        ),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 11),
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
                children: [
                  TextSpan(text: 'أوافق على '),
                  TextSpan(
                    text: 'شروط الاستخدام',
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: ' و '),
                  TextSpan(
                    text: 'سياسة الخصوصية',
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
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

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: primary,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.arrow_forward, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'إنشاء حساب',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildLoginFooter() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'لديك حساب بالفعل؟',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
          ),
        ),
        TextButton(
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
          child: const Text(
            'تسجيل الدخول',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
        ),
      ],
    );
  }
}

class ExperienceData {
  final TextEditingController jobTitle = TextEditingController();
  final TextEditingController company = TextEditingController();
  final TextEditingController responsibilities = TextEditingController();

  String years = '1_3';

  void dispose() {
    jobTitle.dispose();
    company.dispose();
    responsibilities.dispose();
  }
}
