

import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../company/company_review.dart' as review_page;
import '../../navigation/app_layout.dart';

class CompanyRegisterPage extends StatefulWidget {
  const CompanyRegisterPage({super.key});

  @override
  State<CompanyRegisterPage> createState() => _CompanyRegisterPageState();
}

class _CompanyRegisterPageState extends State<CompanyRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _companyNameController = TextEditingController();
  final _registerController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _techCenterController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryDark = Color(0xFF4338CA);
  static const Color background = Color(0xFFF2F8FD);

  static const String headerLogo =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAz8HcGdGCZA0SUaz0G6luadPv4GDYB-SAvwuWOSpciIpxkWcwyzErAzOjo3GqmYnd2fTGKE1tzPgm91MVVlo4pURLGXPVBCuknnoj5WnRoxOiqMgBj58yOwn1rVP-eq2nlWQPGLVSytUBXvOzDHYbfivuQWLnjZr8oBeTLO-e7jojO26DF3m1trMBEqQi6-3h6TjOBxBL6O-wRwjywlJ2lK6MwoGIMgaqu9RlgpjZfxl1UA9fN66wZ';

  static const String heroLogo =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBvw2St3XB62mHWyXWctwUP3e0LElVWQxuU8T_1a8P4ACPXUZfjKImhdf5ycKcO6udGAmYiR7L5eozxFPY8LmsKJRPqtyqNQPJKWS_1wZ33sxEAGZCRwSZqFnK2-m8AayfP7a9OGLKM-d43yT8J0G_R54Q-W0HJtV6gawL1elxLpyNjdMju2C6u4vl0OxN536vTk0TJi7y1gSIVOH34foC9fw9fJl8o-CsxW8nMZAGhMMAPdg5PqUGs';

  bool _isCompany = true;
  bool _obscurePassword = true;
  bool _agreeTerms = true;
  bool _isLoading = false;
  bool _registered = false;

  String? _industry;
  int _passwordScore = 0;

  final List<Map<String, dynamic>> _industries = [
    {'value': 'it', 'label': 'تقنية المعلومات والبرمجيات'},
    {'value': 'fintech', 'label': 'التقنية المالية والخدمات المصرفية'},
    {'value': 'engineering', 'label': 'الهندسة والمقاولات والصناعة'},
    {'value': 'marketing', 'label': 'التسويق والدعاية والإعلام الرقمي'},
    {'value': 'ecommerce', 'label': 'التجارة الإلكترونية واللوجستيات'},
    {'value': 'health', 'label': 'الرعاية الصحية والأدوية'},
    {'value': 'education', 'label': 'التعليم والتدريب'},
    {'value': 'other', 'label': 'مجالات أخرى'},
  ];

  @override
  void dispose() {
    _companyNameController.dispose();
    _registerController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _techCenterController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.right,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _checkPasswordStrength(String value) {
    int score = 0;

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
      _passwordScore = value.isEmpty ? 0 : score;
    });
  }

  String get _strengthText {
    if (_passwordScore <= 1) return 'ضعيفة';
    if (_passwordScore == 2) return 'متوسطة';
    if (_passwordScore == 3) return 'جيدة';
    return 'قوية جداً';
  }

  Color get _strengthColor {
    if (_passwordScore <= 1) return Colors.red;
    if (_passwordScore == 2) return Colors.orange;
    if (_passwordScore == 3) return Colors.green;
    return const Color(0xFF059669);
  }

  // تسجيل الشركة وربط الصفحة بالـ Backend
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeTerms) {
      _showMessage('يجب الموافقة على شروط الاستخدام وسياسة الخصوصية');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _registered = false;
    });

    try {
      final data = await ApiService.post('/companies/register', {
        'companyName': _companyNameController.text.trim(),
        'commercialRegisterNumber': _registerController.text.trim(),
        'email': _emailController.text.trim(),
        'industry': _industry,
        'address': _addressController.text.trim(),
        'techCenter': _techCenterController.text.trim(),
        'phone': _phoneController.text.trim(),
        'password': _passwordController.text,
      });
      Session.save(data);

      if (!mounted) return;

      setState(() {
        _registered = true;
      });
      _showMessage('تم إنشاء حساب الشركة بنجاح');

      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const review_page.CompanyReviewPage()),
        (route) => false,
      );
    } catch (error) {
      if (mounted) {
        _showMessage(ApiService.messageOf(error));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildLogo(String url, double size) {
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.business,
          size: size * 0.6,
          color: primary,
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _buildLogo(headerLogo, 36),
          ),
          const SizedBox(width: 10),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: _buildLogo(heroLogo, 80),
            ),
            Positioned(
              bottom: -4,
              left: -4,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.verified,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        const Text(
          'إنشاء حساب شركة جديد',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'ابدأ استقطاب أفضل المواهب والكفاءات الجامعية الشابة',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'نوع الحساب:',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _roleButton(
                  title: 'طالب / خريج',
                  icon: Icons.school_outlined,
                  selected: !_isCompany,
                  onTap: () {
                    setState(() => _isCompany = false);
                  },
                ),
              ),
              Expanded(
                child: _roleButton(
                  title: 'شركة / جهة عمل',
                  icon: Icons.domain,
                  selected: _isCompany,
                  onTap: () {
                    setState(() => _isCompany = true);
                  },
                ),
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 5,
        ),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(color: const Color(0xFFE0E7FF))
              : null,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.035),
                    blurRadius: 5,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? primary
                  : const Color(0xFF64748B),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.w500,
                  color: selected
                      ? primary
                      : const Color(0xFF475569),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String title, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
          children: [
            TextSpan(text: title),
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool required = true,
    TextInputType keyboardType = TextInputType.text,
    bool isLtr = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel(label, required: required),
        TextFormField(
          controller: controller,
          textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
          textAlign: TextAlign.right,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
            suffixIcon: Icon(
              icon,
              color: const Color(0xFF94A3B8),
              size: 20,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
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
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
          validator: validator ??
              (value) {
                if (required &&
                    (value == null || value.trim().isEmpty)) {
                  return 'هذا الحقل مطلوب';
                }
                return null;
              },
        ),
      ],
    );
  }

  Widget _buildIndustryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel('مجال العمل'),
        DropdownButtonFormField<String>(
          value: _industry,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: 'اختر مجال عمل الشركة...',
            hintStyle: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF94A3B8),
            ),
            suffixIcon: const Icon(
              Icons.expand_more,
              color: Color(0xFF94A3B8),
              size: 21,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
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
          ),
          items: _industries.map((industry) {
            return DropdownMenuItem<String>(
              value: industry['value'] as String,
              child: Text(
                industry['label'] as String,
                style: const TextStyle(fontSize: 12.5),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _industry = value);
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى اختيار مجال العمل';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabel('كلمة المرور'),
            if (_passwordController.text.isNotEmpty)
              Text(
                _strengthText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _strengthColor,
                ),
              ),
          ],
        ),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          textAlign: TextAlign.right,
          onChanged: _checkPasswordStrength,
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
            ),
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
                size: 19,
                color: const Color(0xFF94A3B8),
              ),
            ),
            suffixIcon: const Icon(
              Icons.lock_outline,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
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
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى إدخال كلمة المرور';
            }
            if (value.length < 6) {
              return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
            }
            return null;
          },
        ),
        const SizedBox(height: 9),
        Row(
          children: List.generate(4, (index) {
            final active = index < _passwordScore;

            return Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: active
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
        SizedBox(
          width: 22,
          height: 22,
          child: Checkbox(
            value: _agreeTerms,
            activeColor: primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: (value) {
              setState(() => _agreeTerms = value ?? false);
            },
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'أوافق على ',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  height: 1.6,
                ),
              ),
              GestureDetector(
                onTap: () {
                  _showMessage('سيتم إضافة شروط الاستخدام لاحقاً');
                },
                child: const Text(
                  'شروط الاستخدام',
                  style: TextStyle(
                    fontSize: 12,
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Text(
                ' و ',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
              GestureDetector(
                onTap: () {
                  _showMessage('سيتم إضافة سياسة الخصوصية لاحقاً');
                },
                child: const Text(
                  'سياسة الخصوصية',
                  style: TextStyle(
                    fontSize: 12,
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final buttonColor = _registered
        ? const Color(0xFF059669)
        : primary;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          disabledBackgroundColor: primary.withOpacity(0.8),
          elevation: 3,
          shadowColor: primary.withOpacity(0.25),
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
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _registered
                        ? Icons.check_circle_outline
                        : Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    _registered
                        ? 'تم إنشاء الحساب بنجاح!'
                        : 'إنشاء حساب المنشأة',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 15),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'لديك حساب بالفعل؟ ',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          GestureDetector(
            onTap: () {
              _showMessage('سيتم فتح صفحة تسجيل دخول الشركة');
            },
            child: const Text(
              'تسجيل الدخول',
              style: TextStyle(
                fontSize: 13,
                color: primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildRoleSelector(),
            const SizedBox(height: 19),

            _buildTextField(
              label: 'اسم المنشأة أو الشركة',
              controller: _companyNameController,
              hint: 'مثال: شركة التقنية المتقدمة',
              icon: Icons.apartment,
            ),
            const SizedBox(height: 14),

            _buildTextField(
              label: 'رقم السجل التجاري',
              controller: _registerController,
              hint: 'مثال: 1010XXXXXX',
              icon: Icons.badge_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),

            _buildTextField(
              label: 'البريد الإلكتروني الرسمي',
              controller: _emailController,
              hint: 'name@company.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              isLtr: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'يرجى إدخال البريد الإلكتروني';
                }
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                    .hasMatch(value.trim())) {
                  return 'البريد الإلكتروني غير صحيح';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            _buildIndustryDropdown(),
            const SizedBox(height: 14),

            _buildTextField(
              label: 'عنوان المقر الرئيسي',
              controller: _addressController,
              hint: 'مثال: القاهرة الجديدة - التجمع الخامس',
              icon: Icons.location_on_outlined,
            ),
            const SizedBox(height: 14),

            _buildTextField(
              label: 'مركز التطوير والابتكار (الفرع التقني)',
              controller: _techCenterController,
              hint: 'مثال: القرية الذكية، طريق مصر الإسكندرية',
              icon: Icons.lightbulb_outline,
              required: false,
            ),
            const SizedBox(height: 14),

            _buildTextField(
              label: 'رقم هاتف المنشأة / التواصل',
              controller: _phoneController,
              hint: 'مثال: +20 10 20 2765 4321',
              icon: Icons.call_outlined,
              keyboardType: TextInputType.phone,
              isLtr: true,
            ),
            const SizedBox(height: 14),

            _buildPasswordField(),
            const SizedBox(height: 18),

            _buildTerms(),
            const SizedBox(height: 18),

            _buildSubmitButton(),
          ],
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
              _buildHeader(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
                      child: Column(
                        children: [
                          _buildHero(),
                          const SizedBox(height: 20),
                          _buildFormCard(),
                          _buildFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
