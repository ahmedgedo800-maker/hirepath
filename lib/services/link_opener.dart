import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// يفتح رابط (اجتماع Meet/Zoom...) في المتصفح أو التطبيق المناسب.
/// لو تعذّر الفتح ينسخ الرابط ويعرض رسالة.
Future<void> openLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url.trim());
  var opened = false;

  if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
  }
  if (opened) return;

  await Clipboard.setData(ClipboardData(text: url));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          'تعذّر فتح الرابط تلقائياً، تم نسخه: $url',
          textDirection: TextDirection.rtl,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
}
