import 'dart:async';
import 'package:flutter/material.dart';
import 'core.dart';

const _qf = 'AmiriQuran';

const _fatiha = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ';
const _ikhlas = 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ';
const _tash = 'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ';
const _salawat = 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ';
const _dua = 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ جَهَنَّمَ، وَمِنْ عَذَابِ الْقَبْرِ، وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ، وَمِنْ شَرِّ فِتْنَةِ الْمَسِيحِ الدَّجَّالِ';

class PStep {
  final int rak;
  final String emoji, ar, fr, how, howFr, say;
  const PStep(this.rak, this.emoji, this.ar, this.fr, this.how, this.howFr, this.say);
}

List<PStep> buildSteps(int n) {
  final l = <PStep>[];
  for (int r = 1; r <= n; r++) {
    if (r == 1) {
      l.add(const PStep(1, '🧍', 'النية وتكبيرة الإحرام', 'Intention et takbir d’ouverture',
          'استقبل القبلة، وانوِ الصلاة بقلبك دون تلفظ، ثم ارفع يديك حذو المنكبين وقل: الله أكبر.',
          'Faites face à la Qibla, formez l’intention dans le cœur, levez les mains à hauteur des épaules et dites Allahou Akbar.',
          'اللَّهُ أَكْبَرُ'));
      l.add(const PStep(1, '🧍', 'دعاء الاستفتاح (سنة)', 'Invocation d’ouverture (sunna)',
          'سنة عند الجمهور، ولا يُشرع عند المالكية. ضع يدك اليمنى على اليسرى أو أسدلهما حسب مذهبك.',
          'Sunna pour la majorité, non pratiquée dans l’école malikite. Mains jointes ou le long du corps selon votre école.',
          'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ، وَتَعَالَى جَدُّكَ، وَلَا إِلَهَ غَيْرُكَ'));
    }
    l.add(PStep(r, '🧍', 'قراءة الفاتحة', 'Récitation d’Al-Fatiha',
        'ابدأ بالاستعاذة ثم اقرأ الفاتحة، وقل: آمين بعدها.', 'Commencez par l’isti’adha, récitez Al-Fatiha puis dites Amin.', _fatiha));
    if (r <= 2) {
      l.add(PStep(r, '🧍', 'سورة بعد الفاتحة', 'Sourate après Al-Fatiha',
          'اقرأ ما تيسر من القرآن، ومثالها سورة الإخلاص.', 'Récitez ce que vous pouvez du Coran, par exemple Al-Ikhlas.', _ikhlas));
    }
    l.add(PStep(r, '🙇', 'الركوع', 'Ruku’ (inclinaison)',
        'قل: الله أكبر وارفع يديك، ثم انحنِ وضع كفيك على ركبتيك وسوِّ ظهرك مطمئناً.',
        'Dites Allahou Akbar, inclinez-vous, mains sur les genoux, dos droit, avec sérénité.', 'سُبْحَانَ رَبِّيَ الْعَظِيمِ (ثلاث مرات)'));
    l.add(const PStep(0, '🧍', 'الرفع من الركوع', 'Redressement',
        'ارفع رأسك وقف معتدلاً مطمئناً.', 'Redressez-vous complètement avec sérénité.',
        'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ، رَبَّنَا وَلَكَ الْحَمْدُ'));
    l.add(PStep(r, '🛐', 'السجدة الأولى', 'Première prosternation',
        'قل: الله أكبر واسجد على سبعة أعضاء: الجبهة مع الأنف، والكفين، والركبتين، وأطراف القدمين.',
        'Dites Allahou Akbar et prosternez-vous sur sept appuis : front avec le nez, paumes, genoux, orteils.', 'سُبْحَانَ رَبِّيَ الْأَعْلَى (ثلاث مرات)'));
    l.add(PStep(r, '🧎', 'الجلوس بين السجدتين', 'Assise entre les deux prosternations',
        'قل: الله أكبر واجلس مطمئناً.', 'Dites Allahou Akbar et asseyez-vous avec sérénité.', 'رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي'));
    l.add(PStep(r, '🛐', 'السجدة الثانية', 'Deuxième prosternation',
        'قل: الله أكبر واسجد كالأولى.', 'Dites Allahou Akbar et prosternez-vous comme la première fois.', 'سُبْحَانَ رَبِّيَ الْأَعْلَى (ثلاث مرات)'));
    if (r == 2 && n > 2) {
      l.add(const PStep(2, '🧎', 'التشهد الأول', 'Premier tashahhud',
          'اجلس للتشهد، ثم قم للركعة التالية قائلاً: الله أكبر.', 'Asseyez-vous pour le tashahhud puis levez-vous en disant Allahou Akbar.', _tash));
    }
    if (r == n) {
      l.add(const PStep(0, '🧎', 'التشهد الأخير', 'Dernier tashahhud', 'اجلس للتشهد الأخير.', 'Asseyez-vous pour le dernier tashahhud.', _tash));
      l.add(const PStep(0, '🧎', 'الصلاة الإبراهيمية', 'Salat sur le Prophète ﷺ', 'تابع الجلوس بعد التشهد.', 'Restez assis après le tashahhud.', _salawat));
      l.add(const PStep(0, '🧎', 'دعاء قبل السلام', 'Invocation avant le salam', 'ادعُ بما شئت، ومن أصحّ الأدعية:', 'Invoquez ce que vous voulez, dont cette invocation authentique :', _dua));
      l.add(const PStep(0, '🕌', 'التسليم', 'Salam final',
          'سلّم عن يمينك ثم عن يسارك.', 'Tournez la tête à droite puis à gauche en disant le salam.', 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ'));
    }
  }
  return l;
}

const wudu = [
  ['النية في القلب، ثم قول: بسم الله.', 'Intention dans le cœur, puis dire : Bismillah.'],
  ['غسل الكفين ثلاث مرات.', 'Laver les mains trois fois.'],
  ['المضمضة والاستنشاق والاستنثار ثلاث مرات.', 'Se rincer la bouche et le nez trois fois.'],
  ['غسل الوجه ثلاثاً من منابت الشعر إلى الذقن، ومن الأذن إلى الأذن.', 'Laver le visage trois fois, du front au menton et d’une oreille à l’autre.'],
  ['غسل اليدين إلى المرفقين ثلاثاً، اليمنى ثم اليسرى.', 'Laver les avant-bras jusqu’aux coudes trois fois, d’abord le droit.'],
  ['مسح الرأس كله مرة واحدة، ثم مسح الأذنين.', 'Essuyer toute la tête une fois, puis les oreilles.'],
  ['غسل الرجلين إلى الكعبين ثلاثاً، اليمنى ثم اليسرى.', 'Laver les pieds jusqu’aux chevilles trois fois, d’abord le droit.'],
  ['الذكر بعد الوضوء: أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ.', 'Après les ablutions : Achhadou an la ilaha illallah wahdahou la charika lah, wa achhadou anna Mouhammadan ‘abdouhou wa rassouhouh.'],
];

const wuduBreakers = [
  ['خروج شيء من السبيلين (بول، غائط، ريح).', 'Ce qui sort des deux voies (urine, selles, gaz).'],
  ['النوم المستغرق.', 'Le sommeil profond.'],
  ['زوال العقل بإغماء أو جنون.', 'La perte de conscience (évanouissement, folie).'],
  ['تختلف بعض التفاصيل (كلمس المرأة ولحم الإبل) بين المذاهب، فارجع لمذهبك أو لعالم تثق به.', 'Certains détails diffèrent selon les écoles ; référez-vous à votre école ou à un savant de confiance.'],
];

const rakats = [
  ['fajr', '2', 'ركعتان سنة قبل الفرض (من أعظم الرواتب)', '2 sunna avant le fard (très recommandées)'],
  ['dhuhr', '4', '4 قبلها (أو 2) و2 بعدها', '4 avant (ou 2) et 2 après'],
  ['asr', '4', 'لا راتبة ثابتة، ويُستحب 4 قبلها', 'Pas de sunna fixe, 4 avant sont recommandées'],
  ['maghrib', '3', '2 بعدها', '2 après'],
  ['isha', '4', '2 بعدها ثم الوتر', '2 après puis le witr'],
];

const rules = [
  ['شروط الصلاة', 'Conditions de la prière', [
    ['الإسلام والعقل والتمييز', 'Islam, raison et discernement'],
    ['دخول الوقت', 'L’entrée du temps de la prière'],
    ['الطهارة من الحدث والنجس في البدن والثوب والمكان', 'La pureté (rituelle et physique) du corps, des vêtements et du lieu'],
    ['ستر العورة', 'Couvrir l’‘awra'],
    ['استقبال القبلة', 'Faire face à la Qibla'],
    ['النية', 'L’intention'],
  ]],
  ['أركان الصلاة', 'Piliers de la prière', [
    ['القيام مع القدرة وتكبيرة الإحرام', 'La station debout (si possible) et le takbir d’ouverture'],
    ['قراءة الفاتحة', 'La récitation d’Al-Fatiha'],
    ['الركوع والرفع منه', 'Le ruku’ et le redressement'],
    ['السجود والجلوس بين السجدتين', 'La prosternation et l’assise entre les deux'],
    ['التشهد الأخير والتسليم', 'Le dernier tashahhud et le salam'],
    ['الطمأنينة في الأركان والترتيب بينها', 'La sérénité dans chaque pilier et l’ordre'],
  ]],
  ['مبطلات الصلاة', 'Ce qui invalide la prière', [
    ['الكلام عمداً', 'Parler volontairement'],
    ['الأكل والشرب', 'Manger ou boire'],
    ['الحركة الكثيرة المتوالية بلا حاجة', 'Les mouvements nombreux et successifs sans nécessité'],
    ['الضحك بصوت', 'Rire aux éclats'],
    ['الحدث (انتقاض الوضوء)', 'L’annulation des ablutions'],
    ['ترك ركن أو شرط عمداً أو استدبار القبلة', 'Omettre volontairement un pilier ou une condition, ou tourner le dos à la Qibla'],
  ]],
  ['أحكام مهمة', 'Règles importantes', [
    ['سجود السهو: سجدتان عند نسيان واجب أو زيادة أو نقص، قبل السلام أو بعده حسب المذهب والسبب.', 'Sujud as-sahw : deux prosternations en cas d’oubli, ajout ou omission, avant ou après le salam selon l’école et le cas.'],
    ['صلاة الجماعة تفضل صلاة المنفرد بسبع وعشرين درجة.', 'La prière en groupe vaut 27 fois la prière individuelle.'],
    ['المسافر يقصر الرباعية إلى ركعتين، ويجوز له الجمع بين الظهر والعصر وبين المغرب والعشاء.', 'Le voyageur raccourcit les prières de 4 rak’as à 2 et peut regrouper Dhouhr/Asr et Maghrib/Icha.'],
    ['هذه خلاصة عامة، وتختلف بعض التفاصيل بين المذاهب؛ فاسأل أهل العلم عند الحاجة.', 'Ceci est un résumé général ; certains détails varient selon les écoles. Consultez un savant en cas de besoin.'],
  ]],
];

// ================= رسم متحرك لأوضاع الصلاة =================
// الترتيب: رأس، رقبة، كتف، مرفق، يد، حوض، ركبة، كعب، أصابع القدم  (x,y لكل نقطة بين 0 و1، الاتجاه نحو اليمين)
const _poses = <String, List<double>>{
  'qiyam': [.50, .22, .50, .29, .50, .31, .57, .43, .52, .38, .50, .55, .50, .73, .50, .88, .58, .90],
  'takbir': [.50, .22, .50, .29, .50, .31, .58, .40, .55, .29, .50, .55, .50, .73, .50, .88, .58, .90],
  'rise': [.50, .22, .50, .29, .50, .31, .51, .45, .51, .56, .50, .55, .50, .73, .50, .88, .58, .90],
  'ruku': [.74, .50, .66, .50, .64, .51, .53, .61, .41, .71, .40, .52, .40, .71, .40, .88, .48, .90],
  'sujud': [.70, .84, .63, .77, .60, .75, .67, .82, .80, .89, .36, .64, .46, .86, .24, .88, .20, .90],
  'julus': [.31, .43, .31, .50, .31, .52, .38, .63, .47, .76, .30, .74, .52, .84, .26, .88, .22, .90],
};
const _poseAr = {'qiyam': 'القيام', 'takbir': 'رفع اليدين', 'rise': 'الاعتدال', 'ruku': 'الركوع', 'sujud': 'السجود', 'julus': 'الجلوس'};
const _poseFr = {'qiyam': 'Debout', 'takbir': 'Mains levées', 'rise': 'Redressement', 'ruku': 'Ruku’', 'sujud': 'Sujud', 'julus': 'Assis'};

String poseOf(PStep s) {
  final a = s.ar;
  if (a.contains('تكبيرة')) return 'takbir';
  if (a.contains('الركوع') && !a.contains('الرفع')) return 'ruku';
  if (a.contains('الرفع')) return 'rise';
  if (a.contains('السجدة')) return 'sujud';
  if (a.contains('الجلوس') || a.contains('التشهد') || a.contains('الإبراهيمية') || a.contains('قبل السلام') || a.contains('التسليم')) return 'julus';
  return 'qiyam';
}

class PosePainter extends CustomPainter {
  final List<double> k;
  PosePainter(this.k);

  Offset _p(int i, Size s) => Offset(k[i * 2] * s.width, k[i * 2 + 1] * s.height);

  @override
  void paint(Canvas c, Size s) {
    final h = s.height;
    // الأرض والسجادة
    final ground = h * .915;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(s.width * .08, ground - 2, s.width * .84, 10), const Radius.circular(5)), Paint()..color = gold.withOpacity(.55));
    c.drawLine(Offset(0, ground + 10), Offset(s.width, ground + 10), Paint()..color = Colors.white24..strokeWidth = 1.5);

    final cloth = Paint()..color = const Color(0xFFF5F1E3)..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    final skin = Paint()..color = const Color(0xFFE8C9A0)..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final head = _p(0, s), neck = _p(1, s), sh = _p(2, s), el = _p(3, s), hand = _p(4, s);
    final hip = _p(5, s), kn = _p(6, s), an = _p(7, s), toe = _p(8, s);

    // الساق
    final leg = Path()..moveTo(hip.dx, hip.dy)..lineTo(kn.dx, kn.dy)..lineTo(an.dx, an.dy)..lineTo(toe.dx, toe.dy);
    c.drawPath(leg, cloth..strokeWidth = h * .055);
    // الجذع
    c.drawLine(hip, neck, cloth..strokeWidth = h * .085);
    // الذراع
    final arm = Path()..moveTo(sh.dx, sh.dy)..lineTo(el.dx, el.dy)..lineTo(hand.dx, hand.dy);
    c.drawPath(arm, Paint()..color = const Color(0xFFD9D4C0)..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeWidth = h * .04);
    c.drawCircle(hand, h * .02, skin..style = PaintingStyle.fill);
    // الرأس مع طاقية ذهبية
    final r = h * .062;
    c.drawCircle(head, r, Paint()..color = const Color(0xFFE8C9A0));
    c.drawArc(Rect.fromCircle(center: head, radius: r), 3.55, 2.4, true, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant PosePainter o) => true;
}

class PostureView extends StatefulWidget {
  final String pose;
  const PostureView({super.key, required this.pose});
  @override
  State<PostureView> createState() => _PostureViewState();
}

class _PostureViewState extends State<PostureView> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late List<double> from = _poses[widget.pose]!;
  late List<double> to = from;

  List<double> _cur() {
    final t = Curves.easeInOut.transform(c.value);
    return [for (int i = 0; i < from.length; i++) from[i] + (to[i] - from[i]) * t];
  }

  @override
  void didUpdateWidget(covariant PostureView old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose) {
      from = _cur();
      to = _poses[widget.pose]!;
      c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B3D2E), Color(0xFF14594A)]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withOpacity(.6)),
      ),
      child: Stack(children: [
        Positioned.fill(child: AnimatedBuilder(animation: c, builder: (_, __) => CustomPaint(painter: PosePainter(_cur())))),
        Positioned(
          top: 8,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(14), border: Border.all(color: gold.withOpacity(.6))),
              child: Text(fr ? _poseFr[widget.pose]! : _poseAr[widget.pose]!, style: const TextStyle(color: gold, fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        Positioned(right: 10, bottom: 6, child: Text('🕋 ➜', style: const TextStyle(fontSize: 13, color: Colors.white70))),
      ]),
    );
  }
}

