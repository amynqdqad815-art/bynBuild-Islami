import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'core.dart';

// ================= التلاوات بدون إنترنت =================
class DownloadsPage extends StatefulWidget {
  const DownloadsPage({super.key});
  @override
  State<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends State<DownloadsPage> {
  String rec = app.reciter;
  List<Row_> sur = [];
  final Map<int, List<int>> rng = {};
  final Map<int, bool> ok = {};
  int? busy;
  double prog = 0;
  bool all = false, cancel = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    cancel = true;
    super.dispose();
  }

  Future<void> _init() async {
    sur = await DB.db.query('surah', orderBy: 'n');
    final r = await DB.db.rawQuery('SELECT s, MIN(g) AS m, COUNT(*) AS c FROM ayah GROUP BY s');
    for (final x in r) {
      rng[x['s'] as int] = [x['m'] as int, x['c'] as int];
    }
    await _scan();
  }

  Future<void> _scan() async {
    final d = await Aud.dir(rec);
    for (final e in rng.entries) {
      ok[e.key] = Aud.ready(d, e.value[0], e.value[1]);
    }
    if (mounted) setState(() {});
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<bool> _dl(int n) async {
    final r = rng[n]!;
    setState(() {
      busy = n;
      prog = 0;
    });
    bool success = true;
    try {
      await Aud.downloadSurah(rec, r[0], r[1], onProgress: (d) {
        if (mounted) setState(() => prog = d / r[1]);
      }, cancelled: () => cancel);
    } catch (_) {
      success = false;
      if (mounted) _snack(tr('dl_fail'));
    }
    final d = await Aud.dir(rec);
    ok[n] = Aud.ready(d, r[0], r[1]);
    if (mounted) setState(() => busy = null);
    return success && !cancel;
  }

  Future<void> _dlAll() async {
    setState(() {
      all = true;
      cancel = false;
    });
    for (int n = 1; n <= 114; n++) {
      if (!mounted || cancel) break;
      if (ok[n] == true) continue;
      if (!await _dl(n)) break;
    }
    if (mounted) setState(() => all = false);
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final done = ok.values.where((e) => e).length;
    return Scaffold(
      appBar: AppBar(title: Text('⬇️ ${tr('offline')}')),
      body: sur.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('${tr('reciter')}: '),
                    Expanded(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: reciters.containsKey(rec) ? rec : 'ar.alafasy',
                        items: [for (final e in reciters.entries) DropdownMenuItem(value: e.key, child: Text(fr ? e.value[1] : e.value[0]))],
                        onChanged: busy != null
                            ? null
                            : (v) {
                                if (v == null) return;
                                rec = v;
                                app.set('reciter', v);
                                _scan();
                              },
                      ),
                    ),
                  ]),
                  Text('${tr('ready_off')}: $done / 114', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(tr('storage_note'), style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  all
                      ? FilledButton.icon(onPressed: () => setState(() => cancel = true), icon: const Icon(Icons.stop), label: Text(tr('dl_stop')))
                      : FilledButton.icon(onPressed: busy != null ? null : _dlAll, icon: const Icon(Icons.download), label: Text(tr('dl_all'))),
                ]),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: sur.length,
                  itemBuilder: (_, i) {
                    final s = sur[i];
                    final n = s['n'] as int;
                    final ready = ok[n] == true;
                    final isBusy = busy == n;
                    return ListTile(
                      leading: CircleAvatar(backgroundColor: gold.withOpacity(.2), child: Text('$n', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                      title: Text(fr ? '${s['en']}' : (s['name'] as String), style: const TextStyle(fontSize: 17)),
                      subtitle: isBusy ? LinearProgressIndicator(value: prog) : Text('${s['cnt']} ${tr('ayat')}'),
                      trailing: ready
                          ? IconButton(
                              icon: const Icon(Icons.check_circle, color: Colors.green),
                              tooltip: tr('del'),
                              onPressed: busy != null
                                  ? null
                                  : () async {
                                      await Aud.deleteSurah(rec, rng[n]![0], rng[n]![1]);
                                      await _scan();
                                    },
                            )
                          : IconButton(icon: const Icon(Icons.download, color: gold), onPressed: busy != null ? null : () => _dl(n)),
                    );
                  },
                ),
              ),
            ]),
    );
  }
}

// ================= مرئيات قرآنية =================
class VideosPage extends StatefulWidget {
  const VideosPage({super.key});
  @override
  State<VideosPage> createState() => _VideosPageState();
}

class _VideosPageState extends State<VideosPage> {
  List<String> files = [];

  @override
  void initState() {
    super.initState();
    _scan();
  }

  Future<void> _scan() async {
    try {
      final m = await AssetManifest.loadFromAssetBundle(rootBundle);
      final l = m.listAssets().where((a) {
        final x = a.toLowerCase();
        return a.startsWith('assets/videos/') && (x.endsWith('.mp4') || x.endsWith('.webm') || x.endsWith('.mkv'));
      }).toList()
        ..sort();
      if (mounted) setState(() => files = l);
    } catch (_) {}
  }

  String _pretty(String a) => a.split('/').last.replaceAll(RegExp(r'\.[A-Za-z0-9]+$'), '').replaceAll('_', ' ');

