import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core.dart';
import 'home.dart';
import 'quran.dart';
import 'qibla.dart';
import 'adhkar.dart';
import 'calendar.dart';
import 'adhan_screen.dart';
import 'onboarding.dart';
import 'update.dart';
import 'location_ui.dart';

final navKey = GlobalKey<NavigatorState>();

/// payload الإشعار: "رقم الصلاة|وقت بالميلي ثانية"
void openAdhanFromPayload(String? p) {
  if (p == null) return;
  final parts = p.split('|');
  if (parts.length < 2) return;
  final i = int.tryParse(parts[0]);
  final ms = int.tryParse(parts[1]);
  if (i == null || ms == null) return;
  final diff = DateTime.now().millisecondsSinceEpoch - ms;
  if (diff < -60000 || diff > 20 * 60000) return;
  final nav = navKey.currentState;
  if (nav != null) AdhanScreen.show(nav, i);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DB.init();
  await Notif.init();
  await Aud.loadBundled();
  Notif.onTap = openAdhanFromPayload;
  ErrorWidget.builder = (FlutterErrorDetails d) => Material(
        color: Colors.transparent,
        child: Directionality(
          textDirection: app.lang == 'fr' ? TextDirection.ltr : TextDirection.rtl,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline, color: gold, size: 46),
                const SizedBox(height: 10),
                Text(tr('err_title'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(tr('err_body'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, height: 1.6)),
              ]),
            ),
          ),
        ),
      );
  runZonedGuarded(() => runApp(const NurApp()), (e, st) {});
}

ThemeData buildTheme(String name) {
  final dark = name != 'light';
  Color scaffold, card, bar;
  ColorScheme cs;
  if (name == 'dark') {
    scaffold = const Color(0xFF0E0F12);
    card = const Color(0xFF1A1C21);
    bar = const Color(0xFF15171B);
    cs = ColorScheme.fromSeed(seedColor: const Color(0xFFB8963A), brightness: Brightness.dark).copyWith(primary: gold, onPrimary: Colors.black, secondary: gold);
  } else if (name == 'ramadan') {
    scaffold = const Color(0xFF120B2B);
    card = const Color(0xFF1E1445);
    bar = const Color(0xFF2B1B5A);
    cs = ColorScheme.fromSeed(seedColor: const Color(0xFF6B4DD1), brightness: Brightness.dark).copyWith(primary: gold, onPrimary: Colors.black, secondary: gold);
  } else if (name == 'light') {
    scaffold = const Color(0xFFF7F5EE);
    card = Colors.white;
    bar = const Color(0xFF0B6B4F);
    cs = ColorScheme.fromSeed(seedColor: const Color(0xFF0B6B4F), brightness: Brightness.light).copyWith(secondary: gold);
  } else {
    scaffold = const Color(0xFF06241B);
    card = const Color(0xFF0E3A2D);
    bar = deepGreen;
    cs = ColorScheme.fromSeed(seedColor: const Color(0xFF0B6B4F), brightness: Brightness.dark).copyWith(secondary: gold);
  }
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Tajawal',
    colorScheme: cs,
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: scaffold,
    appBarTheme: AppBarTheme(backgroundColor: bar, foregroundColor: Colors.white),
    cardTheme: CardTheme(
      color: card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: gold.withOpacity(.35))),
    ),
  );
}

class NurApp extends StatelessWidget {
  const NurApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => MaterialApp(
          title: tr('app'),
          navigatorKey: navKey,
          debugShowCheckedModeBanner: false,
          locale: Locale(app.lang),
          supportedLocales: const [Locale('ar'), Locale('fr')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(app.skin),
          themeMode: ThemeMode.light,
          home: const Splash(),
        ),
      );
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2300), () {
      if (!mounted) return;
      void goShell() {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const Shell(),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        ));
      }

      if (DB.getb('onboarded')) {
        goShell();
      } else {
        Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => OnboardingPage(onDone: goShell),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        ));
      }
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: c, curve: Curves.easeOut);
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: SkyPainter(app.skin))),
        Center(
          child: FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: Tween<double>(begin: .8, end: 1).animate(fade),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 130,
                  height: 130,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: deepGreen, border: Border.all(color: gold, width: 3), boxShadow: [BoxShadow(color: gold.withOpacity(.45), blurRadius: 30)]),
                  child: const Text('🕌', style: TextStyle(fontSize: 64)),
                ),
                const SizedBox(height: 22),
                Text(tr('app'), style: const TextStyle(fontFamily: 'AmiriQuran', color: gold, fontSize: 60, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(app.lang == 'fr' ? 'Prière • Coran • Invocations' : 'المواقيت • القرآن • الأذكار', style: const TextStyle(color: Colors.white70, fontSize: 15)),
                if (app.isRamadan) Padding(padding: const EdgeInsets.only(top: 10), child: Text(tr('ram_kareem'), style: const TextStyle(fontFamily: 'AmiriQuran', color: gold, fontSize: 30))),
                const SizedBox(height: 34),
                const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: gold)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int i = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _boot() async {
    if (!DB.getb('asked')) {
      await Notif.ask();
      await DB.set('asked', true);
    }
    Quran.fromAsset();
    final d = await Notif.p.getNotificationAppLaunchDetails();
    if (d != null && d.didNotificationLaunchApp) openAdhanFromPayload(d.notificationResponse?.payload);
    if (app.gps) {
      final e = await Svc.refreshLocation(ask: false);
      final n = DateTime.now();
      final day = '${n.year}-${n.month}-${n.day}';
      if ((e == 'perm' || e == 'perm_forever' || e == 'gps_off') && DB.getb('onboarded') && DB.get('loc_prompt_day') != day && mounted) {
        await DB.set('loc_prompt_day', day);
        LocationUI.show(context, e!);
      }
    }
    await Notif.reschedule();
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) Upd.checkAndPrompt(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      if (app.gps) Svc.refreshLocation(ask: false);
      Notif.reschedule();
      if (mounted) Upd.checkAndPrompt(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: i, children: [
        const HomePage(),
        const QuranPage(),
        i == 2 ? const QiblaPage() : const SizedBox(),
        const AdhkarPage(),
        const CalendarPage(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: tr('home')),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book_rounded), label: tr('quran')),
          NavigationDestination(icon: const Icon(Icons.explore_outlined), selectedIcon: const Icon(Icons.explore), label: tr('qibla')),
          NavigationDestination(icon: const Icon(Icons.auto_awesome_outlined), selectedIcon: const Icon(Icons.auto_awesome), label: tr('adhkar')),
          NavigationDestination(icon: const Icon(Icons.calendar_month_outlined), selectedIcon: const Icon(Icons.calendar_month_rounded), label: tr('calendar')),
        ],
      ),
    );
  }
}