class PrayerGuidePage extends StatelessWidget {
  const PrayerGuidePage({super.key});
  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text('🕌 ${tr('learn')}'),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: gold,
            labelColor: gold,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: fr ? 'Ablutions' : 'الوضوء'),
              Tab(text: fr ? 'Prière guidée' : 'الصلاة خطوة بخطوة'),
              Tab(text: fr ? 'Rak’as' : 'الركعات'),
              Tab(text: fr ? 'Règles' : 'الشروط والأحكام'),
            ],
          ),
        ),
        body: const TabBarView(children: [_WuduTab(), _GuidedTab(), _RakatTab(), _RulesTab()]),
      ),
    );
  }
}

Widget _numCircle(int n) => CircleAvatar(radius: 15, backgroundColor: gold.withOpacity(.25), child: Text('$n', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)));

class _WuduTab extends StatelessWidget {
  const _WuduTab();
  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final i = fr ? 1 : 0;
    return ListView(padding: const EdgeInsets.all(12), children: [
      for (int k = 0; k < wudu.length; k++)
        Card(child: ListTile(leading: _numCircle(k + 1), title: Text(wudu[k][i], style: const TextStyle(height: 1.6)))),
      const SizedBox(height: 10),
      Text(fr ? 'Ce qui annule les ablutions' : 'نواقض الوضوء', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 17)),
      for (final b in wuduBreakers) ListTile(dense: true, leading: const Icon(Icons.circle, size: 8, color: gold), title: Text(b[i])),
    ]);
  }
}

