import 'package:flutter/material.dart';

import '../screen/auth/company_login.dart' as auth_company_login;
import '../screen/auth/login.dart' as auth_login;
import '../screen/auth/role_selection.dart' as auth_role;
import '../screen/company/candidates.dart' as co_candidates;
import '../screen/company/dashboard.dart' as co_dashboard;
import '../screen/company/interviews.dart' as co_interviews;
import '../screen/company/jobs.dart' as co_jobs;
import '../screen/company/profile.dart' as co_profile;
import '../screen/seeker/account.dart' as sk_account;
import '../screen/seeker/applications.dart' as sk_applications;
import '../screen/seeker/cv.dart' as sk_cv;
import '../screen/seeker/home.dart' as sk_home;
import '../screen/seeker/jobs.dart' as sk_jobs;
import '../screen/seeker/match.dart' as sk_match;
import '../services/api_service.dart';
import '../screen/notifications/notifications_page.dart' as notif_page;

/// شاشة البداية: اختيار نوع الحساب.
class WelcomeGate extends StatelessWidget {
  const WelcomeGate({super.key});

  @override
  Widget build(BuildContext context) {
    return auth_role.RoleSelectionPage(
      onStudentTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const auth_login.LoginPage()),
        );
      },
      onRecruiterTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const auth_company_login.CompanyLoginPage(),
          ),
        );
      },
    );
  }
}

/// كل التنقل بين الصفحات في مكان واحد.
class AppNav {
  static Route<void> _instant(Widget page) => PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      );

  /// تبويبات الباحث: 0 الرئيسية، 1 الوظائف، 2 الطلبات، 3 المطابقة، 4 السيرة، 5 حسابي
  static void seekerTab(BuildContext context, int index) {
    final Widget page;
    switch (index) {
      case 0:
        page = const sk_home.HomePage();
        break;
      case 1:
        page = const sk_jobs.JobsPage();
        break;
      case 2:
        page = const sk_applications.ApplicationsPage();
        break;
      case 3:
        page = const sk_match.MatchPage();
        break;
      case 4:
        page = const sk_cv.CvPage();
        break;
      case 5:
        page = const sk_account.AccountPage();
        break;
      default:
        return;
    }
    Navigator.of(context).pushReplacement(_instant(page));
  }

  /// تبويبات الشركة: 0 لوحة التحكم، 1 الوظائف، 2 المرشحين، 3 المقابلات، 4 ملف الشركة
  static void companyTab(BuildContext context, int index) {
    final Widget page;
    switch (index) {
      case 0:
        page = const co_dashboard.CompanyDashboardPage();
        break;
      case 1:
        page = const co_jobs.CompanyJobsPage();
        break;
      case 2:
        page = const co_candidates.CompanyCandidatesPage();
        break;
      case 3:
        page = const co_interviews.CompanyInterviewsPage();
        break;
      case 4:
        page = const co_profile.CompanyProfilePage();
        break;
      default:
        return;
    }
    Navigator.of(context).pushReplacement(_instant(page));
  }

  /// فتح صفحة الإشعارات (من أيقونة الجرس)
  static Future<void> openNotifications(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const notif_page.NotificationsPage()),
    );
  }

  /// بعد نجاح تسجيل دخول / إنشاء حساب باحث
  static void toSeekerHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const sk_home.HomePage()),
      (route) => false,
    );
  }

  /// بعد نجاح تسجيل دخول الشركة
  static void toCompanyHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const co_dashboard.CompanyDashboardPage()),
      (route) => false,
    );
  }

  /// الرجوع لشاشة اختيار نوع الحساب بدون مسح الجلسة (بعد استعادة كلمة المرور)
  static void toWelcome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeGate()),
      (route) => false,
    );
  }

  /// تسجيل الخروج والرجوع لاختيار نوع الحساب
  static void logout(BuildContext context) {
    Session.clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeGate()),
      (route) => false,
    );
  }
}
