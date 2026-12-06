import 'package:flutter/material.dart';

/// أقصى عرض للتطبيق. كل الصفحات تتعرض داخل نفس العرض.
/// - على الموبايل: العرض الكامل للشاشة (لو أصغر من القيمة دي).
/// - على الكمبيوتر/التابلت: إطار بهذا العرض في منتصف الشاشة.
/// غيّر الرقم هنا فقط لو عايز التطبيق أعرض أو أضيق في كل الصفحات.
const double kAppMaxWidth = 480;

/// يلف التطبيق كله (يُستخدم في MaterialApp.builder).
class AppFrame extends StatelessWidget {
  final Widget child;

  const AppFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final wide = mq.size.width > kAppMaxWidth;
    final width = wide ? kAppMaxWidth : mq.size.width;

    // الصفحات اللي بتقرأ MediaQuery تشوف عرض الإطار الحقيقي مش عرض الشاشة كلها،
    // وحجم الخط بيتحدد بين 90% و115% عشان التصميم ما يتكسرش.
    final content = MediaQuery(
      data: mq.copyWith(
        size: Size(width, mq.size.height),
        textScaler: mq.textScaler.clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.15,
        ),
      ),
      child: child,
    );

    if (!wide) return content;

    return ColoredBox(
      color: const Color(0xFFE4E6F2),
      child: Center(
        child: SizedBox(
          width: kAppMaxWidth,
          height: mq.size.height,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(color: Color(0x26000000), blurRadius: 28),
              ],
            ),
            child: ClipRect(child: content),
          ),
        ),
      ),
    );
  }
}
