import 'package:flutter/material.dart';
import 'core.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});
  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  Widget _sec(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
        child: Text(t, style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
      );

  void _kind(String k, bool on) {
    final cur = app.rrKinds.split(',').where((e) => e.isNotEmpty).toSet();
    if (on) {
      cur.add(k);
    } else if (cur.length > 1) {
      cur.remove(k);
    }
    app.set('rr_kinds', cur.join(','), resched: true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final kinds = app.rrKinds.split(',').toSet();
        return Scaffold(
          appBar: AppBar(title: Text('🔔 ${tr('reminders')}')),
          body: ListView(children: [
            _sec(tr('rr_title')),
            SwitchListTile(
              title: Text(tr('rr_title')),
              subtitle: Text(tr('rr_sub')),
              value: app.rrOn,
              onChanged: (v) => app.set('rr_on', v, resched: true),
            ),
            if (app.rrOn) ...[
              ListTile(
                title: Text(tr('rr_every')),
                subtitle: Wrap(spacing: 8, children: [
                  for (final m in const [30, 60, 120, 180])
                    ChoiceChip(
                      label: Text(m < 60 ? '$m ${tr('min_u')}' : '${m ~/ 60} ${tr('hours_u')}'),
                      selected: app.rrEvery == m,
                      onSelected: (_) => app.set('rr_every', m, resched: true),
                    ),
                ]),
              ),
              ListTile(
                title: Text(tr('rr_hours')),
                subtitle: Row(children: [
                  Text('${tr('rr_from')} '),
                  DropdownButton<int>(
                    value: app.rrFrom,
                    items: [for (int h = 0; h < 24; h++) DropdownMenuItem(value: h, child: Text('${two(h)}:00'))],
                    onChanged: (v) {
                      if (v != null) app.set('rr_from', v, resched: true);
                    },
                  ),
                  Text('   ${tr('rr_to')} '),
                  DropdownButton<int>(
                    value: app.rrTo,
                    items: [for (int h = 0; h < 24; h++) DropdownMenuItem(value: h, child: Text('${two(h)}:00'))],
                    onChanged: (v) {
                      if (v != null) app.set('rr_to', v, resched: true);
                    },
                  ),
                ]),
              ),
              ListTile(
                title: Text(tr('rr_kinds')),
                subtitle: Wrap(spacing: 8, children: [
                  for (final k in const ['dhikr', 'ayah', 'dua'])
                    FilterChip(label: Text(tr('k_$k')), selected: kinds.contains(k), onSelected: (v) => _kind(k, v)),
                ]),
              ),
              ListTile(
                title: Text(tr('rr_sound')),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'silent', label: Text(tr('snd_silent'))),
                      ButtonSegment(value: 'vibrate', label: Text(tr('snd_vibrate'))),
                      ButtonSegment(value: 'soft', label: Text(tr('snd_soft'))),
                    ],
                    selected: {app.rrSound},
                    onSelectionChanged: (s) => app.set('rr_sound', s.first, resched: true),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.notifications_active, color: gold),
                title: Text(tr('rr_preview')),
                onTap: () async {
                  await Notif.ask();
                  await Notif.previewReminder();
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('sent'))));
                },
              ),
            ],
            _sec(tr('ready_rm')),
            for (final k in const ['morning', 'evening', 'duha', 'qiyam', 'kahf', 'fast', 'wird'])
              SwitchListTile(title: Text(tr('rm_$k')), value: app.rm(k), onChanged: (v) => app.set('rm_$k', v, resched: true)),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.battery_alert, color: gold),
              title: Text(tr('battery_guide')),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BatteryGuidePage())),
            ),
            const SizedBox(height: 24),
          ]),
        );
      },
    );
  }
}

class BatteryGuidePage extends StatelessWidget {
  const BatteryGuidePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('battery_guide'))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Icon(Icons.battery_charging_full, color: gold, size: 56),
        const SizedBox(height: 10),
        Text(tr('bg_title'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Text(tr('bg_body'), style: const TextStyle(fontSize: 16, height: 1.9)),
      ]),
    );
  }
}
