import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'core.dart';
import 'home.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingPage({super.key, required this.onDone});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  bool busy = false, manual = false, done = false;
  String? msg;
  int? wil;

  Future<void> _finish() async {
    await DB.set('onboarded', true);
    widget.onDone();
  }

  Future<void> _enable() async {
    setState(() {
      busy = true;
      msg = null;
    });
    final e = await Svc.refreshLocation();
    if (e == 'gps_off') await Geolocator.openLocationSettings();
    await Notif.ask();
    await DB.set('asked', true);
    if (!mounted) return;
    setState(() {
      busy = false;
      if (e == null) {
        done = true;
        msg = tr('ob_ok');
      } else {
        manual = true;
        msg = e == 'perm' ? tr('ob_denied') : tr(e);
      }
    });
    if (e == null) {
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) _finish();
    }
  }

  Future<void> _manualGo() async {
    if (wil == null) return;
    await app.set('gps', false);
    await app.setWilaya(wil!);
    await Notif.ask();
    await DB.set('asked', true);
    if (mounted) _finish();
  }

  @override
  Widget build(BuildContext context) {
    final fr = app.lang == 'fr';
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: SkyPainter(app.skin))),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 200),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: deepGreen, border: Border.all(color: gold, width: 3), boxShadow: [BoxShadow(color: gold.withOpacity(.4), blurRadius: 26)]),
                  child: Icon(done ? Icons.check_circle : Icons.location_on, color: gold, size: 56),
                ),
                const SizedBox(height: 24),
                Text(tr('ob_title'), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'AmiriQuran', color: gold, fontSize: 34, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(tr('ob_loc'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.8)),
                const SizedBox(height: 22),
                if (msg != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14), border: Border.all(color: done ? Colors.greenAccent : Colors.orangeAccent)),
                    child: Text(msg!, textAlign: TextAlign.center, style: TextStyle(color: done ? Colors.greenAccent : Colors.orangeAccent, fontSize: 15)),
                  ),
                if (busy) const CircularProgressIndicator(color: gold) else if (!done) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: _enable,
                      icon: const Icon(Icons.my_location),
                      label: Text(tr('ob_enable'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), padding: const EdgeInsets.symmetric(vertical: 12)),
                      onPressed: () => setState(() => manual = !manual),
                      child: Text(tr('ob_manual')),
                    ),
                  ),
                  if (manual) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withOpacity(.5))),
                      child: DropdownButton<int>(
                        isExpanded: true,
                        underline: const SizedBox(),
                        dropdownColor: deepGreen,
                        value: wil,
                        hint: Text(tr('ob_pick'), style: const TextStyle(color: Colors.white70)),
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        items: [for (int i = 0; i < wilayas.length; i++) DropdownMenuItem(value: i, child: Text('${i + 1} - ${fr ? wilayas[i].fr : wilayas[i].ar}'))],
                        onChanged: (v) => setState(() => wil = v),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(onPressed: wil == null ? null : _manualGo, child: Text(tr('ob_start'))),
                    ),
                  ],
                  TextButton(onPressed: _finish, child: Text(tr('ob_skip'), style: const TextStyle(color: Colors.white70))),
                ],
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
