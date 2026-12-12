import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'core.dart';
import 'reminders_page.dart';
import 'update.dart';
import 'repo.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  List<String> assets = [];
  final player = AudioPlayer();
  bool playing = false;
  bool dl = false;

  @override
  void initState() {
    super.initState();
    Notif.muezzins().then((l) {
      if (mounted) setState(() => assets = l);
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  String _pretty(String asset) => asset.split('/').last.replaceAll(RegExp(r'\.[A-Za-z0-9]+$'), '').replaceAll('_', ' ');

  Future<void> _preview() async {
    try {
      if (playing) {
        await player.stop();
        setState(() => playing = false);
        return;
      }
      final cur = assets.where((a) => Notif.rawName(a) == app.muezzin).toList();
      if (cur.isEmpty) return;
      await player.setAsset(cur.first);
      setState(() => playing = true);
      await player.play();
      if (mounted) setState(() => playing = false);
    } catch (_) {
      if (mounted) setState(() => playing = false);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Widget _sec(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(t, style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
      );

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final raws = assets.map(Notif.rawName).toList();
    final cur = raws.contains(app.muezzin) ? app.muezzin : (raws.isNotEmpty ? raws.first : '');
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text('⚙️ ${tr('settings')}')),
        body: ListView(children: [
          _sec(tr('sec_gen')),
          ListTile(
            title: Text(tr('lang')),
            trailing: SegmentedButton<String>(
              segments: const [ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'fr', label: Text('Français'))],
              selected: {app.lang},
              onSelectionChanged: (s) => app.set('lang', s.first, resched: true),
            ),
          ),
          ListTile(
            title: Text(tr('theme')),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(spacing: 8, children: [
                for (final t in const ['green', 'dark', 'light', 'ramadan'])
                  ChoiceChip(
                    avatar: CircleAvatar(radius: 9, backgroundColor: t == 'green' ? const Color(0xFF0B3D2E) : (t == 'dark' ? const Color(0xFF15171B) : (t == 'ramadan' ? const Color(0xFF4A2F8A) : Colors.white))),
                    label: Text(tr('th_$t')),
                    selected: app.theme == t,
                    onSelected: (_) => app.set('theme', t),
                  ),
              ]),
            ),
          ),
          SwitchListTile(title: Text(tr('ram_auto')), value: app.ramadanAuto, onChanged: (v) => app.set('ram_auto', v)),
          ListTile(
            leading: const Icon(Icons.system_update, color: gold),
            title: Text(tr('upd_check')),
            subtitle: Text('${tr('version')} 1.5.1 ($buildNumber)'),
            onTap: () => Upd.checkAndPrompt(context, manual: true),
          ),
          _sec(tr('sec_loc')),
          SwitchListTile(
            title: Text(tr('use_gps')),
            value: app.gps,
            onChanged: (v) async {
              await app.set('gps', v);
              if (v) {
                await app.set('custom', false);
                final e = await Svc.refreshLocation();
                if (e != null) _snack(tr(e));
              } else if (app.custom) {
                await app.setLoc(app.cLat, app.cLng);
              } else {
                await app.setWilaya(app.wilaya);
              }
            },
          ),
          if (app.gps)
            ListTile(
              leading: const Icon(Icons.my_location, color: gold),
              title: Text(tr('refresh')),
              subtitle: Text(app.placeLabel.replaceAll('📍 ', '')),
              onTap: () async {
                final e = await Svc.refreshLocation();
                _snack(e == null ? tr('loc_ok') : tr(e));
              },
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.location_city, color: gold),
              title: Text(tr('find_city')),
              subtitle: Text(app.custom ? app.cName : '${tr('cur_loc')}: ${app.placeLabel}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CitySearchPage())),
            ),
            ListTile(
              leading: const Icon(Icons.holiday_village, color: gold),
              title: Text(tr('pick_comm')),
              subtitle: Text('${tr('comm_sub')}: ${fr ? wilayas[app.wilaya].fr : wilayas[app.wilaya].ar}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CommunePage(w: app.wilaya))),
            ),
            ListTile(
              title: Text(tr('city')),
              trailing: DropdownButton<int>(
                value: app.wilaya,
                items: [for (int i = 0; i < wilayas.length; i++) DropdownMenuItem(value: i, child: Text('${i + 1} - ${fr ? wilayas[i].fr : wilayas[i].ar}'))],
                onChanged: (v) {
                  if (v != null) app.setWilaya(v);
                },
              ),
            ),
          ],
          ListTile(
            title: Text(tr('method')),
            subtitle: DropdownButton<String>(
              isExpanded: true,
              value: methods.contains(app.method) ? app.method : 'algeria',
              items: [for (final m in methods) DropdownMenuItem(value: m, child: Text(tr('m_$m')))],
              onChanged: (v) {
                if (v != null) app.set('method', v, resched: true);
              },
            ),
          ),
          ListTile(
            title: Text(tr('madhab')),
            trailing: SegmentedButton<bool>(
              segments: [ButtonSegment(value: false, label: Text(fr ? '1x' : 'الجمهور')), ButtonSegment(value: true, label: Text(fr ? '2x' : 'الحنفي'))],
              selected: {app.hanafi},
              onSelectionChanged: (s) => app.set('hanafi', s.first, resched: true),
            ),
          ),
          ListTile(
            title: Text(tr('hadj')),
            subtitle: Text(hijriStr(DateTime.now())),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: app.hAdj > -2 ? () => app.set('hadj', app.hAdj - 1, resched: true) : null),
              Text('${app.hAdj}', style: const TextStyle(fontSize: 16)),
              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: app.hAdj < 2 ? () => app.set('hadj', app.hAdj + 1, resched: true) : null),
            ]),
          ),
          _sec(tr('sec_adhan')),
          if (assets.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: Text(tr('no_files'), style: const TextStyle(fontSize: 12)))
          else
            ListTile(
              title: Text(tr('muezzin')),
              subtitle: DropdownButton<String>(
                isExpanded: true,
                value: cur,
                items: [
                  for (final a in assets) DropdownMenuItem(value: Notif.rawName(a), child: Text(_pretty(a))),
                ],
                onChanged: (v) {
                  if (v != null) app.set('muezzin', v, resched: true);
                },
              ),
              trailing: IconButton(
                icon: Icon(playing ? Icons.stop_circle : Icons.play_circle, color: gold, size: 32),
                tooltip: playing ? tr('stop') : tr('preview'),
                onPressed: cur.isEmpty ? null : _preview,
              ),
            ),
          ListTile(title: Text(tr('per'), style: const TextStyle(fontWeight: FontWeight.w600))),
          for (final i in const [0, 2, 3, 4, 5])
            SwitchListTile(dense: true, title: Text(tr(pk[i])), value: app.adhanOn(i), onChanged: (v) => app.set('adhan$i', v, resched: true)),
          ListTile(
            title: Text(tr('pre')),
            trailing: DropdownButton<int>(
              value: const [0, 5, 10, 15, 20, 30].contains(app.preMin) ? app.preMin : 10,
              items: [for (final m in const [0, 5, 10, 15, 20, 30]) DropdownMenuItem(value: m, child: Text(m == 0 ? tr('off') : '$m ${tr('min')}'))],
              onChanged: (v) {
                if (v != null) app.set('pre', v, resched: true);
              },
            ),
          ),
          SwitchListTile(title: Text(tr('ev_n')), value: app.events, onChanged: (v) => app.set('events', v, resched: true)),
          SwitchListTile(title: Text(tr('inapp')), subtitle: Text(tr('inapp_sub')), value: app.adhanInApp, onChanged: (v) => app.set('adhan_inapp', v)),
          ListTile(
            title: Text(tr('iqama')),
            trailing: DropdownButton<int>(
              value: const [0, 5, 10, 15, 20, 25, 30].contains(app.iqama) ? app.iqama : 0,
              items: [for (final m in const [0, 5, 10, 15, 20, 25, 30]) DropdownMenuItem(value: m, child: Text(m == 0 ? tr('off') : '$m ${tr('min')}'))],
              onChanged: (v) {
                if (v != null) app.set('iqama', v, resched: true);
              },
            ),
          ),
          if (assets.isNotEmpty)
            ListTile(
              title: Text(tr('fajr_snd')),
              subtitle: DropdownButton<String>(
                isExpanded: true,
                value: raws.contains(app.fajrSound) ? app.fajrSound : '',
                items: [
                  DropdownMenuItem(value: '', child: Text(tr('same_snd'))),
                  for (final a in assets) DropdownMenuItem(value: Notif.rawName(a), child: Text(_pretty(a))),
                ],
                onChanged: (v) {
                  if (v != null) app.set('muezzin_fajr', v, resched: true);
                },
              ),
            ),
          ListTile(title: Text(tr('off_title'), style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(tr('off_sub'))),
          for (int i = 0; i < 6; i++)
            ListTile(
              dense: true,
              title: Text(tr(pk[i])),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: app.off(i) > -30 ? () => app.set('off$i', app.off(i) - 1, resched: true) : null),
                SizedBox(width: 38, child: Text('${app.off(i) > 0 ? '+' : ''}${app.off(i)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: app.off(i) < 30 ? () => app.set('off$i', app.off(i) + 1, resched: true) : null),
              ]),
            ),
          ListTile(
            leading: const Icon(Icons.notifications_paused, color: gold),
            title: Text(tr('reminders')),
            subtitle: Text(tr('rr_sub')),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersPage())),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active, color: gold),
            title: Text(tr('test')),
            onTap: () async {
              await Notif.ask();
              await Notif.test();
              _snack(tr('sent'));
            },
          ),
          Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: Text(tr('battery'), style: const TextStyle(fontSize: 12))),
          _sec(tr('sec_quran')),
          ListTile(
            title: Text(tr('qsize')),
            subtitle: Slider(value: app.qSize.clamp(18, 46).toDouble(), min: 18, max: 46, divisions: 14, label: '${app.qSize.round()}', onChanged: (v) => app.set('qsize', v)),
          ),
          ListTile(
            title: Text(tr('reciter')),
            trailing: DropdownButton<String>(
              value: reciters.containsKey(app.reciter) ? app.reciter : 'ar.alafasy',
              items: [for (final e in reciters.entries) DropdownMenuItem(value: e.key, child: Text(fr ? e.value[1] : e.value[0]))],
              onChanged: (v) {
                if (v != null) app.set('reciter', v);
              },
            ),
          ),
          ListTile(
            leading: dl ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.download, color: gold),
            title: Text(tr('redl')),
            onTap: dl
                ? null
                : () async {
                    setState(() => dl = true);
                    try {
                      await Quran.download();
                      _snack('✓');
                    } catch (_) {
                      _snack(tr('dl_fail'));
                    }
                    if (mounted) setState(() => dl = false);
                  },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: gold),
            title: Text(tr('about')),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: tr('app'),
              applicationVersion: '1.5.1 ($buildNumber)',
              applicationIcon: const Text('🕌', style: TextStyle(fontSize: 36)),
              children: [Text(tr('about_t'))],
            ),
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }
}

