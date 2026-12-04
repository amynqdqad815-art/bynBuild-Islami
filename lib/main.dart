import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core.dart';
import 'home.dart';
import 'quran.dart';
import 'qibla.dart';
import 'adhkar.dart';
import 'calendar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DB.init();
  await Notif.init();
  runApp(const NurApp());
}

ThemeData buildTheme(bool dark) {
  final cs = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0B6B4F),
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(secondary: gold);
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Tajawal',
    colorScheme: cs,
    scaffoldBackgroundColor: dark ? const Color(0xFF06241B) : const Color(0xFFF6F3E9),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? deepGreen : const Color(0xFF0B6B4F),
      foregroundColor: Colors.white,
    ),
    cardTheme: CardTheme(
      color: dark ? const Color(0xFF0E3A2D) : Colors.white,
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
          debugShowCheckedModeBanner: false,
          locale: Locale(app.lang),
          supportedLocales: const [Locale('ar'), Locale('fr')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildTheme(false),
          darkTheme: buildTheme(true),
          themeMode: app.dark ? ThemeMode.dark : ThemeMode.light,
          home: const Shell(),
        ),
      );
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
    if (app.gps) await Svc.refreshLocation();
    await Notif.reschedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) Notif.reschedule();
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
          NavigationDestination(icon: const Icon(Icons.home_rounded), label: tr('home')),
          NavigationDestination(icon: const Icon(Icons.menu_book_rounded), label: tr('quran')),
          NavigationDestination(icon: const Icon(Icons.explore_rounded), label: tr('qibla')),
          NavigationDestination(icon: const Icon(Icons.auto_awesome), label: tr('adhkar')),
          NavigationDestination(icon: const Icon(Icons.calendar_month_rounded), label: tr('calendar')),
        ],
      ),
    );
  }
}
