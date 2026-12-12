import 'package:flutter/material.dart';
import 'core.dart';
import 'countdown.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  DateTime? sel;

  void _go(int d) => setState(() => month = DateTime(month.year, month.month + d));

  void _showDay(DateTime g) {
    setState(() => sel = g);
    final fr = app.lang == 'fr';
    final n = DateTime.now();
    final diff = DateTime.utc(g.year, g.month, g.day).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
    final rel = diff == 0
        ? tr('today')
        : diff == 1
            ? tr('tomorrow')
            : diff == -1
                ? tr('yesterday')
                : diff > 0
                    ? tr('in_days').replaceAll('{n}', '$diff')
                    : tr('ago_days').replaceAll('{n}', '${-diff}');
    final h = hijriOf(g);
    final found = evs.where((e) => e.m == h[1] && e.d == h[2]).toList();
    final times = Svc.day(g);
    final dateStr = '${g.day} ${fr ? mFr[g.month - 1] : mAr[g.month - 1]} ${g.year}';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(fr ? wdFr[g.weekday - 1] : wdAr[g.weekday - 1], style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: gold)),
            const SizedBox(height: 4),
            Text(dateStr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            Text(hijriStr(g), style: const TextStyle(fontSize: 15, color: gold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(color: gold.withOpacity(.18), borderRadius: BorderRadius.circular(14)),
              child: Text(rel, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final e in found)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.nightlight_round, color: gold, size: 20),
                  const SizedBox(width: 6),
                  Flexible(child: Text(e.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
                ]),
              ),
            const Divider(height: 26),
            Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
              for (int i = 0; i < 6; i++)
                Container(
                  width: 96,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(color: gold.withOpacity(.10), borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withOpacity(.3))),
                  child: Column(children: [
                    Text(tr(pk[i]), style: const TextStyle(fontSize: 12)),
                    Directionality(textDirection: TextDirection.ltr, child: Text(hm(times[i]), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  ]),
                ),
            ]),
          ]),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() => sel = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final off = month.weekday % 7; // الأحد = 0
    final wd = fr ? ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'] : ['أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];
    final h1 = hijriOf(month);
    final h2 = hijriOf(DateTime(month.year, month.month, days));
    final hn = fr ? hmFr : hmAr;
    final hTitle = h1[1] == h2[1] ? '${hn[h1[1] - 1]} ${h1[0]}' : '${hn[h1[1] - 1]} – ${hn[h2[1] - 1]} ${h2[0]}';
    final rows = ((off + days) / 7).ceil();

    final up = <MapEntry<Ev, DateTime>>[];
    for (final e in evs) {
      final d = Svc.eventDate(e, today);
      if (d != null) up.add(MapEntry(e, d));
    }
    up.sort((a, b) => a.value.compareTo(b.value));

    return Scaffold(
      appBar: AppBar(title: Text('🗓 ${tr('calendar')}')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Row(children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _go(-1)),
          Expanded(
            child: Column(children: [
              Text('${fr ? mFr[month.month - 1] : mAr[month.month - 1]} ${month.year}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('$hTitle ${tr('hijri_ch')}', style: const TextStyle(color: gold, fontWeight: FontWeight.w600)),
            ]),
          ),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _go(1)),
        ]),
        const SizedBox(height: 8),
        Directionality(
          textDirection: fr ? TextDirection.ltr : TextDirection.rtl,
          child: Column(children: [
            Row(children: [for (final w in wd) Expanded(child: Center(child: Text(w, style: const TextStyle(fontSize: 12, color: gold))))]),
            const SizedBox(height: 4),
            for (int r = 0; r < rows; r++)
              Row(children: [
                for (int c = 0; c < 7; c++)
                  Expanded(child: _cell(r * 7 + c - off + 1, days, today)),
              ]),
          ]),
        ),
        const SizedBox(height: 18),
        Text(tr('upcoming'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        for (final e in up)
          if ((e.key.m == 9 && e.key.d == 1) || (e.key.m == 7 && e.key.d == 27))
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: CountdownCard(ev: e.key, date: e.value))
          else
            Card(
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: gold.withOpacity(.14), borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withOpacity(.7))),
                  child: Icon(evIcon(e.key), color: gold),
                ),
                title: Text(e.key.name),
                subtitle: Text('${gregStr(e.value)}\n${hijriStr(e.value)}'),
                isThreeLine: true,
                trailing: Text(_rem(e.value.difference(today).inDays), style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
              ),
            ),
        Padding(padding: const EdgeInsets.all(8), child: Text(fr ? 'Date hégirienne calculée (±1 jour selon l’observation). Ajustable dans les paramètres.' : 'التاريخ الهجري حسابي وقد يختلف بيوم حسب الرؤية، ويمكن تعديله من الإعدادات.', style: const TextStyle(fontSize: 11))),
      ]),
    );
  }

  String _rem(int d) => d == 0 ? tr('today') : (d == 1 ? tr('tomorrow') : '$d ${tr('days')}');

  Widget _cell(int day, int days, DateTime today) {
    if (day < 1 || day > days) return const SizedBox(height: 54);
    final g = DateTime(month.year, month.month, day);
    final h = hijriOf(g);
    final isToday = g == today;
    final isEv = evs.any((e) => e.m == h[1] && e.d == h[2]);
    final isFri = g.weekday == DateTime.friday;
    final isSel = sel != null && sel == g;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showDay(g),
      child: Container(
        height: 54,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSel ? gold.withOpacity(.5) : (isToday ? gold.withOpacity(.3) : null),
          borderRadius: BorderRadius.circular(10),
          border: isEv ? Border.all(color: gold, width: 1.5) : (isSel ? Border.all(color: gold, width: 2) : null),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$day', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isFri ? Colors.green : null)),
          Text('${h[2]}', style: const TextStyle(fontSize: 10, color: gold)),
        ]),
      ),
    );
  }
}