class CitySearchPage extends StatefulWidget {
  const CitySearchPage({super.key});
  @override
  State<CitySearchPage> createState() => _CitySearchPageState();
}

class _CitySearchPageState extends State<CitySearchPage> {
  final tc = TextEditingController();
  List<Map<String, Object>> res = [];
  bool busy = false;
  String? msg;

  @override
  void dispose() {
    tc.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final q = tc.text.trim();
    if (q.length < 2) return;
    setState(() {
      busy = true;
      msg = null;
    });
    try {
      final r = await Geo.search(q);
      if (mounted) {
        setState(() {
          res = r;
          if (r.isEmpty) msg = tr('no_res');
        });
      }
    } catch (_) {
      if (mounted) setState(() => msg = tr('dl_fail'));
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('find_city'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: tc,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _go(),
            decoration: InputDecoration(
              hintText: tr('find_hint'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _go),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text(tr('net_need'), style: const TextStyle(fontSize: 12))),
        if (busy) const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator()),
        if (msg != null) Padding(padding: const EdgeInsets.all(12), child: Text(msg!)),
        Expanded(
          child: ListView(children: [
            for (final r in res)
              ListTile(
                leading: const Icon(Icons.location_city, color: gold),
                title: Text(r['name'] as String),
                subtitle: Text('${(r['lat'] as double).toStringAsFixed(3)}, ${(r['lng'] as double).toStringAsFixed(3)}'),
                onTap: () async {
                  await app.setCustom(r['name'] as String, r['lat'] as double, r['lng'] as double);
                  if (mounted) Navigator.pop(context);
                },
              ),
          ]),
        ),
      ]),
    );
  }
}