class _GuidedTab extends StatefulWidget {
  const _GuidedTab();
  @override
  State<_GuidedTab> createState() => _GuidedTabState();
}

class _GuidedTabState extends State<_GuidedTab> {
  static const prayers = [['fajr', 2], ['dhuhr', 4], ['asr', 4], ['maghrib', 3], ['isha', 4]];
  int sel = 0, step = 0;
  late List<PStep> steps = buildSteps(prayers[0][1] as int);
  final pc = PageController();
  Timer? _auto;
  bool autoOn = false;

  @override
  void dispose() {
    _auto?.cancel();
    pc.dispose();
    super.dispose();
  }

  void _toggleAuto() {
    if (autoOn) {
      _auto?.cancel();
      setState(() => autoOn = false);
      return;
    }
    setState(() => autoOn = true);
    _auto = Timer.periodic(const Duration(seconds: 4), (t) {
      if (!mounted) return;
      if (step < steps.length - 1) {
        pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      } else {
        t.cancel();
        setState(() => autoOn = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    final n = prayers[sel][1] as int;
    return Column(children: [
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        for (int i = 0; i < prayers.length; i++)
          ChoiceChip(
            label: Text('${tr(prayers[i][0] as String)} (${prayers[i][1]})'),
            selected: sel == i,
            onSelected: (_) {
              setState(() {
                sel = i;
                step = 0;
                steps = buildSteps(prayers[i][1] as int);
              });
              if (pc.hasClients) pc.jumpToPage(0);
            },
          ),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        child: Row(children: [
          Text('${step + 1} / ${steps.length}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
          const SizedBox(width: 10),
          Expanded(child: LinearProgressIndicator(value: (step + 1) / steps.length, color: gold, backgroundColor: gold.withOpacity(.2))),
          IconButton(
            tooltip: autoOn ? tr('pose_stop') : tr('pose_auto'),
            icon: Icon(autoOn ? Icons.pause_circle_filled : Icons.play_circle_fill, color: gold, size: 32),
            onPressed: _toggleAuto,
          ),
        ]),
      ),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: PostureView(pose: poseOf(steps[step]))),
      Expanded(
        child: PageView.builder(
          controller: pc,
          itemCount: steps.length,
          onPageChanged: (v) => setState(() => step = v),
          itemBuilder: (_, i) {
            final s = steps[i];
            return ListView(padding: const EdgeInsets.all(16), children: [
              if (s.rak > 0)
                Center(child: Chip(label: Text(fr ? 'Rak’a ${s.rak} sur $n' : 'الركعة ${s.rak} من $n'), backgroundColor: gold.withOpacity(.25))),
              const SizedBox(height: 10),
              Center(child: Text(fr ? s.fr : s.ar, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: gold))),
              const SizedBox(height: 10),
              Text(fr ? s.howFr : s.how, style: const TextStyle(fontSize: 16, height: 1.7)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: gold.withOpacity(.12), borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withOpacity(.5))),
                child: Text(s.say, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontFamily: _qf, fontSize: 24, height: 2)),
              ),
            ]);
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: step > 0 ? () => pc.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut) : null, icon: const Icon(Icons.skip_previous), label: Text(fr ? 'Précédent' : 'السابق'))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton.icon(onPressed: step < steps.length - 1 ? () => pc.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut) : null, icon: const Icon(Icons.skip_next), label: Text(fr ? 'Suivant' : 'التالي'))),
        ]),
      ),
    ]);
  }
}

