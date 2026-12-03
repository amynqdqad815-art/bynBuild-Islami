import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'core.dart';

typedef Row_ = Map<String, Object?>;

String surahTitle(Row_ s) => app.lang == 'fr' ? '${s['n']}. ${s['en']}' : (s['name'] as String);

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});
  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  bool? ready;
  bool dl = false;
  String? err;
  List<Row_> sur = [];
  List<Row_> hits = [];
  String q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Quran.ready();
    final s = r ? await DB.db.query('surah', orderBy: 'n') : <Row_>[];
    if (!mounted) return;
    setState(() {
      ready = r;
      sur = s;
    });
  }

  Future<void> _download() async {
    setState(() {
      dl = true;
      err = null;
    });
    try {
      await Quran.download();
      await _load();
    } catch (_) {
      err = tr('dl_fail');
    }
    if (mounted) setState(() => dl = false);
  }

  Future<void> _changed(String v) async {
    final t = v.trim();
    setState(() => q = t);
    final nq = norm(t);
    List<Row_> h = [];
    if (nq.length >= 3) {
      h = await DB.db.rawQuery('SELECT g, s, n, text FROM ayah WHERE norm LIKE ? ORDER BY g LIMIT 50', ['%$nq%']);
    }
    if (mounted && q == t) setState(() => hits = h);
  }

  List<Row_> get _filtered {
    if (q.isEmpty) return sur;
    final nq = norm(q).toLowerCase();
    return sur
        .where((s) =>
            norm(s['name'] as String).contains(nq) ||
            (s['en'] as String).toLowerCase().contains(nq) ||
            '${s['n']}' == q)
        .toList();
  }

  void _open(int s, [int start = 0]) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SurahPage(s: sur[s - 1], start: start))).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (ready == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (ready == false) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('📖', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 12),
            Text(tr('dl_title'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(tr('dl_desc'), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (dl) ...[const LinearProgressIndicator(), const SizedBox(height: 8), Text(tr('dl_wait'))] else
              FilledButton.icon(onPressed: _download, icon: const Icon(Icons.download), label: Text(tr('dl_btn'))),
            if (err != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(err!, style: const TextStyle(color: Colors.redAccent))),
          ]),
        ),
      );
    } else {
      final f = _filtered;
      final cs = DB.geti('q_s');
      final ca = DB.geti('q_a', 1);
      body = Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: _changed,
            decoration: InputDecoration(
              hintText: tr('search'),
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        Expanded(
          child: ListView(children: [
            if (q.isEmpty && cs > 0 && cs <= sur.length)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: const Icon(Icons.bookmark, color: gold),
                  title: Text(tr('cont')),
                  subtitle: Text('${surahTitle(sur[cs - 1])} • ${app.lang == 'fr' ? ca : arNum(ca)}'),
                  onTap: () => _open(cs, ca),
                ),
              ),
            for (final s in f)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: gold.withOpacity(.2),
                  child: Text(app.lang == 'fr' ? '${s['n']}' : arNum(s['n'] as int), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                title: Text(surahTitle(s), style: const TextStyle(fontSize: 18)),
                subtitle: Text('${s['type'] == 'Meccan' ? tr('makki') : tr('madani')} • ${s['cnt']} ${tr('ayat')}'),
                onTap: () => _open(s['n'] as int),
              ),
            if (hits.isNotEmpty) const Divider(),
            for (final h in hits)
              ListTile(
                title: Text(h['text'] as String, maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 18)),
                subtitle: Text('${surahTitle(sur[(h['s'] as int) - 1])} : ${h['n']}'),
                onTap: () => _open(h['s'] as int, h['n'] as int),
              ),
          ]),
        ),
      ]);
    }
    return Scaffold(appBar: AppBar(title: Text('📖 ${tr('quran')}')), body: body);
  }
}

class SurahPage extends StatefulWidget {
  final Row_ s;
  final int start;
  const SurahPage({super.key, required this.s, this.start = 0});
  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  List<Row_> ay = [];
  final ctrl = ItemScrollController();
  final pos = ItemPositionsListener.create();
  AudioPlayer? pl;
  int playing = -1;
  bool isPlaying = false;
  int _last = -1;
  late String rec = app.reciter;

