
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'verify_otp.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../../navigation/app_layout.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _isSent = false;

  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surfaceLow = Color(0xFFF2F3FF);
  static const Color surfaceContainer = Color(0xFFEAEDFF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF464555);
  static const Color outline = Color(0xFF777587);

  static const String logoUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuB8MX4bWkjPZ8qSUh5FAcmXZEax1xvPz-J9XK73kVSr0VDYFTjsu4rKJgFN9avz3PMf7Z6ZY9ToYFPUvYF0ipx4jfRXUfWtdf4xttpn3qLDwrHj804bdH2KSH0WDWGBzYMKXXE9PBwV33xlrcBtDmRqoZVDDIpnIepoDfBwXMMW3y5oE3hrL5yVtxuaNEfhJvj-Xl0cUgdkLJLycE8LaBC5eAOhBNvUfN5SxPkAp-kxSpomLB7gebUT';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _sendResetCode() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _isSent = false;
    });

    final email = _emailController.text.trim();

    try {
      final data = await ApiService.post('/auth/forgot-password', {'email': email});

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isSent = true;
      });

      // في وضع التطوير فقط: السيرفر يرجّع الرمز لأنه لا توجد خدمة بريد مربوطة بعد
      if (kDebugMode && data['devOtp'] != null) {
        _toast('رمز التجربة (وضع التطوير فقط): ${data['devOtp']}');
      }

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VerifyOtpPage(email: email)),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _toast(ApiService.messageOf(error));
    }
  }

  void _goBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'لم يتم تحديد صفحة تسجيل الدخول بعد',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
  }

  Widget _buildLogo() {
    return Image.network(
      logoUrl,
      width: 34,
      height: 34,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.business,
          size: 32,
          color: primary,
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        border: Border(
          bottom: BorderSide(
            color: surfaceContainer.withOpacity(0.6),
          ),
        ),
      ),
      child: Row(
        children: [
          _buildLogo(),
          const SizedBox(width: 9),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _goBack,
            tooltip: 'رجوع',
            icon: const Icon(
              Icons.arrow_forward,
              color: muted,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.16),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Center(
                child: Icon(
                  Icons.lock_outline,
                  color: Colors.white,
                  size: 43,
                ),
              ),
              Positioned(
                bottom: -5,
                left: -5,
                child: Container(
                  width: 29,
                  height: 29,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6CF8BB),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.sync_lock,
                    color: secondary,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'تعيين كلمة المرور',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'لا تقلق! أدخل بريدك الإلكتروني وسنرسل لك رمز تحقق لإعادة تعيين كلمة المرور بسهولة.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 1.8,
            color: muted,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'البريد الإلكتروني',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.verified_user,
              size: 15,
              color: primary,
            ),
            const SizedBox(width: 4),
            const Text(
              'مطلوب',
              style: TextStyle(
                fontSize: 11,
                color: primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 14,
            color: textColor,
          ),
          decoration: InputDecoration(
            hintText: 'name@example.com',
            hintStyle: TextStyle(
              color: outline.withOpacity(0.7),
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.alternate_email,
              color: outline,
              size: 21,
            ),
            filled: true,
            fillColor: surfaceLow,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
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
              borderSide: const BorderSide(
                color: primaryContainer,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.red,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'من فضلك أدخل البريد الإلكتروني';
            }

            final emailRegex =
                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

            if (!emailRegex.hasMatch(value.trim())) {
              return 'البريد الإلكتروني غير صحيح';
            }

            return null;
          },
          onChanged: (_) {
            if (_isSent) {
              setState(() {
                _isSent = false;
              });
            }
          },
        ),
        const SizedBox(height: 11),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 16,
              color: outline,
            ),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'تأكد من إدخال البريد الإلكتروني المرتبط بملفك المهني في HirePath لتلقي رابط التعيين الفوري.',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.6,
                  color: muted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessMessage() {
    if (!_isSent) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF6CF8BB).withOpacity(0.25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.mark_email_read,
            color: secondary,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'تم إرسال رمز التحقق بنجاح! تفقد صندوق الوارد أو البريد غير المرغوب به.',
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _sendResetCode,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isSent ? secondary : primary,
          disabledBackgroundColor: primary.withOpacity(0.7),
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading)
              const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(
                _isSent ? Icons.check_circle : Icons.arrow_forward,
                size: 20,
              ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _isLoading
                    ? 'جاري الإرسال...'
                    : _isSent
                        ? 'تم الإرسال'
                        : 'إرسال رمز التحقق',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: surfaceLow.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: surfaceContainer.withOpacity(0.5),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock,
            color: secondary,
            size: 17,
          ),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'بياناتك محمية بتشفير عالي الأمان ومطابقة لمعايير الخصوصية',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginLink() {
    return Padding(
      padding: const EdgeInsets.only(top: 30, bottom: 20),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'تذكرت كلمة المرور؟ ',
            style: TextStyle(
              fontSize: 13,
              color: muted,
            ),
          ),
          TextButton(
            onPressed: _goBack,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'تسجيل الدخول',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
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
                      final maxWidth =
                          kAppMaxWidth;

                      return Center(
                        child: SizedBox(
                          width: maxWidth,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 20,
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  _buildHero(),
                                  const SizedBox(height: 24),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(22),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(
                                            0.035,
                                          ),
                                          blurRadius: 15,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _buildEmailField(),
                                        _buildSuccessMessage(),
                                        const SizedBox(height: 23),
                                        _buildSubmitButton(),
                                        const SizedBox(height: 17),
                                        _buildSecurityNote(),
                                      ],
                                    ),
                                  ),
                                  _buildLoginLink(),
                                ],
                              ),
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
