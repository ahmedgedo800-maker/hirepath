
import 'package:flutter/material.dart';
import '../../navigation/app_layout.dart';

class RoleSelectionPage extends StatelessWidget {
  final VoidCallback? onStudentTap;
  final VoidCallback? onRecruiterTap;

  const RoleSelectionPage({
    super.key,
    this.onStudentTap,
    this.onRecruiterTap,
  });

  static const Color background = Color(0xFFF2F3FF);
  static const Color primary = Color(0xFF3525CD);
  static const Color primaryContainer = Color(0xFF4F46E5);
  static const Color surface = Colors.white;
  static const Color textColor = Color(0xFF131B2E);
  static const Color secondary = Color(0xFF006C49);
  static const Color textSecondary = Color(0xFF464555);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final horizontalPadding = width < 360 ? 14.0 : 16.0;

            return Column(
              children: [
                // Header
                Container(
                  height: 64,
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                  ),
                  decoration: BoxDecoration(
                    color: surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuBn7lBM9j6V6EBnsK1cMidNk_3Sl98rGvFSO8bPcqLxD3KP0zI4fBkDLEkRKue6VqVAYmMpN4ze4U0pFPTjGbl-9JfgW1d9PnAQkaZSjmzmUaLIqTYxUi6bUUOtx7wSZF0mlK5y91ky_C8KTVdxAoPqNcrQNxL22y1W42S-Rk0IlmYToBVj7vcdaSDzktn21TUQPrPT8Du35k661LNuQhtPTtlqHFmktch8jAMW3YfMx5FTPW8YbKJj',
                        width: 40,
                        height: 40,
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Page content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 20,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: kAppMaxWidth,
                        ),
                        child: Column(
                          children: [
                            _buildWelcomeSection(),

                            const SizedBox(height: 24),

                            // Student card
                            _buildRoleCard(
                              context: context,
                              icon: Icons.school,
                              iconBackground: const Color(0xFFE2DFFF),
                              iconColor: primary,
                              title: 'طالب أو خريج باحث عن عمل',
                              subtitle: 'للطلاب والخريجين الجدد',
                              description:
                                  'استكشف آلاف الوظائف والتدريب، واكتشف فجوة مهاراتك مع نظام المطابقة الذكية بالذكاء الاصطناعي.',
                              features: const [
                                FeatureData(
                                  icon: Icons.check_circle,
                                  text: 'سيرة ذاتية ذكية',
                                  color: secondary,
                                ),
                                FeatureData(
                                  icon: Icons.psychology,
                                  text: 'تدريب ومقابلات AI',
                                  color: primary,
                                ),
                                FeatureData(
                                  icon: Icons.timeline,
                                  text: 'مسارات مهنية مخصصة',
                                  color: Color(0xFF885500),
                                ),
                              ],
                              buttonText: 'تسجيل الدخول طالب او خريج',
                              buttonColor: primaryContainer,
                              buttonTextColor: Colors.white,
                              onTap: onStudentTap,
                            ),

                            const SizedBox(height: 16),

                            // Recruiter card
                            _buildRoleCard(
                              context: context,
                              icon: Icons.apartment,
                              iconBackground: const Color(0xFFE2E7FF),
                              iconColor: primaryContainer,
                              title: 'شركة أو جهة توظيف',
                              subtitle: 'HirePath للأعمال والشركات',
                              subtitleColor: secondary,
                              description:
                                  'انشر شواغرك الوظيفية، وصِل لأفضل الكفاءات والكوادر الأكاديمية المدققة من جامعات مصر.',
                              features: const [
                                FeatureData(
                                  icon: Icons.bolt,
                                  text: 'مطابقة فورية للمرشحين',
                                  color: secondary,
                                ),
                                FeatureData(
                                  icon: Icons.groups,
                                  text: 'إدارة مقابلات',
                                  color: primary,
                                ),
                                FeatureData(
                                  icon:  Icons.track_changes,
                                  text: 'تتبع الشواغر',
                                  color: Color(0xFF885500),
                                ),
                              ],
                              buttonText: 'تسجيل الدخول كشركة',
                              buttonColor: const Color(0xFF283044),
                              buttonTextColor: Colors.white,
                              onTap: onRecruiterTap,
                            ),

                            const SizedBox(height: 20),

                            _buildStatistics(),

                            const SizedBox(height: 16),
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

  // Welcome section
  Widget _buildWelcomeSection() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDh_wLH19-FWLbQaaq-LLUAcKtE5grqU-60Nc3OrHbL4taAZMZXn3Jt4CGidpHhcnHGbiJFIjMph1RKMFmHTHsuqah7U4pB1pBu12zC7W1CeHan9SbTRYaD3RKvu4s35TNY2UD66E88oc-DUsrDni_kgfctHCKULVWYN2An4_M5P-anKtob6nzJdRkWEcfPhertBlAU3dwlvlz1HTcnv7ZCAIRq2S44HnzrKZRJBpokmVuFv6fccgo3',
              width: 80,
              height: 80,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.work_outline,
                size: 65,
                color: primary,
              ),
            ),
            Positioned(
              bottom: -2,
              left: -4,
              child: Container(
                width: 25,
                height: 25,
                decoration: const BoxDecoration(
                  color: Color(0xFF6CF8BB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified,
                  size: 15,
                  color: secondary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        const Text(
          'مرحباً بك في HirePath',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'اختر نوع حسابك للمتابعة والوصول إلى بوابة تسجيل الدخول المخصصة لك',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontSize: 14,
            height: 1.6,
            color: textSecondary,
          ),
        ),
      ],
    );
  }

  // Role card
  Widget _buildRoleCard({
    required BuildContext context,
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
    required String title,
    required String subtitle,
    Color subtitleColor = primary,
    required String description,
    required List<FeatureData> features,
    required String buttonText,
    required Color buttonColor,
    required Color buttonTextColor,
    required VoidCallback? onTap,
  }) {
    void handleTap() {
      if (onTap != null) {
        onTap();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'سيتم ربط هذه الصفحة بصفحة تسجيل الدخول لاحقاً',
              textDirection: TextDirection.rtl,
            ),
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card heading
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 27,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_left,
                color: primaryContainer,
                size: 23,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Description
          Text(
            description,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              height: 1.7,
              color: textSecondary,
            ),
          ),

          const SizedBox(height: 16),

          // Features
          Wrap(
            spacing: 6,
            runSpacing: 8,
            children: features.map((feature) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAEDFF),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      feature.icon,
                      size: 14,
                      color: feature.color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      feature.text,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          // Action button
          SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: handleTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: buttonTextColor,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      buttonText,
                      textDirection: TextDirection.rtl,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_back,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Statistics
  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.domain_verification,
            iconColor: primary,
            iconBackground: const Color(0xFFEAEDFF),
            value: '+250',
            label: 'شريك توظيف معتمد',
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatCard(
            icon: Icons.workspace_premium,
            iconColor: secondary,
            iconBackground: const Color(0xFFDAF9E9),
            value: '%94',
            label: 'دقة توافق الخريجين',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 19,
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  label,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontSize: 9,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Feature model
class FeatureData {
  final IconData icon;
  final String text;
  final Color color;

  const FeatureData({
    required this.icon,
    required this.text,
    required this.color,
  });
}
