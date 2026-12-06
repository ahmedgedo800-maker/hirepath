
import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const HirePathApp());
}

class HirePathApp extends StatelessWidget {
  const HirePathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoadingPage(),
    );
  }
}

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage>
    with TickerProviderStateMixin {
  late AnimationController floatController;
  late AnimationController glowController;
  late AnimationController shimmerController;

  Timer? loadingTimer;

  int percent = 18;
  int phraseIndex = 0;

  String status = '';

  final Random random = Random();

  final List<String> phrases = [
    'جاري قراءة المهارات التقنية والأكاديمية...',
    'تحليل الفجوات ومطابقة شواغر العمل...',
    'جاري تجهيز أفضل الفرص المهنية لك...',
    'اكتمل التجهيز، أهلاً بك في مسارك المهني!',
  ];

  @override
  void initState() {
    super.initState();

    floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);

    glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat(reverse: true);

    shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    loadingTimer = Timer.periodic(
      const Duration(milliseconds: 280),
      (timer) {
        if (!mounted) return;

        if (percent < 98) {
          setState(() {
            percent = min(percent + random.nextInt(5) + 3, 98);

            if (percent > 72 && phraseIndex < 2) {
              phraseIndex = 2;
              status = phrases[2];
            } else if (percent > 40 && phraseIndex == 0) {
              phraseIndex = 1;
              status = phrases[1];
            }
          });
        } else {
          timer.cancel();
        }
      },
    );
  }

  @override
  void dispose() {
    loadingTimer?.cancel();
    floatController.dispose();
    glowController.dispose();
    shimmerController.dispose();
    super.dispose();
  }

  Widget ambientLight(double size, Color color) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: 45,
        sigmaY: 45,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Available screen dimensions
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            // Responsive logo size
            final logoSize = min(
              190.0,
              min(width * 0.48, height * 0.25),
            );

            // Responsive progress bar
            final progressWidth = min(200.0, width * 0.58);

            // Responsive text size
            final titleSize = min(44.0, width * 0.115);

            // Responsive spacing
            final spacing = min(42.0, height * 0.055);

            // Responsive background lights
            final lightSize = min(300.0, width * 0.8);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Background lights
                Positioned(
                  top: -lightSize * 0.35,
                  left: -lightSize * 0.3,
                  child: ambientLight(
                    lightSize,
                    const Color(0x66C3C0FF),
                  ),
                ),

                Positioned(
                  top: height * 0.28,
                  right: -lightSize * 0.4,
                  child: ambientLight(
                    lightSize,
                    const Color(0x66DAE2FD),
                  ),
                ),

                Positioned(
                  bottom: -lightSize * 0.4,
                  left: width * 0.15,
                  child: ambientLight(
                    lightSize,
                    const Color(0x336CF8BB),
                  ),
                ),

                // Responsive content
                SizedBox(
                  width: width,
                  height: height,
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.06,
                          vertical: 12,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Animated logo
                            AnimatedBuilder(
                              animation: Listenable.merge([
                                floatController,
                                glowController,
                              ]),
                              builder: (context, child) {
                                final float =
                                    sin(floatController.value * pi);

                                final glow = 0.45 +
                                    glowController.value * 0.35;

                                return Transform.translate(
                                  offset: Offset(0, -8 * float),
                                  child: Column(
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: logoSize * 1.12,
                                            height: logoSize * 1.12,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF4F46E5)
                                                  .withOpacity(glow * 0.35),
                                            ),
                                          ),

                                          SizedBox(
                                            width: logoSize,
                                            height: logoSize,
                                            child: Image.network(
                                              'https://lh3.googleusercontent.com/aida-public/AB6AXuDR4O2SomRBvAA5h0z9qoFxnMQ6_jPiiLbEo9xaXxqqjfmnY4DwPwXLSZRG6RUlHt4XczurUan7minjLUA8hMyMV0kDSk0vQpQD4dGAvHWvdxnnGfznIkVZIN6UJPJ87fVTuPLSTyyPbk342uYLrc4KQXNSoy874efcIn9k-m8VKOt_d72Qe1Jf0SdxZ8gMGM2jBwRJlLuezOa9wuW8QeRpE7eZlIIg8axdJiu3NFo6jbI4u_-yKWVV',
                                              fit: BoxFit.contain,
                                              errorBuilder: (
                                                context,
                                                error,
                                                stackTrace,
                                              ) {
                                                return const Icon(
                                                  Icons.work_outline_rounded,
                                                  size: 80,
                                                  color: Color(0xFF3525CD),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: height * 0.012),

                                      Text(
                                        'HirePath',
                                        style: TextStyle(
                                          fontSize: titleSize,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -1.5,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            SizedBox(height: spacing),

                            // Progress section
                            SizedBox(
                              width: progressWidth,
                              child: Column(
                                children: [
                                  Container(
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE2E7FF),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Stack(
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            width: progressWidth *
                                                percent / 100,
                                            height: 6,
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Color(0xFF3525CD),
                                                  Color(0xFF4F46E5),
                                                  Color(0xFF4EDEA3),
                                                ],
                                              ),
                                            ),
                                          ),

                                          AnimatedBuilder(
                                            animation: shimmerController,
                                            builder: (context, child) {
                                              return FractionalTranslation(
                                                translation: Offset(
                                                  2 - shimmerController.value * 4,
                                                  0,
                                                ),
                                                child: Container(
                                                  width: 45,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        Colors.transparent,
                                                        Colors.white.withOpacity(0.5),
                                                        Colors.transparent,
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          child: Text(
                                            status,
                                            key: ValueKey(status),
                                            textDirection: TextDirection.rtl,
                                            style: TextStyle(
                                              fontSize: min(11.0, width * 0.028),
                                              color: const Color(0xFF464555),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      Text(
                                        '$percent%',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF3525CD),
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
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