class CommunePage extends StatefulWidget {
  final int w;
  const CommunePage({super.key, required this.w});
  @override
  State<CommunePage> createState() => _CommunePageState();
}

class _CommunePageState extends State<CommunePage> {
  List<Map<String, Object>>? all;
  bool err = false;
  String q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      all = null;
      err = false;
    });
    try {
      final r = await Geo.communes(widget.w);
      if (mounted) setState(() => all = r);
    } catch (_) {
      if (mounted) setState(() => err = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final wn = fr ? wilayas[widget.w].fr : wilayas[widget.w].ar;
    final list = (all ?? []).where((e) => q.isEmpty || (e['name'] as String).toLowerCase().contains(q.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: Text('${tr('pick_comm')} • $wn')),
      body: err
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(tr('dl_fail'), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: Text(tr('dl_btn'))),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CitySearchPage())), child: Text(tr('find_city'))),
            ])))
          : all == null
              ? const Center(child: CircularProgressIndicator())
              : Column(children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      onChanged: (v) => setState(() => q = v.trim()),
                      decoration: InputDecoration(hintText: '${tr('filter')} (${all!.length})', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                  if (all!.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(children: [
                        Text(tr('no_res'), textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CitySearchPage())), child: Text(tr('find_city'))),
                      ]),
                    ),
                  Expanded(
                    child: ListView(children: [
                      for (final e in list)
                        ListTile(
                          leading: const Icon(Icons.location_city, color: gold),
                          title: Text(e['name'] as String),
                          onTap: () async {
                            await app.setCustom('${e['name']}، $wn', e['lat'] as double, e['lng'] as double);
                            if (mounted) Navigator.pop(context);
                          },
                        ),
                    ]),
                  ),
                ]),
    );
  }
}
