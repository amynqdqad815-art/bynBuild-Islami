import 'dart:math';
import 'package:flutter/material.dart';
import 'core.dart';
import 'quran.dart';

String _iso(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

class KhatmaPage extends StatefulWidget {
  const KhatmaPage({super.key});
  @override
  State<KhatmaPage> createState() => _KhatmaPageState();
}

class _KhatmaPageState extends State<KhatmaPage> {
  bool? ready;
  int page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Quran.ready() || await Quran.fromAsset();
    int p = 0;
    if (r) {
      final s = DB.geti('q_s');
      if (s > 0) {
        final x = await DB.db.query('ayah', columns: ['page'], where: 's=? AND n=?', whereArgs: [s, DB.geti('q_a', 1)]);
        if (x.isNotEmpty) p = x.first['page'] as int;
      }
    }
    if (mounted) {
      setState(() {
        ready = r;
        page = p;
      });
    }
  }

  Future<void> _start(int days) async {
    await DB.set('kh_days', days);
    await DB.set('kh_start', _iso(DateTime.now()));
    await DB.set('kh_base', page);
    if (mounted) setState(() {});
  }

  Future<void> _reset() async {
    await DB.set('kh_days', 0);
    if (mounted) setState(() {});
  }

  Future<void> _continue() async {
    final s = DB.geti('q_s', 1);
    final r = await DB.db.query('surah', where: 'n=?', whereArgs: [s == 0 ? 1 : s]);
    if (!mounted || r.isEmpty) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => SurahPage(s: r.first, start: DB.geti('q_a', 1))));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final days = DB.geti('kh_days');
    Widget body;
    if (ready == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (ready == false) {
      body = Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('kh_need'), textAlign: TextAlign.center)));
    } else if (days == 0) {
      body = ListView(padding: const EdgeInsets.all(20), children: [
        const Center(child: Text('📖', style: TextStyle(fontSize: 60))),
        const SizedBox(height: 10),
        Center(child: Text(tr('kh_choose'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        const SizedBox(height: 16),
        for (final d in const [15, 30, 60, 90])
          Card(
            child: ListTile(
              leading: const Icon(Icons.flag, color: gold),
              title: Text('$d ${tr('kh_days')}', style: const TextStyle(fontSize: 18)),
              subtitle: Text('≈ ${(604 / d).ceil()} ${tr('page')}/${app.lang == 'fr' ? 'jour' : 'يوم'}'),
              onTap: () => _start(d),
            ),
          ),
      ]);
    } else {
      final start = DateTime.tryParse(DB.get('kh_start')) ?? DateTime.now();
      final base = DB.geti('kh_base');
      final now = DateTime.now();
      final elapsed = max(0, DateTime(now.year, now.month, now.day).difference(DateTime(start.year, start.month, start.day)).inDays);
      int expected(int e) => min(604, base + ((604 - base) * (e + 1) / days).ceil());
      final target = expected(elapsed);
      final prev = elapsed == 0 ? base : expected(elapsed - 1);
      final left = max(0, days - elapsed - 1);
      final finished = page >= 604;
      final okToday = page >= target;
      body = ListView(padding: const EdgeInsets.all(18), children: [
        Center(
          child: SizedBox(
            width: 170,
            height: 170,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(width: 170, height: 170, child: CircularProgressIndicator(value: page / 604, strokeWidth: 12, color: gold, backgroundColor: gold.withOpacity(.2))),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(page * 100 / 604).round()}%', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: gold)),
                Text('$page ${tr('of604')}', style: const TextStyle(fontSize: 12)),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        if (finished)
          Center(child: Text(tr('kh_done'), style: const TextStyle(fontSize: 20, color: gold, fontWeight: FontWeight.bold)))
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text(tr('kh_today'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(tr('kh_pages').replaceAll('{a}', '${min(604, prev + 1)}').replaceAll('{b}', '$target'), style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                Text(okToday ? tr('kh_ok') : tr('kh_remain').replaceAll('{n}', '${target - page}'), style: TextStyle(color: okToday ? Colors.green : null, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(tr('kh_left').replaceAll('{n}', '$left'), style: const TextStyle(fontSize: 12)),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _continue, icon: const Icon(Icons.menu_book), label: Text(tr('kh_cont'))),
        const SizedBox(height: 8),
        TextButton(onPressed: _reset, child: Text(tr('kh_reset'))),
      ]);
    }
    return Scaffold(appBar: AppBar(title: Text('🏁 ${tr('khatma')}')), body: body);
  }
}
