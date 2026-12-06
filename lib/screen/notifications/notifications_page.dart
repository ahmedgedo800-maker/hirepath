import 'package:flutter/material.dart';

import '../../navigation/app_nav.dart';
import '../../services/api_service.dart';

/// صفحة الإشعارات (للباحث وللشركة).
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const Color primary = Color(0xFF3525CD);
  static const Color secondary = Color(0xFF006C49);
  static const Color background = Color(0xFFFAF8FF);
  static const Color textColor = Color(0xFF131B2E);
  static const Color muted = Color(0xFF646477);

  bool loading = true;
  String? error;
  List<Map<String, dynamic>> items = [];

  int get unreadCount => items.where((n) => n['isRead'] != true).length;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        loading = true;
        error = null;
      });
    }
    try {
      final res = await ApiService.get('/notifications', query: {'limit': 50});
      if (!mounted) return;
      setState(() {
        items = (res['data'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        loading = false;
        error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = ApiService.messageOf(e);
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textDirection: TextDirection.rtl),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> markAllRead() async {
    if (unreadCount == 0) return;
    try {
      await ApiService.post('/notifications/read-all');
      if (!mounted) return;
      setState(() {
        for (final n in items) {
          n['isRead'] = true;
        }
      });
      showMessage('تم تحديد الكل كمقروء');
    } catch (e) {
      if (!mounted) return;
      showMessage(ApiService.messageOf(e));
    }
  }

  Future<void> deleteItem(Map<String, dynamic> n) async {
    final index = items.indexOf(n);
    setState(() => items.remove(n));
    try {
      await ApiService.delete('/notifications/${n['id']}');
    } catch (e) {
      if (!mounted) return;
      setState(() => items.insert(index.clamp(0, items.length), n));
      showMessage(ApiService.messageOf(e));
    }
  }

  Future<void> openItem(Map<String, dynamic> n) async {
    if (n['isRead'] != true) {
      setState(() => n['isRead'] = true);
      try {
        await ApiService.patch('/notifications/${n['id']}/read');
      } catch (_) {
        // تجاهل: القراءة محلياً كافية
      }
    }
    if (!mounted) return;

    final type = n['type'].toString();
    final isCompany = Session.role == 'company';
    if (type == 'application') {
      isCompany ? AppNav.companyTab(context, 2) : AppNav.seekerTab(context, 2);
    } else if (type == 'interview') {
      isCompany ? AppNav.companyTab(context, 3) : AppNav.seekerTab(context, 2);
    }
  }

  IconData iconOf(String type) {
    switch (type) {
      case 'application':
        return Icons.description_outlined;
      case 'interview':
        return Icons.event_available_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color colorOf(String type) {
    switch (type) {
      case 'application':
        return primary;
      case 'interview':
        return secondary;
      default:
        return const Color(0xFF885500);
    }
  }

  Widget buildCard(Map<String, dynamic> n) {
    final unread = n['isRead'] != true;
    final color = colorOf(n['type'].toString());
    final body = (n['body'] ?? '').toString();

    return Dismissible(
      key: ValueKey('notification-${n['id']}'),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFBA1A1A),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFBA1A1A),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => deleteItem(n),
      child: InkWell(
        onTap: () => openItem(n),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: unread ? const Color(0xFFEEF0FF) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: unread ? primary.withOpacity(0.18) : const Color(0xFFEEEEF4),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconOf(n['type'].toString()), color: color, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n['title'].toString(),
                            style: TextStyle(
                              color: textColor,
                              fontSize: 13,
                              fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    if (body.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        body,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 11.5,
                          height: 1.6,
                        ),
                      ),
                    ],
                    const SizedBox(height: 7),
                    Text(
                      n['timeAgo'].toString(),
                      style: const TextStyle(color: muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: load, child: const Text('إعادة المحاولة')),
            ],
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => load(silent: true),
        child: ListView(
          children: const [
            SizedBox(height: 140),
            Icon(Icons.notifications_off_outlined, size: 56, color: Color(0xFFC7C4D8)),
            SizedBox(height: 14),
            Center(
              child: Text(
                'لا توجد إشعارات حتى الآن',
                style: TextStyle(color: muted, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: 6),
            Center(
              child: Text(
                'ستظهر هنا تحديثات الطلبات والمقابلات',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => load(silent: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => buildCard(items[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: textColor,
          elevation: 0,
          centerTitle: true,
          title: Text(
            unreadCount > 0 ? 'الإشعارات ($unreadCount)' : 'الإشعارات',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          actions: [
            TextButton(
              onPressed: unreadCount > 0 ? markAllRead : null,
              child: const Text('قراءة الكل', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        body: buildBody(),
      ),
    );
  }
}
