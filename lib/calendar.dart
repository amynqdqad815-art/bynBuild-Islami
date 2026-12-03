import 'package:flutter/material.dart';
import 'core.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  void _go(int d) => setState(() => month = DateTime(month.year, month.month + d));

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
          Card(
            child: ListTile(
              leading: const Icon(Icons.nightlight_round, color: gold),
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
    return Container(
      height: 54,
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isToday ? gold.withOpacity(.3) : null,
        borderRadius: BorderRadius.circular(10),
        border: isEv ? Border.all(color: gold, width: 1.5) : null,
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('$day', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isFri ? Colors.green : null)),
        Text('${h[2]}', style: const TextStyle(fontSize: 10, color: gold)),
      ]),
    );
  }
}
