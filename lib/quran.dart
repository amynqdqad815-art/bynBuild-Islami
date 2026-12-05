import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:sqflite/sqflite.dart';
import 'core.dart';
import 'media.dart';

const qFont = 'AmiriQuran';
String nn(int n) => app.lang == 'fr' ? '$n' : arNum(n);
String surahTitle(Row_ s) => app.lang == 'fr' ? '${s['n']}. ${s['en']}' : (s['name'] as String);

Widget numBadge(int n) => SizedBox(
      width: 44,
      height: 44,
      child: Stack(alignment: Alignment.center, children: [
        Transform.rotate(
          angle: pi / 4,
          child: Container(width: 30, height: 30, decoration: BoxDecoration(border: Border.all(color: gold, width: 1.6), borderRadius: BorderRadius.circular(6), color: gold.withOpacity(.12))),
        ),
        Text(nn(n), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ]),
    );

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});
  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  bool? ready;
  bool dl = false;
  String? err;
  List<Row_> sur = [], juz = [], bms = [], hits = [];
  String q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Quran.ready() || await Quran.fromAsset();
    List<Row_> s = [], j = [], b = [];
    if (r) {
      s = await DB.db.query('surah', orderBy: 'n');
      j = await DB.db.rawQuery('SELECT a.juz AS juz, a.s AS s, a.n AS n FROM ayah a WHERE a.g IN (SELECT MIN(g) FROM ayah GROUP BY juz) ORDER BY a.juz');
      b = await DB.db.rawQuery('SELECT b.g AS g, b.s AS s, b.n AS n, a.text AS text FROM bookmark b JOIN ayah a ON a.g = b.g ORDER BY b.ts DESC');
    }
    if (!mounted) return;
    setState(() {
      ready = r;
      sur = s;
      juz = j;
      bms = b;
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
    return sur.where((s) => norm(s['name'] as String).contains(nq) || (s['en'] as String).toLowerCase().contains(nq) || '${s['n']}' == q).toList();
  }

  void _open(int s, [int start = 0]) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SurahPage(s: sur[s - 1], start: start))).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final actions = [
      IconButton(icon: const Icon(Icons.ondemand_video), tooltip: tr('videos'), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VideosPage()))),
      IconButton(icon: const Icon(Icons.download_for_offline), tooltip: tr('offline'), onPressed: ready == true ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DownloadsPage())) : null),
    ];
    if (ready == null) return Scaffold(appBar: AppBar(title: Text('📖 ${tr('quran')}')), body: const Center(child: CircularProgressIndicator()));
    if (ready == false) {
      return Scaffold(
        appBar: AppBar(title: Text('📖 ${tr('quran')}'), actions: actions),
        body: Center(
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
        ),
      );
    }
    final cs = DB.geti('q_s');
    final ca = DB.geti('q_a', 1);
    final f = _filtered;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('📖 ${tr('quran')}'),
          actions: actions,
          bottom: TabBar(
            indicatorColor: gold,
            labelColor: gold,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: tr('surahs')), Tab(text: tr('juzs')), Tab(text: tr('bookmarks'))],
          ),
        ),
        body: TabBarView(children: [
          // ---- السور ----
          Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: _changed,
                decoration: InputDecoration(hintText: tr('search'), prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
              ),
            ),
            Expanded(
              child: ListView(children: [
                if (q.isEmpty)
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ListTile(
                      leading: const Icon(Icons.download_for_offline, color: gold),
                      title: Text(tr('offline')),
                      subtitle: Text(tr('offline_hint')),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DownloadsPage())),
                    ),
                  ),
                if (q.isEmpty && cs > 0 && cs <= sur.length)
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ListTile(
                      leading: const Icon(Icons.bookmark, color: gold),
                      title: Text(tr('cont')),
                      subtitle: Text('${surahTitle(sur[cs - 1])} • ${nn(ca)}'),
                      onTap: () => _open(cs, ca),
                    ),
                  ),
                for (final s in f)
                  ListTile(
                    leading: numBadge(s['n'] as int),
                    title: Text(surahTitle(s), style: const TextStyle(fontSize: 20, fontFamily: qFont)),
                    subtitle: Text('${s['type'] == 'Meccan' ? tr('makki') : tr('madani')} • ${s['cnt']} ${tr('ayat')}'),
                    onTap: () => _open(s['n'] as int),
                  ),
                if (hits.isNotEmpty) const Divider(),
                for (final h in hits)
                  ListTile(
                    title: Text(h['text'] as String, maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 19, fontFamily: qFont)),
                    subtitle: Text('${surahTitle(sur[(h['s'] as int) - 1])} : ${h['n']}'),
                    onTap: () => _open(h['s'] as int, h['n'] as int),
                  ),
              ]),
            ),
          ]),
          // ---- الأجزاء ----
          ListView(children: [
            for (final j in juz)
              ListTile(
                leading: numBadge(j['juz'] as int),
                title: Text('${tr('juz')} ${nn(j['juz'] as int)}', style: const TextStyle(fontSize: 18)),
                subtitle: Text('${surahTitle(sur[(j['s'] as int) - 1])} : ${nn(j['n'] as int)}'),
                onTap: () => _open(j['s'] as int, j['n'] as int),
              ),
          ]),
          // ---- المفضلة ----
          bms.isEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(tr('no_bm'), textAlign: TextAlign.center)))
              : ListView(children: [
                  for (final b in bms)
                    Dismissible(
                      key: ValueKey(b['g']),
                      background: Container(color: Colors.red.withOpacity(.4)),
                      onDismissed: (_) async {
                        await DB.db.delete('bookmark', where: 'g=?', whereArgs: [b['g']]);
                        _load();
                      },
                      child: ListTile(
                        leading: const Icon(Icons.bookmark, color: gold),
                        title: Text(b['text'] as String, maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 19, fontFamily: qFont)),
                        subtitle: Text('${surahTitle(sur[(b['s'] as int) - 1])} : ${nn(b['n'] as int)}'),
                        onTap: () => _open(b['s'] as int, b['n'] as int),
                      ),
                    ),
                ]),
        ]),
      ),
    );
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
  List<List<int>> groups = [];
  List<int> a2g = [];
  final ctrl = ItemScrollController();
  final pos = ItemPositionsListener.create();
  final _rec = <int, TapGestureRecognizer>{};
  AudioPlayer? pl;
  int playing = -1, sel = -1, _last = -1;
  bool isPlaying = false, offline = false;
  double? dlProg;
  Map<int, String> taf = {};
  String get qtaf => DB.get('qtaf', '');
  late String rec = app.reciter;

  int get sn => widget.s['n'] as int;
  String get mode => DB.get('qmode', 'page');
  int get bg => DB.geti('qbg');
  int get first => ay.isEmpty ? 0 : ay.first['g'] as int;

  @override
  void initState() {
    super.initState();
    _load();
    pos.itemPositions.addListener(_save);
  }

  @override
  void dispose() {
    pos.itemPositions.removeListener(_save);
    for (final r in _rec.values) {
      r.dispose();
    }
    pl?.dispose();
    super.dispose();
  }

  void _group() {
    groups = [];
    a2g = List.filled(ay.length, 0);
    int? lp;
    for (int i = 0; i < ay.length; i++) {
      final pg = ay[i]['page'] as int;
      if (mode == 'verse' || pg != lp) {
        groups.add([]);
        lp = pg;
      }
      groups.last.add(i);
      a2g[i] = groups.length - 1;
    }
  }

  Future<void> _loadTaf() async {
    final ed = qtaf;
    if (ed.isEmpty || ay.isEmpty) {
      if (taf.isNotEmpty) setState(() => taf = {});
      return;
    }
    try {
      if (!await Quran.editionReady(ed) && !await Quran.editionFromAsset(ed)) await Quran.downloadEdition(ed);
      final r = await DB.db.rawQuery('SELECT g, text FROM tafsir WHERE ed = ? AND g BETWEEN ? AND ?', [ed, first, ay.last['g'] as int]);
      if (mounted) setState(() => taf = {for (final x in r) x['g'] as int: x['text'] as String});
    } catch (_) {
      if (mounted) _snack(tr('dl_fail'));
    }
  }

  Future<void> _checkOffline() async {
    if (ay.isEmpty) return;
    final d = await Aud.dir(rec);
    final ok = Aud.ready(d, first, ay.length, rec: rec);
    if (mounted) setState(() => offline = ok);
  }

  Future<void> _load() async {
    final r = await DB.db.query('ayah', where: 's=?', whereArgs: [sn], orderBy: 'n');
    if (!mounted) return;
    ay = r;
    _group();
    setState(() {});
    _checkOffline();
    _loadTaf();
    if (widget.start > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ctrl.isAttached) ctrl.jumpTo(index: a2g[min(widget.start, ay.length) - 1] + 1);
      });
    }
  }

  int _firstAyah() {
    final p = pos.itemPositions.value.where((e) => e.itemTrailingEdge > 0).toList();
    if (p.isEmpty || ay.isEmpty) return 0;
    final m = p.map((e) => e.index).reduce(min);
    if (m == 0) return 0;
    return groups[min(m - 1, groups.length - 1)].first;
  }

  void _save() {
    if (ay.isEmpty) return;
    final a = _firstAyah();
    if (a == _last) return;
    _last = a;
    DB.set('q_s', sn);
    DB.set('q_a', (ay[a]['n'] as int));
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  AudioSource _src(String d, int g) {
    if (Aud.has(d, g)) return AudioSource.file('$d/$g.mp3');
    if (Aud.isBundled(rec, g)) return AudioSource.asset('assets/audio/$rec/$g.mp3');
    return AudioSource.uri(Uri.parse(Aud.url(rec, g)));
  }

  Future<void> _play(int idx) async {
    try {
      if (pl == null) {
        pl = AudioPlayer();
        pl!.currentIndexStream.listen((i) {
          if (i == null || !mounted) return;
          setState(() => playing = i);
          if (ctrl.isAttached) ctrl.scrollTo(index: a2g[i] + 1, duration: const Duration(milliseconds: 400), alignment: .1);
        });
        pl!.playerStateStream.listen((st) {
          if (!mounted) return;
          setState(() {
            isPlaying = st.playing && st.processingState != ProcessingState.completed;
            if (st.processingState == ProcessingState.completed) playing = -1;
          });
        });
      }
      final d = await Aud.dir(rec);
      final src = ConcatenatingAudioSource(children: [for (final a in ay) _src(d, a['g'] as int)]);
      await pl!.setAudioSource(src, initialIndex: idx);
      pl!.play();
    } catch (_) {
      if (mounted) _snack(tr('audio_fail'));
    }
  }

  void _toggle() {
    if (pl != null && isPlaying) {
      pl!.pause();
    } else if (pl != null && playing >= 0) {
      pl!.play();
    } else {
      _play(_firstAyah());
    }
  }

  Future<void> _downloadSurah() async {
    if (dlProg != null) return;
    setState(() => dlProg = 0);
    try {
      await Aud.downloadSurah(rec, first, ay.length, onProgress: (d) {
        if (mounted) setState(() => dlProg = d / ay.length);
      });
      if (mounted) _snack(tr('dl_ok'));
    } catch (_) {
      if (mounted) _snack(tr('dl_fail'));
    }
    if (mounted) setState(() => dlProg = null);
    _checkOffline();
  }

  TapGestureRecognizer _r(int i) => _rec.putIfAbsent(i, () => TapGestureRecognizer()..onTap = () => _sheet(i));

  Future<void> _sheet(int i) async {
    setState(() => sel = i);
    final g = ay[i]['g'] as int;
    final n = ay[i]['n'] as int;
    final bm = (await DB.db.query('bookmark', where: 'g=?', whereArgs: [g])).isNotEmpty;
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text('${surahTitle(widget.s)} : ${nn(n)}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: Text(tr('play_from')),
            onTap: () {
              Navigator.pop(c);
              _play(i);
            },
          ),
          ListTile(
            leading: Icon(bm ? Icons.bookmark_remove : Icons.bookmark_add_outlined),
            title: Text(bm ? tr('bm_del') : tr('bm_add')),
            onTap: () async {
              Navigator.pop(c);
              if (bm) {
                await DB.db.delete('bookmark', where: 'g=?', whereArgs: [g]);
              } else {
                await DB.db.insert('bookmark', {'g': g, 's': sn, 'n': n, 'ts': DateTime.now().millisecondsSinceEpoch}, conflictAlgorithm: ConflictAlgorithm.replace);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: Text(tr('copy')),
            onTap: () {
              Navigator.pop(c);
              Clipboard.setData(ClipboardData(text: '${ay[i]['text']} ﴿${arNum(n)}﴾ [${widget.s['name']} : $n]'));
              _snack(tr('copied'));
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: Text(tr('tafsir')),
            onTap: () {
              Navigator.pop(c);
              _info('ar.muyassar', tr('tafsir'), i, true);
            },
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(tr('transl')),
            onTap: () {
              Navigator.pop(c);
              _info('fr.hamidullah', tr('transl'), i, false);
            },
          ),
        ]),
      ),
    );
    if (mounted) setState(() => sel = -1);
  }

  Future<void> _info(String ed, String title, int i, bool rtl) async {
    try {
      if (!await Quran.editionReady(ed) && !await Quran.editionFromAsset(ed)) {
        if (!mounted) return;
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(title),
            content: Text(tr('tf_dl')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('cancel'))),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('yes'))),
            ],
          ),
        );
        if (ok != true) return;
        if (mounted) _snack(tr('dl_wait'));
        await Quran.downloadEdition(ed);
      }
      final r = await DB.db.query('tafsir', where: 'ed=? AND g=?', whereArgs: [ed, ay[i]['g']]);
      if (!mounted || r.isEmpty) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('$title • ${nn(ay[i]['n'] as int)}'),
          content: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ay[i]['text'] as String, textDirection: TextDirection.rtl, style: const TextStyle(fontFamily: qFont, fontSize: 22, height: 2)),
              const Divider(),
              Directionality(textDirection: rtl ? TextDirection.rtl : TextDirection.ltr, child: Text(r.first['text'] as String, style: const TextStyle(fontSize: 17, height: 1.7))),
            ]),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('close')))],
        ),
      );
    } catch (_) {
      if (mounted) _snack(tr('dl_fail'));
    }
  }

  Future<void> _goto(int n) async {
    final r = await DB.db.query('surah', where: 'n=?', whereArgs: [n]);
    if (!mounted || r.isEmpty) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SurahPage(s: r.first)));
  }

  Future<void> _menu(String v) async {
    switch (v) {
      case 'mode':
        final fa = _firstAyah();
        await app.set('qmode', mode == 'page' ? 'verse' : 'page');
        _group();
        setState(() {});
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ctrl.isAttached && ay.isNotEmpty) ctrl.jumpTo(index: a2g[fa] + 1);
        });
        break;
      case 'bg':
        app.set('qbg', (bg + 1) % 3);
        break;
      case 'taf_off':
        await app.set('qtaf', '');
        setState(() => taf = {});
        break;
      case 'taf_ar':
      case 'taf_fr':
        await app.set('qtaf', v == 'taf_ar' ? 'ar.muyassar' : 'fr.hamidullah');
        await app.set('qmode', 'verse');
        _group();
        setState(() {});
        _loadTaf();
        break;
      case 'plus':
        app.set('qsize', min(46.0, app.qSize + 2));
        break;
      case 'minus':
        app.set('qsize', max(18.0, app.qSize - 2));
        break;
      case 'dl':
        _downloadSurah();
        break;
    }
  }

  Widget _header(Color fg) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold, width: 2),
              gradient: LinearGradient(colors: [gold.withOpacity(.22), gold.withOpacity(.05), gold.withOpacity(.22)]),
            ),
            child: Column(children: [
              Text(widget.s['name'] as String, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: qFont, fontSize: 34, fontWeight: FontWeight.bold, color: fg)),
              const SizedBox(height: 4),
              Text(
                '${app.lang == 'fr' ? '${widget.s['en']} • ' : ''}${widget.s['type'] == 'Meccan' ? tr('makki') : tr('madani')} • ${widget.s['cnt']} ${tr('ayat')}',
                style: const TextStyle(color: gold, fontSize: 13),
              ),
              if (offline) Padding(padding: const EdgeInsets.only(top: 4), child: Text('⬇ ${tr('off_badge')}', style: const TextStyle(color: Colors.green, fontSize: 11))),
            ]),
          ),
          if (sn != 1 && sn != 9)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(fontFamily: qFont, fontSize: app.qSize + 4, color: fg)),
            ),
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(tr('tap_listen'), style: TextStyle(fontSize: 11, color: fg.withOpacity(.6)))),
        ]),
      );

  Widget _grp(int gi, Color fg) {
    final idx = groups[gi];
    final pageNo = ay[idx.first]['page'] as int;
    final jz = ay[idx.first]['juz'] as int;
    final fs = app.qSize;
    final spans = <InlineSpan>[];
    for (final i in idx) {
      final hl = playing == i;
      final sl = sel == i;
      spans.add(TextSpan(
        text: '${ay[i]['text']} ',
        recognizer: _r(i),
        style: TextStyle(backgroundColor: hl ? gold.withOpacity(.38) : (sl ? gold.withOpacity(.2) : null)),
      ));
      spans.add(TextSpan(text: '﴿${arNum(ay[i]['n'] as int)}﴾ ', style: TextStyle(color: gold, fontSize: fs * .8)));
    }
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Text.rich(
          TextSpan(children: spans),
          textAlign: mode == 'page' ? TextAlign.justify : TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(fontFamily: qFont, fontSize: fs, height: 2.2, color: fg),
        ),
      ),
      if (mode == 'verse' && qtaf.isNotEmpty && taf[ay[idx.first]['g'] as int] != null)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: gold.withOpacity(.10), borderRadius: BorderRadius.circular(14), border: Border.all(color: gold.withOpacity(.35))),
          child: Directionality(
            textDirection: qtaf == 'ar.muyassar' ? TextDirection.rtl : TextDirection.ltr,
            child: Text(taf[ay[idx.first]['g'] as int]!, style: TextStyle(fontSize: 16, height: 1.7, color: fg.withOpacity(.9))),
          ),
        ),
      if (mode == 'page')
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Row(children: [
            Expanded(child: Divider(color: gold.withOpacity(.5))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${tr('page')} ${nn(pageNo)} • ${tr('juz')} ${nn(jz)}', style: const TextStyle(color: gold, fontSize: 12))),
            Expanded(child: Divider(color: gold.withOpacity(.5))),
          ]),
        ),
    ]);
  }

  Widget _footer() => Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          if (sn > 1) Expanded(child: OutlinedButton.icon(onPressed: () => _goto(sn - 1), icon: const Icon(Icons.skip_previous), label: Text(tr('prev_s')))),
          if (sn > 1 && sn < 114) const SizedBox(width: 10),
          if (sn < 114) Expanded(child: OutlinedButton.icon(onPressed: () => _goto(sn + 1), icon: const Icon(Icons.skip_next), label: Text(tr('next_s')))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    const bgs = [null, Color(0xFFF5ECD7), Color(0xFF0A0F0D)];
    const fgs = [null, Color(0xFF3B2A14), Color(0xFFE8E2D0)];
    final fg = fgs[bg] ?? Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      backgroundColor: bgs[bg],
      appBar: AppBar(
        title: Text(surahTitle(widget.s), style: const TextStyle(fontFamily: qFont, fontSize: 22)),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.record_voice_over),
            tooltip: tr('reciter'),
            onSelected: (v) {
              rec = v;
              app.set('reciter', v);
              pl?.stop();
              playing = -1;
              setState(() {});
              _checkOffline();
            },
            itemBuilder: (_) => [
              for (final e in reciters.entries) CheckedPopupMenuItem(value: e.key, checked: e.key == rec, child: Text(app.lang == 'fr' ? e.value[1] : e.value[0])),
            ],
          ),
          IconButton(icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle), iconSize: 30, onPressed: ay.isEmpty ? null : _toggle),
          PopupMenuButton<String>(
            onSelected: _menu,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'mode', child: Text(mode == 'page' ? tr('mode_verse') : tr('mode_page'))),
              PopupMenuItem(value: 'bg', child: Text(tr('bg'))),
              PopupMenuItem(value: 'taf_ar', child: Text(tr('taf_ar'))),
              PopupMenuItem(value: 'taf_fr', child: Text(tr('taf_fr'))),
              if (qtaf.isNotEmpty) PopupMenuItem(value: 'taf_off', child: Text(tr('taf_off'))),
              PopupMenuItem(value: 'plus', child: Text(tr('bigger'))),
              PopupMenuItem(value: 'minus', child: Text(tr('smaller'))),
              if (!offline) PopupMenuItem(value: 'dl', child: Text(tr('dl_surah'))),
            ],
          ),
        ],
        bottom: dlProg == null ? null : PreferredSize(preferredSize: const Size.fromHeight(3), child: LinearProgressIndicator(value: dlProg, minHeight: 3)),
      ),
      body: ay.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ScrollablePositionedList.builder(
              itemScrollController: ctrl,
              itemPositionsListener: pos,
              itemCount: groups.length + 2,
              itemBuilder: (_, i) {
                if (i == 0) return _header(fg);
                if (i == groups.length + 1) return _footer();
                return _grp(i - 1, fg);
              },
            ),
    );
  }
}
