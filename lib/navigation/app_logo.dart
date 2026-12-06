import 'package:flutter/material.dart';

/// لوجو HirePath الموحّد: مرسوم بالكود (لا يحتاج إنترنت) فيظهر بنفس الشكل في كل الصفحات.
class AppLogo extends StatelessWidget {
  /// حجم المربع الملوّن
  final double size;

  /// حجم خط الكلمة
  final double fontSize;

  const AppLogo({super.key, this.size = 36, this.fontSize = 20});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF3525CD), Color(0xFF625BEA)],
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3525CD).withOpacity(0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            Icons.work_rounded,
            color: Colors.white,
            size: size * 0.58,
          ),
        ),
        SizedBox(width: size * 0.25),
        Text(
          'HirePath',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF131B2E),
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
