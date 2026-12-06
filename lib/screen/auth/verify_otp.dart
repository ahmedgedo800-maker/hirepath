
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';
import 'reset_password.dart';
import '../../navigation/app_layout.dart';

class VerifyOtpPage extends StatefulWidget {
  final String email;

  const VerifyOtpPage({
    super.key,
    this.email = 'a***d@example.com',
  });

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF006C49);
  static const Color secondaryContainer = Color(0xFF6CF8BB);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surfaceLow = Color(0xFFF2F3FF);
  static const Color surfaceContainer = Color(0xFFEAEDFF);
  static const Color surfaceHigh = Color(0xFFE2E7FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF464555);

  static const String logoUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBWWKkX4gyJYDMVQ2noX2rl7qUbs-ZP1BkYGLzl6FDIjhS4NjBeJD7BOn79QfoejYDwISAI5uq9WxpvWNbPlMfUGvZyJlNYWXgx4taUQqQ7sFC0PTU_MxM98GaN38jnuhoNWy8Mw7XpvawdPu3B3cF7cECDBFSBmHgDlfRXijq7ofJQIRvPvX7fiMYsjyG6PyWI2iWYsWSSgL0igP4QLi_sb2oghEVAV5eofatvhG2vlUJGdA3naRom';

  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _focusNodes =
      List.generate(4, (_) => FocusNode());

  Timer? _timer;

  int _secondsLeft = 54;
  bool _isVerifying = false;
  bool _hasError = false;

  String get _otp {
    return _controllers.map((controller) => controller.text).join();
  }

  bool get _isComplete => _otp.length == 4;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();

    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final node in _focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      if (_secondsLeft > 0) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        timer.cancel();
        setState(() {});
      }
    });
  }

  String get _formattedTime {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _onDigitChanged(String value, int index) {
    if (_hasError) {
      setState(() {
        _hasError = false;
      });
    }

    if (value.isNotEmpty) {
      if (index < 3) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else {
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }

    setState(() {});
  }

  void _resendCode() {
    if (_secondsLeft > 0 || _isVerifying) return;

    for (final controller in _controllers) {
      controller.clear();
    }

    setState(() {
      _secondsLeft = 60;
      _hasError = false;
    });

    _startTimer();
    _focusNodes[0].requestFocus();

    ApiService.post('/auth/forgot-password', {'email': widget.email})
        .catchError((_) => <String, dynamic>{});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم طلب إعادة إرسال رمز التحقق',
          textDirection: TextDirection.rtl,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _verifyCode() async {
    if (!_isComplete) {
      setState(() {
        _hasError = true;
      });

      _focusNodes[0].requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'من فضلك أدخل رمز التحقق المكون من 4 أرقام',
            textDirection: TextDirection.rtl,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isVerifying = true;
      _hasError = false;
    });

    try {
      await ApiService.post('/auth/verify-otp', {
        'email': widget.email,
        'otp': _otp,
      });

      if (!mounted) return;

      setState(() {
        _isVerifying = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordPage(email: widget.email, otp: _otp),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isVerifying = false;
        _hasError = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ApiService.messageOf(error),
            textDirection: TextDirection.rtl,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _goBack() {
    Navigator.pop(context);
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0x99DAE2FD),
          ),
        ),
      ),
      child: Row(
        children: [
          Image.network(
            logoUrl,
            width: 40,
            height: 40,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
              return const Icon(
                Icons.business,
                color: primary,
                size: 32,
              );
            },
          ),
          const SizedBox(width: 9),
          const Text(
            'HirePath',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: _goBack,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 20,
                color: muted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      children: [
        const SizedBox(height: 10),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.mark_email_read,
                color: Colors.white,
                size: 36,
              ),
            ),
            Positioned(
              bottom: -5,
              left: -6,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: secondaryContainer,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.verified_user,
                  color: secondary,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'أدخل رمز التحقق',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'تم إرسال رمز تأكيد مكوّن من 4 أرقام إلى بريدك الإلكتروني:',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 1.8,
            color: muted,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: surfaceLow,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  widget.email,
                  style: const TextStyle(
                    color: primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _goBack,
                child: const Row(
                  children: [
                    Icon(
                      Icons.edit,
                      color: primary,
                      size: 15,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'تعديل',
                      style: TextStyle(
                        color: primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOtpBox(int index) {
    final bool hasValue = _controllers[index].text.isNotEmpty;
    final bool isFocused = _focusNodes[index].hasFocus;

    Color boxColor = surfaceLow;
    Color borderColor = Colors.transparent;

    if (_hasError) {
      boxColor = const Color(0xFFFFDAD6);
      borderColor = const Color(0xFFBA1A1A);
    } else if (isFocused) {
      boxColor = surfaceContainer;
      borderColor = primary;
    } else if (hasValue) {
      boxColor = surfaceHigh;
    }

    return SizedBox(
      width: 58,
      height: 65,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textInputAction: index == 3
            ? TextInputAction.done
            : TextInputAction.next,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLength: 1,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
        ],
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.bold,
          color: primary,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: boxColor,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: borderColor,
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: _hasError ? Colors.red : primary,
              width: 1.5,
            ),
          ),
        ),
        onChanged: (value) => _onDigitChanged(value, index),
        onTap: () {
          if (_hasError) {
            setState(() {
              _hasError = false;
            });
          }
        },
        onSubmitted: (_) {
          if (index == 3) {
            _verifyCode();
          }
        },
      ),
    );
  }

  Widget _buildOtpInputs() {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: _buildOtpBox(index),
          );
        }),
      ),
    );
  }

  Widget _buildCountdown() {
    final bool canResend = _secondsLeft == 0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule,
              color: muted.withOpacity(0.7),
              size: 18,
            ),
            const SizedBox(width: 7),
            Text(
              'إعادة إرسال الرمز خلال',
              style: TextStyle(
                fontSize: 12,
                color: muted.withOpacity(0.7),
              ),
            ),
            const SizedBox(width: 7),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                _formattedTime,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              'ثانية',
              style: TextStyle(
                fontSize: 12,
                color: muted.withOpacity(0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        TextButton.icon(
          onPressed: canResend ? _resendCode : null,
          icon: Icon(
            Icons.replay,
            size: 18,
            color: canResend ? primary : muted.withOpacity(0.4),
          ),
          label: Text(
            canResend
                ? 'إعادة إرسال الرمز الآن'
                : 'إعادة إرسال الرمز الآن',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: canResend ? primary : muted.withOpacity(0.4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyButton() {
    final bool complete = _isComplete;

    return SizedBox(
      width: double.infinity,
      height: 49,
      child: ElevatedButton(
        onPressed: _isVerifying ? null : _verifyCode,
        style: ElevatedButton.styleFrom(
          backgroundColor: complete ? secondary : primary,
          disabledBackgroundColor: primary.withOpacity(0.7),
          foregroundColor: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isVerifying)
              const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            else
              const Icon(
                Icons.check_circle,
                size: 20,
              ),
            const SizedBox(width: 9),
            Text(
              _isVerifying
                  ? 'جارٍ التحقق...'
                  : 'تأكيد الرمز والمتابعة',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildOtpInputs(),
          const SizedBox(height: 25),
          _buildCountdown(),
          const SizedBox(height: 13),
          _buildVerifyButton(),
        ],
      ),
    );
  }

  Widget _buildLoginLink() {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 20),
      child: TextButton.icon(
        onPressed: _goBack,
        icon: const Icon(
          Icons.arrow_forward,
          color: muted,
          size: 18,
        ),
        label: const Text(
          'الرجوع لتسجيل الدخول',
          style: TextStyle(
            color: muted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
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
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF0F6FF),
                Color(0xFFF6FAFF),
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
                      final double width =
                          kAppMaxWidth;

                      return Center(
                        child: SizedBox(
                          width: width,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Column(
                              children: [
                                _buildHero(),
                                const SizedBox(height: 23),
                                _buildOtpCard(),
                                _buildLoginLink(),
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
