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
    if (!manual && now - DB.geti('upd_last') < 6 * 3600 * 1000) return;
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
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.system_update, color: gold, size: 36),
        title: Text(tr('upd_title')),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${tr('upd_body')}  (v${info.n})'),
          if (info.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(info.notes, style: const TextStyle(fontSize: 12))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('later'))),
          FilledButton(
            onPressed: () {
              Navigator.pop(c);
              launchUrl(Uri.parse(info.url), mode: LaunchMode.externalApplication);
            },
            child: Text(tr('upd_now')),
          ),
        ],
      ),
    );
  }
}
