import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../navigation/app_nav.dart';
import '../../navigation/app_layout.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email;
  final String otp;

  const ResetPasswordPage({super.key, this.email = '', this.otp = ''});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFF0F5FF);
  static const Color surfaceLow = Color(0xFFF2F3FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color mutedColor = Color(0xFF777587);

  final TextEditingController _passwordController =
      TextEditingController();

  final TextEditingController _confirmController =
      TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isSaving = false;
  bool _submitted = false;

  bool get _hasMinLength => _passwordController.text.length >= 8;

  bool get _hasNumberAndSymbol {
    final password = _passwordController.text;

    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSymbol = RegExp(r'[@$!%]').hasMatch(password);

    return hasNumber && hasSymbol;
  }

  bool get _hasUpperAndLower {
    final password = _passwordController.text;

    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasLower = RegExp(r'[a-z]').hasMatch(password);

    return hasUpper && hasLower;
  }

  bool get _passwordsMatch {
    return _confirmController.text.isNotEmpty &&
        _passwordController.text == _confirmController.text;
  }

  int get _strength {
    if (_passwordController.text.isEmpty) return 0;

    int score = 0;

    if (_hasMinLength) score++;
    if (_hasNumberAndSymbol) score++;
    if (_hasUpperAndLower) score++;

    if (_passwordController.text.length >= 12) score++;

    return score;
  }

  String get _strengthLabel {
    switch (_strength) {
      case 0:
        return 'ضعيفة';
      case 1:
        return 'ضعيفة';
      case 2:
        return 'متوسطة';
      case 3:
        return 'جيدة';
      case 4:
        return 'قوية جداً';
      default:
        return 'فارغة';
    }
  }

  Color get _strengthColor {
    switch (_strength) {
      case 1:
        return const Color(0xFFE05252);
      case 2:
        return const Color(0xFFE59B32);
      case 3:
        return const Color(0xFF3A9B72);
      case 4:
        return secondary;
      default:
        return mutedColor;
    }
  }

  bool get _isPasswordValid {
    return _hasMinLength && _hasNumberAndSymbol && _hasUpperAndLower;
  }

  @override
  void initState() {
    super.initState();

    _passwordController.addListener(_onPasswordChanged);
    _confirmController.addListener(_onConfirmChanged);
  }

  void _onPasswordChanged() {
    if (mounted) setState(() {});
  }

  void _onConfirmChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _confirmController.removeListener(_onConfirmChanged);

    _passwordController.dispose();
    _confirmController.dispose();

    super.dispose();
  }

  Future<void> _savePassword() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _submitted = true;
    });

    if (!_isPasswordValid) {
      _showMessage(
        'كلمة المرور لا تحقق جميع شروط الأمان',
        isError: true,
      );
      return;
    }

    if (!_passwordsMatch) {
      _showMessage(
        'كلمتا المرور غير متطابقتين',
        isError: true,
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ApiService.post('/auth/reset-password', {
        'email': widget.email,
        'otp': widget.otp,
        'password': _passwordController.text,
      });

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showMessage('تم تغيير كلمة المرور بنجاح، سجّل الدخول الآن', isError: false);

      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      AppNav.toWelcome(context);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      _showMessage(ApiService.messageOf(error), isError: true);
    }
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 13),
        ),
        backgroundColor: isError ? const Color(0xFFBA1A1A) : secondary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildLogo() {
    return Image.network(
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDHyUx3AEpFGVtMcD7-rt_eKEbE3AHLhFp2be4E586qSG4JrtM8AAxuWYEAeR_wS5MpMozp8ZqnwBWOnkEWY2AMokdCwph7-W-WyjsLZX7pBOwDvpBnq24bLoUfi4GM5EMGH4sns5_hVpuzZO8Q940SFSH0Ikl9kY6jwvvBHPCUDxr2-gaTubdivRQJE4Jo3n20Kht6IKoTQo4F5q5vVOv78kRNX2nbxa-6ZBqVbqr-ViXUup98PMGn',
      width: 34,
      height: 34,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            Icons.work_outline,
            color: primary,
            size: 22,
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E7FF)),
        ),
      ),
      child: Row(
        children: [
          _buildLogo(),
          const SizedBox(width: 9),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF131B2E),
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                _showMessage(
                  'لا توجد صفحة سابقة',
                  isError: false,
                );
              }
            },
            tooltip: 'رجوع',
            icon: const Icon(
              Icons.arrow_forward,
              color: Color(0xFF464555),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        const SizedBox(height: 24),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primary, primaryContainer],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.2),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: const Icon(
                Icons.lock,
                color: Colors.white,
                size: 37,
              ),
            ),
            Positioned(
              top: -5,
              right: -5,
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: const Color(0xFF6FFBBE),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.verified_user,
                  color: Color(0xFF002113),
                  size: 15,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 23),
        const Text(
          'تعيين كلمة مرور جديدة',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        const SizedBox(height: 9),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'يرجى إنشاء كلمة مرور قوية تتكون من 8 أحرف على الأقل تحتوي على أرقام ورموز لضمان أمان حسابك المهني.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.7,
              color: Color(0xFF464555),
            ),
          ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback toggleVisibility,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          obscureText: !isVisible,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          keyboardType: TextInputType.visiblePassword,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(
            fontSize: 15,
            color: textColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: mutedColor,
              letterSpacing: 3,
            ),
            filled: true,
            fillColor: surfaceLow,
            prefixIcon: IconButton(
              onPressed: toggleVisibility,
              icon: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                color: const Color(0xFF464555),
                size: 21,
              ),
            ),
            suffixIcon: const Icon(
              Icons.lock_outline,
              color: mutedColor,
              size: 21,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: primary.withOpacity(0.55),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRule(String text, bool isValid) {
    return Row(
      children: [
        Container(
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            color: isValid
                ? const Color(0xFF6FFBBE)
                : const Color(0xFFE2E7FF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check,
            size: 12,
            color: isValid ? secondary : mutedColor,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isValid ? secondary : const Color(0xFF464555),
              fontWeight: isValid ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStrengthCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceLow,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'مؤشر قوة الحماية',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF464555),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                _passwordController.text.isEmpty
                    ? 'فارغة'
                    : _strengthLabel,
                style: TextStyle(
                  fontSize: 11,
                  color: _strengthColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(4, (index) {
              final active = index < _strength;

              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(
                    left: index == 3 ? 0 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? _strengthColor
                        : const Color(0xFFC7C4D8).withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          _buildRule('8 أحرف على الأقل', _hasMinLength),
          const SizedBox(height: 10),
          _buildRule(
            'رقم واحد ورمز خاص (@, \$, !, %)',
            _hasNumberAndSymbol,
          ),
          const SizedBox(height: 10),
          _buildRule(
            'حرف كبير وحرف صغير',
            _hasUpperAndLower,
          ),
        ],
      ),
    );
  }

  Widget _buildMatchFeedback() {
    final hasText = _confirmController.text.isNotEmpty;
    final matches = _passwordsMatch;

    return SizedBox(
      height: 25,
      child: Align(
        alignment: Alignment.centerRight,
        child: hasText
            ? Row(
                children: [
                  Icon(
                    matches ? Icons.check_circle : Icons.cancel,
                    size: 16,
                    color: matches
                        ? secondary
                        : const Color(0xFFBA1A1A),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    matches
                        ? 'كلمتا المرور متطابقتان'
                        : 'كلمتا المرور غير متطابقتين',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: matches
                          ? secondary
                          : const Color(0xFFBA1A1A),
                    ),
                  ),
                ],
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _savePassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          disabledBackgroundColor: primary.withOpacity(0.6),
          foregroundColor: Colors.white,
          elevation: 5,
          shadowColor: primary.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isSaving
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'جارٍ حفظ كلمة المرور...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.vpn_key, size: 20),
                  SizedBox(width: 9),
                  Text(
                    'حفظ كلمة المرور وتسجيل الدخول',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 23,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.045),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPasswordField(
            label: 'كلمة المرور الجديدة',
            controller: _passwordController,
            isVisible: _showPassword,
            toggleVisibility: () {
              setState(() {
                _showPassword = !_showPassword;
              });
            },
            hint: '••••••••',
          ),
          const SizedBox(height: 15),
          _buildStrengthCard(),
          const SizedBox(height: 20),
          _buildPasswordField(
            label: 'تأكيد كلمة المرور الجديدة',
            controller: _confirmController,
            isVisible: _showConfirmPassword,
            toggleVisibility: () {
              setState(() {
                _showConfirmPassword = !_showConfirmPassword;
              });
            },
            hint: '••••••••',
          ),
          _buildMatchFeedback(),
          const SizedBox(height: 12),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF0F5FF),
                Color(0xFFF8FAFF),
                Colors.white,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: kAppMaxWidth,
                            ),
                            child: Column(
                              children: [
                                _buildHero(),
                                _buildFormCard(),
                                const SizedBox(height: 30),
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
      ),
    );
  }
}