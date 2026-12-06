import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'core.dart';
import 'settings.dart';

/// رسائل احترافية لمشاكل الموقع مع حلول واضحة
class LocationUI {
  static bool _open = false;

  static Future<void> show(BuildContext context, String err) async {
    if (_open || !context.mounted) return;
    final key = const ['gps_off', 'perm', 'perm_forever', 'loc_fail'].contains(err) ? err : 'loc_fail';
    _open = true;
    final icon = key == 'gps_off' ? Icons.location_disabled : (key == 'loc_fail' ? Icons.wrong_location : Icons.location_off);
    final primaryLabel = key == 'gps_off' ? 'loc_btn_settings' : (key == 'perm' ? 'loc_btn_allow' : (key == 'perm_forever' ? 'loc_btn_app' : 'loc_btn_retry'));
    final choice = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        icon: Icon(icon, color: gold, size: 40),
        title: Text(tr('loc_t_$key'), textAlign: TextAlign.center),
        content: Text(tr('loc_b_$key'), textAlign: TextAlign.center, style: const TextStyle(height: 1.7)),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(c, 'primary'), child: Text(tr(primaryLabel)))),
          SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => Navigator.pop(c, 'manual'), child: Text(tr('loc_btn_manual')))),
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('later'))),
        ],
      ),
    );
    _open = false;
    if (choice == null || !context.mounted) return;
    if (choice == 'manual') {
      await pickWilaya(context);
      return;
    }
    if (key == 'gps_off') {
      await Geolocator.openLocationSettings();
    } else if (key == 'perm_forever') {
      await Geolocator.openAppSettings();
    } else {
      final e = await Svc.refreshLocation();
      if (e != null && context.mounted) {
        await show(context, e);
      } else if (e == null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('loc_ok'))));
      }
    }
  }

  static Future<void> pickWilaya(BuildContext context) async {
    final fr = app.lang == 'fr';
    final i = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .7,
        maxChildSize: .92,
        builder: (_, sc) => Column(children: [
          Padding(padding: const EdgeInsets.all(14), child: Text(tr('loc_pick'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 17))),
          ListTile(
            leading: const Icon(Icons.search, color: gold),
            title: Text(tr('find_city')),
            onTap: () {
              Navigator.pop(c, -1);
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: sc,
              itemCount: wilayas.length,
              itemBuilder: (_, k) => ListTile(title: Text('${k + 1} - ${fr ? wilayas[k].fr : wilayas[k].ar}'), onTap: () => Navigator.pop(c, k)),
            ),
          ),
        ]),
      ),
    );
    if (i == null || !context.mounted) return;
    if (i == -1) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const CitySearchPage()));
      return;
    }
    await app.set('gps', false);
    await app.setWilaya(i);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${tr('loc_set')}: ${fr ? wilayas[i].fr : wilayas[i].ar}')));
  }
}