  Future<void> _yt(String q) async {
    await launchUrl(Uri.https('www.youtube.com', '/results', {'search_query': q}), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final searches = fr
        ? ['récitation du Coran', 'tafsir du Coran', 'histoires des prophètes', 'apprendre le tajwid']
        : ['تلاوات خاشعة من القرآن الكريم', 'تفسير القرآن الكريم', 'قصص الأنبياء', 'تعلم أحكام التجويد'];
    return Scaffold(
      appBar: AppBar(title: Text('🎬 ${tr('videos')}')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        if (files.isEmpty) Padding(padding: const EdgeInsets.all(8), child: Text(tr('no_videos'))),
        for (final f in files)
          Card(
            child: ListTile(
              leading: const Icon(Icons.play_circle_fill, color: gold, size: 36),
              title: Text(_pretty(f)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerPage(asset: f, title: _pretty(f)))),
            ),
          ),
        const SizedBox(height: 10),
        Text(tr('yt'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 6),
        for (final q in searches)
          Card(
            child: ListTile(
              leading: const Icon(Icons.smart_display, color: Colors.redAccent),
              title: Text(q),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _yt(q),
            ),
          ),
      ]),
    );
  }
}

class VideoPlayerPage extends StatefulWidget {
  final String asset, title;
  const VideoPlayerPage({super.key, required this.asset, required this.title});
  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late final VideoPlayerController c;
  bool ready = false, failed = false;

  @override
  void initState() {
    super.initState();
    c = VideoPlayerController.asset(widget.asset);
    c.initialize().then((_) {
      if (!mounted) return;
      setState(() => ready = true);
      c.play();
    }).catchError((_) {
      if (mounted) setState(() => failed = true);
    });
    c.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void _seek(int sec) {
    final p = c.value.position + Duration(seconds: sec);
    c.seekTo(p < Duration.zero ? Duration.zero : p);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.title)),
      body: failed
          ? Center(child: Text(tr('audio_fail'), style: const TextStyle(color: Colors.white)))
          : !ready
              ? const Center(child: CircularProgressIndicator())
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c)),
                  VideoProgressIndicator(c, allowScrubbing: true, colors: const VideoProgressColors(playedColor: gold)),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    IconButton(color: Colors.white, iconSize: 34, icon: const Icon(Icons.replay_10), onPressed: () => _seek(-10)),
                    IconButton(color: gold, iconSize: 52, icon: Icon(c.value.isPlaying ? Icons.pause_circle : Icons.play_circle), onPressed: () => c.value.isPlaying ? c.pause() : c.play()),
                    IconButton(color: Colors.white, iconSize: 34, icon: const Icon(Icons.forward_10), onPressed: () => _seek(10)),
                  ]),
                ]),
    );
  }
}

// ================= المساجد القريبة =================
class MosquesPage extends StatefulWidget {
  const MosquesPage({super.key});
  @override
  State<MosquesPage> createState() => _MosquesPageState();
}

class _MosquesPageState extends State<MosquesPage> {
  int radius = 2000;
  List<Map<String, Object>>? list;
  bool busy = true, err = false;

  @override
  void initState() {
    super.initState();
    _load(refreshGps: true);
  }

  Future<void> _load({bool refreshGps = false}) async {
    setState(() {
      busy = true;
      err = false;
    });
    try {
      if (refreshGps && app.gps) await Svc.refreshLocation();
      final r = await Geo.mosques(app.lat, app.lng, radius);
      if (mounted) setState(() => list = r);
    } catch (_) {
      if (mounted) setState(() => err = true);
    }
    if (mounted) setState(() => busy = false);
  }

  String _dist(double d) => d < 1000 ? '${d.round()} ${app.lang == 'fr' ? 'm' : 'م'}' : '${(d / 1000).toStringAsFixed(1)} km';

  Future<void> _go(double la, double lo) async {
    await launchUrl(Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '$la,$lo', 'travelmode': 'walking'}), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('🕌 ${tr('mosques')}'), actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: busy ? null : () => _load(refreshGps: true))]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Text('${tr('radius')}: '),
            for (final r in const [1000, 2000, 5000])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text('${r ~/ 1000} km'),
                  selected: radius == r,
                  onSelected: busy ? null : (_) {
                    setState(() => radius = r);
                    _load();
                  },
                ),
              ),
          ]),
        ),
        if (busy) const LinearProgressIndicator(),
        Expanded(
          child: err
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('dl_fail'), textAlign: TextAlign.center)))
              : (list != null && list!.isEmpty && !busy)
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('no_mosque'), textAlign: TextAlign.center)))
                  : ListView(children: [
                      for (final m in list ?? <Map<String, Object>>[])
                        ListTile(
                          leading: const Text('🕌', style: TextStyle(fontSize: 26)),
                          title: Text((m['name'] as String).isEmpty ? tr('mosque') : m['name'] as String),
                          subtitle: Text(_dist(m['d'] as double)),
                          trailing: IconButton(icon: const Icon(Icons.directions, color: gold), tooltip: tr('directions'), onPressed: () => _go(m['lat'] as double, m['lng'] as double)),
                          onTap: () => _go(m['lat'] as double, m['lng'] as double),
                        ),
                    ]),
        ),
        Padding(padding: const EdgeInsets.all(10), child: Text(tr('osm_note'), style: const TextStyle(fontSize: 11), textAlign: TextAlign.center)),
      ]),
    );
  }
}
