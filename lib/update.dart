import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'core.dart';
import 'repo.dart';

class Upd {
  final int n;
  final String url, notes;
  Upd(this.n, this.url, this.notes);

  static Future<Upd?> latest() async {
    if (repoSlug.isEmpty) return null;
    final r = await http
        .get(Uri.https('api.github.com', '/repos/$repoSlug/releases/latest'),
            headers: {'Accept': 'application/vnd.github+json', 'User-Agent': 'Salati-App'})
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return null;
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map;
    final m = RegExp(r'(\d+)').firstMatch((j['tag_name'] ?? '') as String);
    final n = m == null ? null : int.tryParse(m.group(1)!);
    if (n == null) return null;
    String url = (j['html_url'] ?? '') as String;
    for (final a in ((j['assets'] as List?) ?? [])) {
      final name = (a['name'] ?? '') as String;
      if (name.toLowerCase().endsWith('.apk')) {
        url = (a['browser_download_url'] ?? url) as String;
        break;
      }
    }
    var notes = ((j['body'] ?? '') as String).trim();
    if (notes.length > 300) notes = '${notes.substring(0, 300)}...';
    return Upd(n, url, notes);
  }

  static void _snack(BuildContext c, String m) {
    if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
  }

  static Future<void> checkAndPrompt(BuildContext context, {bool manual = false}) async {
    if (repoSlug.isEmpty) {
      if (manual) _snack(context, tr('upd_fail'));
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!manual && now - DB.geti('upd_last') < 10 * 60 * 1000) return;
    await DB.set('upd_last', now);
    Upd? u;
    try {
      u = await latest();
    } catch (_) {
      u = null;
    }
    if (!context.mounted) return;
    if (u == null) {
      if (manual) _snack(context, tr('upd_fail'));
      return;
    }
    if (u.n <= buildNumber) {
      if (manual) _snack(context, tr('upd_latest'));
      return;
    }
    final info = u;
    // إذا رفض المستخدم نفس الإصدار قبل أقل من 12 ساعة لا نسأله مرة أخرى (إلا من زر التحقق اليدوي)
    if (!manual && DB.geti('upd_dec_n') == info.n && now - DB.geti('upd_dec_at') < 12 * 3600 * 1000) return;
    final yes = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.system_update, color: gold, size: 40),
        title: Text(tr('upd_title'), textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${tr('upd_body')}  (v${info.n})', style: const TextStyle(fontWeight: FontWeight.w600)),
          if (info.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(info.notes, style: const TextStyle(fontSize: 12))),
          const SizedBox(height: 14),
          Text(tr('upd_ask')),
        ]),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('upd_no'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('upd_yes'))),
        ],
      ),
    );
    if (yes == true) {
      await launchUrl(Uri.parse(info.url), mode: LaunchMode.externalApplication);
    } else {
      await DB.set('upd_dec_n', info.n);
      await DB.set('upd_dec_at', now);
    }
  }
}