  int get sn => widget.s['n'] as int;

  @override
  void initState() {
    super.initState();
    _load();
    pos.itemPositions.addListener(_save);
  }

  @override
  void dispose() {
    pos.itemPositions.removeListener(_save);
    pl?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final r = await DB.db.query('ayah', where: 's=?', whereArgs: [sn], orderBy: 'n');
    if (!mounted) return;
    setState(() => ay = r);
    if (widget.start > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ctrl.isAttached) ctrl.jumpTo(index: min(widget.start, ay.length));
      });
    }
  }

  void _save() {
    final p = pos.itemPositions.value.where((e) => e.itemTrailingEdge > 0).toList();
    if (p.isEmpty) return;
    final first = p.map((e) => e.index).reduce(min);
    if (first == _last) return;
    _last = first;
    DB.set('q_s', sn);
    DB.set('q_a', max(1, first));
  }

  Future<void> _play(int idx) async {
    try {
      if (pl == null) {
        pl = AudioPlayer();
        pl!.currentIndexStream.listen((i) {
          if (i == null || !mounted) return;
          setState(() => playing = i);
          if (ctrl.isAttached) ctrl.scrollTo(index: i + 1, duration: const Duration(milliseconds: 400), alignment: .15);
        });
        pl!.playerStateStream.listen((st) {
          if (!mounted) return;
          setState(() {
            isPlaying = st.playing && st.processingState != ProcessingState.completed;
            if (st.processingState == ProcessingState.completed) playing = -1;
          });
        });
      }
      final src = ConcatenatingAudioSource(children: [
        for (final a in ay) AudioSource.uri(Uri.parse('https://cdn.islamic.network/quran/audio/128/$rec/${a['g']}.mp3')),
      ]);
      await pl!.setAudioSource(src, initialIndex: idx);
      pl!.play();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('audio_fail'))));
    }
  }

  void _toggle() {
    if (pl != null && isPlaying) {
      pl!.pause();
    } else if (pl != null && playing >= 0) {
      pl!.play();
    } else {
      final p = pos.itemPositions.value.where((e) => e.itemTrailingEdge > 0).toList();
      final first = p.isEmpty ? 1 : p.map((e) => e.index).reduce(min);
      _play(max(0, first - 1));
    }
  }

  Widget _item(int i) {
    if (i == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: gold.withOpacity(.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: gold)),
            child: Text(widget.s['name'] as String, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          ),
          if (sn != 1 && sn != 9)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 26)),
            ),
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(tr('tap_listen'), style: const TextStyle(fontSize: 11))),
        ]),
      );
    }
    final a = ay[i - 1];
    final on = playing == i - 1;
    return InkWell(
      onTap: () => _play(i - 1),
      child: Container(
        color: on ? gold.withOpacity(.18) : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: '${a['text']} '),
            TextSpan(text: '﴿${arNum(a['n'] as int)}﴾', style: const TextStyle(color: gold)),
          ]),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(fontSize: app.qSize, height: 2.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(surahTitle(widget.s)),
        actions: [
          IconButton(icon: const Icon(Icons.text_decrease), onPressed: () => app.set('qsize', max(18.0, app.qSize - 2))),
          IconButton(icon: const Icon(Icons.text_increase), onPressed: () => app.set('qsize', min(46.0, app.qSize + 2))),
          PopupMenuButton<String>(
            icon: const Icon(Icons.record_voice_over),
            tooltip: tr('reciter'),
            onSelected: (v) {
              rec = v;
              app.set('reciter', v);
              if (pl != null) {
                pl!.stop();
                playing = -1;
              }
              setState(() {});
            },
            itemBuilder: (_) => [
              for (final e in reciters.entries)
                CheckedPopupMenuItem(value: e.key, checked: e.key == rec, child: Text(app.lang == 'fr' ? e.value[1] : e.value[0])),
            ],
          ),
          IconButton(icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle), iconSize: 30, onPressed: ay.isEmpty ? null : _toggle),
        ],
      ),
      body: ay.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ScrollablePositionedList.builder(
              itemScrollController: ctrl,
              itemPositionsListener: pos,
              itemCount: ay.length + 1,
              itemBuilder: (_, i) => _item(i),
            ),
    );
  }
}
