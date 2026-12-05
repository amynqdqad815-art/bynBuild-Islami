import 'package:flutter/material.dart';
import 'core.dart';

String _k(DateTime d) => 'trk_${d.year}${two(d.month)}${two(d.day)}';
int _mask(DateTime d) => DB.geti(_k(d));
int _bits(int m) {
  int n = 0;
  for (int i = 0; i < 5; i++) {
    if (m & (1 << i) != 0) n++;
  }
  return n;
}

const _order = [0, 2, 3, 4, 5];

class TrackerPage extends StatefulWidget {
  const TrackerPage({super.key});
  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  int _streak() {
    final now = DateTime.now();
    var d = DateTime(now.year, now.month, now.day);
    int n = 0;
    if (_mask(d) == 31) n++;
    d = DateTime(d.year, d.month, d.day - 1);
    while (_mask(d) == 31 && n < 3650) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  Future<void> _toggle(int bit) async {
    final now = DateTime.now();
    final d = DateTime(now.year, now.month, now.day);
    await DB.set(_k(d), _mask(d) ^ (1 << bit));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final m = _mask(today);
    final td = Svc.day(now);
    int monthDone = 0;
    for (int d = 1; d <= now.day; d++) {
      monthDone += _bits(_mask(DateTime(now.year, now.month, d)));
    }
    final monthPct = (monthDone * 100 / (now.day * 5)).round();
    final wd = fr ? ['L', 'M', 'M', 'J', 'V', 'S', 'D'] : ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];
    return Scaffold(
      appBar: AppBar(title: Text('✅ ${tr('tracker')}')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Row(children: [
          Expanded(child: _stat('🔥 ${_streak()}', tr('tr_streak'))),
          const SizedBox(width: 10),
          Expanded(child: _stat('$monthPct%', tr('tr_month'))),
        ]),
        const SizedBox(height: 14),
        Text(tr('tr_today'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 6),
        for (int b = 0; b < 5; b++)
          Card(
            child: CheckboxListTile(
              activeColor: gold,
              checkColor: Colors.black,
              value: m & (1 << b) != 0,
              onChanged: (_) => _toggle(b),
              secondary: Icon(picons[_order[b]], color: gold),
              title: Text(tr(pk[_order[b]]), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              subtitle: Directionality(textDirection: TextDirection.ltr, child: Text(hm(td[_order[b]]))),
            ),
          ),
        if (m == 31) Padding(padding: const EdgeInsets.all(8), child: Center(child: Text('🌟 ${tr('tr_done')}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)))),
        const SizedBox(height: 14),
        Text(tr('tr_week'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (int k = 6; k >= 0; k--)
            Builder(builder: (_) {
              final d = DateTime(now.year, now.month, now.day - k);
              final n = _bits(_mask(d));
              return Column(children: [
                Container(
                  width: 34,
                  height: 74,
                  alignment: Alignment.bottomCenter,
                  decoration: BoxDecoration(color: gold.withOpacity(.12), borderRadius: BorderRadius.circular(10)),
                  child: Container(
                    width: 34,
                    height: 74 * n / 5,
                    decoration: BoxDecoration(color: n == 5 ? Colors.green : gold, borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(wd[d.weekday - 1], style: const TextStyle(fontSize: 11)),
                Text('$n/5', style: const TextStyle(fontSize: 10, color: gold)),
              ]);
            }),
        ]),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            leading: const Icon(Icons.history, color: gold),
            title: Text(tr('tr_qada')),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: DB.geti('qada') > 0 ? () async { await DB.set('qada', DB.geti('qada') - 1); setState(() {}); } : null),
              Text('${DB.geti('qada')}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () async { await DB.set('qada', DB.geti('qada') + 1); setState(() {}); }),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _stat(String v, String l) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: gold.withOpacity(.12), borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withOpacity(.4))),
        child: Column(children: [
          Text(v, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: gold)),
          Text(l, style: const TextStyle(fontSize: 12)),
        ]),
      );
}
