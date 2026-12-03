import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core.dart';

class Dh {
  final String ar, fr, t;
  final int n;
  const Dh(this.fr, this.t, this.n, this.ar);
}

const _kursi = Dh('Verset du Trône', 'آية الكرسي', 1,
    'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ');
Dh _q3(String fr, String t, String ar, int n) => Dh(fr, t, n, ar);

final _ikhlas = _q3('Sourate Al-Ikhlas', 'سورة الإخلاص', 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ', 3);
final _falaq = _q3('Sourate Al-Falaq', 'سورة الفلق', 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ', 3);
final _nas = _q3('Sourate An-Nas', 'سورة الناس', 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ', 3);

const _tahlil = 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ';

final List<Dh> _common = [
  const Dh('Sayyid al-Istighfar', 'سيد الاستغفار', 1,
      'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ'),
  const Dh('Satisfaction envers Allah', 'الرضا بالله', 3, 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا'),
  const Dh('Protection', 'الحفظ من كل ضر', 3, 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ'),
  const Dh('Santé', 'العافية', 3, 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ'),
  const Dh('Suffisance en Allah', 'حسبي الله', 7, 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ'),
  const Dh('Pardon et bien-être', 'العفو والعافية', 1,
      'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ وَمِنْ خَلْفِي وَعَنْ يَمِينِي وَعَنْ شِمَالِي وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي'),
  const Dh('Glorification', 'التسبيح', 100, 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ'),
  const Dh('Unicité d’Allah', 'التهليل', 10, _tahlil),
  const Dh('Demande de pardon', 'الاستغفار', 100, 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ'),
  const Dh('Refuge', 'التعوذ', 3, 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ'),
  const Dh('Salat sur le Prophète ﷺ', 'الصلاة على النبي ﷺ', 10, 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ'),
];

final List<Dh> morning = [
  _kursi, _ikhlas, _falaq, _nas,
  const Dh('Invocation du matin', 'دعاء الصباح', 1,
      'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ'),
  const Dh('Par Toi nous voici au matin', 'اللهم بك أصبحنا', 1, 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ'),
  ..._common,
];

final List<Dh> evening = [
  _kursi, _ikhlas, _falaq, _nas,
  const Dh('Invocation du soir', 'دعاء المساء', 1,
      'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ'),
  const Dh('Par Toi nous voici au soir', 'اللهم بك أمسينا', 1, 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ'),
  ..._common,
];

final List<Dh> afterPrayer = [
  const Dh('Istighfar', 'الاستغفار', 3, 'أَسْتَغْفِرُ اللَّهَ'),
  const Dh('Paix', 'السلام', 1, 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ'),
  const Dh('Tahlil', 'التهليل', 1, '$_tahlil، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ'),
  const Dh('Subhanallah', 'التسبيح', 33, 'سُبْحَانَ اللَّهِ'),
  const Dh('Alhamdulillah', 'التحميد', 33, 'الْحَمْدُ لِلَّهِ'),
  const Dh('Allahou Akbar', 'التكبير', 33, 'اللَّهُ أَكْبَرُ'),
  const Dh('Complément de la centaine', 'تمام المئة', 1, _tahlil),
  _kursi,
  _ikhlas, _falaq, _nas,
  const Dh('Aide pour adorer Allah', 'الإعانة على العبادة', 1, 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ'),
];

final Map<String, int> _left = {};

class AdhkarPage extends StatelessWidget {
  const AdhkarPage({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: Text('✨ ${tr('adhkar')}'),
            bottom: TabBar(
              isScrollable: true,
              indicatorColor: gold,
              labelColor: gold,
              unselectedLabelColor: Colors.white70,
              tabs: [Tab(text: tr('morning')), Tab(text: tr('evening')), Tab(text: tr('after')), Tab(text: tr('tasbih'))],
            ),
          ),
          body: TabBarView(children: [
            AdhkarList(id: 'm', list: morning),
            AdhkarList(id: 'e', list: evening),
            AdhkarList(id: 'a', list: afterPrayer),
            const Tasbeeh(),
          ]),
        ),
      );
}

class AdhkarList extends StatefulWidget {
  final String id;
  final List<Dh> list;
  const AdhkarList({super.key, required this.id, required this.list});
  @override
  State<AdhkarList> createState() => _AdhkarListState();
}

class _AdhkarListState extends State<AdhkarList> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String _k(int i) => '${widget.id}$i';

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(children: [
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton.icon(
          onPressed: () => setState(() {
            for (int i = 0; i < widget.list.length; i++) {
              _left.remove(_k(i));
            }
          }),
          icon: const Icon(Icons.refresh, size: 18),
          label: Text(tr('reset')),
        ),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          itemCount: widget.list.length,
          itemBuilder: (_, i) {
            final d = widget.list[i];
            final left = _left[_k(i)] ?? d.n;
            final done = left == 0;
            return Card(
              color: done ? Colors.green.withOpacity(.18) : null,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: done
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        setState(() => _left[_k(i)] = left - 1);
                      },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(children: [
                    Text(app.lang == 'fr' ? d.fr : d.t, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(d.ar, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 21, height: 1.9)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      decoration: BoxDecoration(color: gold.withOpacity(.2), borderRadius: BorderRadius.circular(20)),
                      child: Text(done ? tr('done') : '$left / ${d.n}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

class Tasbeeh extends StatefulWidget {
  const Tasbeeh({super.key});
  @override
  State<Tasbeeh> createState() => _TasbeehState();
}

class _TasbeehState extends State<Tasbeeh> {
  static const items = [
    'سُبْحَانَ اللَّهِ', 'الْحَمْدُ لِلَّهِ', 'اللَّهُ أَكْبَرُ', 'لَا إِلَهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
  ];
  static const targets = [33, 100, 0];
  int c = DB.geti('tc');
  int sel = DB.geti('ti');
  int tg = DB.geti('tt', 33);
  int total = DB.geti('ttotal');

  void _tap() {
    setState(() {
      c++;
      total++;
    });
    DB.set('tc', c);
    DB.set('ttotal', total);
    if (tg > 0 && c % tg == 0) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = tg > 0 ? c % tg : c;
    final prog = tg > 0 ? (c % tg == 0 && c > 0 ? 1.0 : round / tg) : 0.0;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Wrap(spacing: 8, runSpacing: 4, alignment: WrapAlignment.center, children: [
        for (int i = 0; i < items.length; i++)
          ChoiceChip(
            label: Text(items[i], textDirection: TextDirection.rtl),
            selected: sel == i,
            onSelected: (_) {
              setState(() {
                sel = i;
                c = 0;
              });
              DB.set('ti', i);
              DB.set('tc', 0);
            },
          ),
      ]),
      const SizedBox(height: 20),
      Center(child: Text(items[sel], textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 26, color: gold))),
      const SizedBox(height: 18),
      Center(
        child: GestureDetector(
          onTap: _tap,
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(width: 220, height: 220, child: CircularProgressIndicator(value: tg > 0 ? prog : 1, strokeWidth: 10, color: gold, backgroundColor: gold.withOpacity(.2))),
              Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(shape: BoxShape.circle, color: deepGreen, border: Border.all(color: gold, width: 2)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('$c', style: const TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.bold)),
                  Text(tr('count_tap'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Wrap(spacing: 8, alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text('${tr('target')}:'),
        for (final t in targets)
          ChoiceChip(
            label: Text(t == 0 ? tr('free') : '$t'),
            selected: tg == t,
            onSelected: (_) {
              setState(() => tg = t);
              DB.set('tt', t);
            },
          ),
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: tr('reset'),
          onPressed: () {
            setState(() => c = 0);
            DB.set('tc', 0);
          },
        ),
      ]),
      const SizedBox(height: 8),
      Center(child: Text('${tr('total')}: $total')),
    ]);
  }
}