class _RakatTab extends StatelessWidget {
  const _RakatTab();
  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    return ListView(padding: const EdgeInsets.all(12), children: [
      for (final r in rakats)
        Card(
          child: ListTile(
            leading: CircleAvatar(backgroundColor: gold.withOpacity(.25), child: Text(r[1], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            title: Text(tr(r[0]), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            subtitle: Text(fr ? '${r[1]} rak’as fard • ${r[3]}' : '${r[1]} ركعات فرض • ${r[2]}'),
          ),
        ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.nightlight_round, color: gold),
          title: Text(fr ? 'Le Witr' : 'الوتر'),
          subtitle: Text(fr ? 'D’une rak’a à onze, après Icha jusqu’à l’aube.' : 'من ركعة إلى إحدى عشرة ركعة، بعد العشاء إلى الفجر.'),
        ),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.groups, color: gold),
          title: Text(fr ? 'Vendredi (Joumou’a)' : 'صلاة الجمعة'),
          subtitle: Text(fr ? 'Deux rak’as après les deux sermons, à la place de Dhouhr.' : 'ركعتان بعد الخطبتين بدل الظهر.'),
        ),
      ),
      Padding(padding: const EdgeInsets.all(8), child: Text(fr ? 'Les sunna rawatib sont au nombre de 12 : 2 avant Fajr, 4 avant Dhouhr, 2 après, 2 après Maghrib, 2 après Icha.' : 'السنن الرواتب اثنتا عشرة ركعة: ركعتان قبل الفجر، وأربع قبل الظهر، وركعتان بعدها، وركعتان بعد المغرب، وركعتان بعد العشاء.', style: const TextStyle(fontSize: 12))),
    ]);
  }
}

class _RulesTab extends StatelessWidget {
  const _RulesTab();
  @override
  Widget build(BuildContext context) {
    final i = app.lang == 'fr' ? 1 : 0;
    return ListView(padding: const EdgeInsets.all(12), children: [
      for (final sec in rules) ...[
        Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text(sec[i] as String, style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 18))),
        for (final it in sec[2] as List)
          ListTile(dense: true, leading: const Icon(Icons.check_circle_outline, size: 18, color: gold), title: Text((it as List)[i] as String, style: const TextStyle(height: 1.5))),
      ],
    ]);
  }
}
