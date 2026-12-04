import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

typedef Row_ = Map<String, Object?>;

const gold = Color(0xFFD4AF37);
const deepGreen = Color(0xFF0B3D2E);
const pk = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];
const sky = <List<Color>>[
  [Color(0xFF0B1030), Color(0xFF3B2A6B), Color(0xFFE8955A)],
  [Color(0xFF2A3A6B), Color(0xFFD9824A), Color(0xFFF6D27A)],
  [Color(0xFF0B5FA5), Color(0xFF3FA0DC), Color(0xFFBFE6F7)],
  [Color(0xFF8A5A1A), Color(0xFFD39A3A), Color(0xFFF1CE7A)],
  [Color(0xFF2B1B4A), Color(0xFFB5384A), Color(0xFFF08A3C)],
  [Color(0xFF040B1E), Color(0xFF0B1B3F), Color(0xFF16315F)],
];
const picons = <IconData>[Icons.wb_twilight, Icons.wb_sunny, Icons.light_mode, Icons.wb_sunny_outlined, Icons.wb_twilight, Icons.nights_stay];
const methods = [
  'algeria', 'muslim_world_league', 'egyptian', 'karachi', 'umm_al_qura', 'north_america',
  'dubai', 'qatar', 'kuwait', 'singapore', 'turkey', 'tehran', 'moon_sighting_committee'
];
const reciters = {
  'ar.alafasy': ['مشاري العفاسي', 'Mishary Alafasy'],
  'ar.abdurrahmaansudais': ['عبد الرحمن السديس', 'Abdurrahman As-Sudais'],
  'ar.saoodshuraym': ['سعود الشريم', 'Saud Ash-Shuraim'],
  'ar.mahermuaiqly': ['ماهر المعيقلي', 'Maher Al-Muaiqly'],
  'ar.husary': ['محمود خليل الحصري', 'Mahmoud Al-Husary'],
  'ar.minshawi': ['محمد صديق المنشاوي', 'Al-Minshawi'],
  'ar.abdulbasitmurattal': ['عبد الباسط عبد الصمد', 'Abdulbasit Abdussamad'],
};

String two(int n) => n.toString().padLeft(2, '0');
String hm(DateTime t) => '${two(t.hour)}:${two(t.minute)}';
String arNum(int n) => n.toString().split('').map((c) => String.fromCharCode(0x0660 + int.parse(c))).join();

String norm(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if ((r >= 0x064B && r <= 0x065F) || r == 0x0670 || (r >= 0x06D6 && r <= 0x06ED) || r == 0x0640) continue;
    if (r == 0x0671 || r == 0x0623 || r == 0x0625 || r == 0x0622) {
      b.writeCharCode(0x0627);
    } else if (r == 0x0649) {
      b.writeCharCode(0x064A);
    } else if (r == 0x0629) {
      b.writeCharCode(0x0647);
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

// ================= i18n =================
const _ar = {
  'app': 'صلاتي', 'home': 'الرئيسية', 'quran': 'القرآن', 'qibla': 'القبلة', 'adhkar': 'الأذكار',
  'calendar': 'التقويم', 'settings': 'الإعدادات', 'next': 'الصلاة القادمة', 'left': 'المتبقي',
  'fajr': 'الفجر', 'sunrise': 'الشروق', 'dhuhr': 'الظهر', 'asr': 'العصر', 'maghrib': 'المغرب', 'isha': 'العشاء',
  'gps_off': 'خدمة الموقع متوقفة. فعّلها أو اختر ولايتك يدوياً', 'perm': 'تم رفض إذن الموقع. اختر ولايتك من الإعدادات',
  'loc_fail': 'تعذّر تحديد الموقع، تم استخدام آخر موقع محفوظ', 'loc_ok': 'تم تحديث الموقع',
  'gps_manual': 'التحديد التلقائي معطّل. اختر الولاية من الإعدادات',
  'search': 'ابحث عن سورة أو آية', 'dl_title': 'تحميل المصحف الشريف',
  'dl_desc': 'يتم تحميل نص القرآن الكريم كاملاً مرة واحدة فقط ثم يُحفظ على هاتفك ويعمل بدون إنترنت.',
  'dl_btn': 'تحميل الآن', 'dl_wait': 'جارٍ التحميل...', 'dl_fail': 'فشل التحميل، تحقق من الإنترنت',
  'cont': 'متابعة القراءة', 'ayat': 'آية', 'makki': 'مكية', 'madani': 'مدنية', 'reciter': 'القارئ',
  'audio_fail': 'تعذّر تشغيل التلاوة، تحقق من الإنترنت', 'tap_listen': 'اضغط على الآية للاستماع إلى تلاوتها',
  'qdir': 'اتجاه القبلة', 'dist': 'المسافة إلى الكعبة', 'no_compass': 'جهازك لا يحتوي على حسّاس البوصلة',
  'calib': 'حرّك الهاتف على شكل 8 لمعايرة البوصلة', 'aligned': 'أنت في اتجاه القبلة', 'heading': 'اتجاه الهاتف',
  'morning': 'الصباح', 'evening': 'المساء', 'after': 'بعد الصلاة', 'tasbih': 'المسبحة', 'reset': 'إعادة',
  'lang': 'اللغة', 'dark': 'الوضع الليلي', 'use_gps': 'تحديد الموقع تلقائياً (GPS)', 'city': 'الولاية / المدينة',
  'refresh': 'تحديث الموقع', 'method': 'طريقة حساب المواقيت', 'madhab': 'مذهب العصر',
  'shafi': 'الجمهور (الظل مثله)', 'hanafi': 'الحنفي (الظل مثلاه)', 'hadj': 'تعديل التاريخ الهجري (أيام)',
  'muezzin': 'صوت الأذان', 'def_snd': 'صوت الإشعار الافتراضي', 'preview': 'تجربة الصوت', 'stop': 'إيقاف',
  'per': 'تفعيل الأذان لكل صلاة', 'pre': 'تنبيه قبل الصلاة', 'min': 'دقيقة', 'off': 'إيقاف',
  'test': 'تجربة إشعار الأذان', 'ev_n': 'تنبيهات المناسبات (رمضان والعيدين)', 'qsize': 'حجم خط القرآن',
  'redl': 'إعادة تحميل المصحف', 'sec_gen': 'عام', 'sec_loc': 'الموقع والمواقيت', 'sec_adhan': 'الأذان والإشعارات',
  'sec_quran': 'القرآن',
  'battery': 'لضمان وصول الأذان في وقته: اسمح للتطبيق بالإشعارات والمنبهات الدقيقة، وأوقف توفير البطارية للتطبيق من إعدادات الهاتف.',
  'no_files': 'لا توجد ملفات أذان مضمّنة في هذا الإصدار، يُستخدم صوت الإشعار الافتراضي.',
  'upcoming': 'المناسبات القادمة', 'days': 'يوم', 'tomorrow': 'غداً', 'today': 'اليوم',
  'adhan_t': 'حان وقت صلاة {p}', 'adhan_b': '{c} — حيّ على الصلاة', 'pre_t': 'صلاة {p} بعد {m} دقيقة',
  'pre_b': 'استعدّ للصلاة', 'ev_b': 'كل عام وأنتم بخير', 'ev_tom': 'غداً: {e}', 'hijri_ch': 'هـ',
  'target': 'الهدف', 'free': 'مفتوح', 'total': 'المجموع', 'sent': 'تم إرسال إشعار تجريبي',
  'count_tap': 'اضغط للتسبيح', 'done': 'تم ✓',
  'm_algeria': 'الجزائر (وزارة الشؤون الدينية)', 'm_muslim_world_league': 'رابطة العالم الإسلامي',
  'm_egyptian': 'الهيئة المصرية العامة للمساحة', 'm_karachi': 'جامعة العلوم الإسلامية بكراتشي',
  'm_umm_al_qura': 'أم القرى (مكة المكرمة)', 'm_north_america': 'أمريكا الشمالية (ISNA)', 'm_dubai': 'دبي',
  'm_qatar': 'قطر', 'm_kuwait': 'الكويت', 'm_singapore': 'سنغافورة', 'm_turkey': 'تركيا (ديانت)',
  'm_tehran': 'طهران', 'm_moon_sighting_committee': 'لجنة رؤية الهلال',
  'juz': 'الجزء', 'surahs': 'السور', 'juzs': 'الأجزاء', 'bookmarks': 'المفضلة',
  'no_bm': 'لا توجد آيات محفوظة. اضغط على آية ثم اختر "حفظ في المفضلة".', 'page': 'صفحة',
  'play_from': 'استماع من هذه الآية', 'bm_add': 'حفظ في المفضلة', 'bm_del': 'إزالة من المفضلة',
  'copy': 'نسخ الآية', 'copied': 'تم النسخ', 'tafsir': 'التفسير الميسر', 'transl': 'الترجمة الفرنسية',
  'tf_dl': 'سيتم تحميل هذا المحتوى مرة واحدة ليعمل بعدها بدون إنترنت. متابعة؟', 'yes': 'تحميل', 'cancel': 'إلغاء',
  'mode_page': 'عرض المصحف (صفحات)', 'mode_verse': 'عرض آية بآية', 'bg': 'تغيير لون الخلفية',
  'bigger': 'تكبير الخط', 'smaller': 'تصغير الخط', 'next_s': 'السورة التالية', 'prev_s': 'السورة السابقة',
  'learn': 'تعليم الصلاة', 'learn_sub': 'الوضوء، الصلاة خطوة بخطوة، الركعات والأحكام', 'close': 'إغلاق',
  'videos': 'مرئيات قرآنية', 'no_videos': 'لا توجد مقاطع فيديو مضمّنة في هذا الإصدار. ضع ملفات mp4 في assets/videos قبل البناء. ويمكنك البحث في يوتيوب:',
  'yt': 'بحث في يوتيوب', 'offline': 'التلاوات بدون إنترنت', 'dl_all': 'تحميل كل السور', 'dl_stop': 'إيقاف التحميل',
  'dl_surah': 'تحميل السورة للاستماع بدون إنترنت', 'del': 'حذف', 'ready_off': 'جاهزة بدون إنترنت',
  'storage_note': 'السورة الواحدة تحتاج بضعة ميغابايت، والقرآن كاملاً لقارئ واحد قد يتجاوز 500 ميغابايت. يُفضّل التحميل عبر الواي فاي.',
  'dl_ok': 'اكتمل التحميل ✓', 'off_badge': 'متاحة بدون إنترنت',
  'ayah_day': 'آية اليوم', 'ram_mub': 'رمضان مبارك 🌙', 'imsak': 'الإمساك (الفجر)', 'iftar': 'الإفطار (المغرب)',
  'ram_day': 'اليوم {n} من رمضان', 'in_days': 'بعد {n} يوم', 'night_mid': 'منتصف الليل', 'night_third': 'الثلث الأخير من الليل',
  'night': 'الليل', 'about': 'حول التطبيق', 'about_t': 'تطبيق إسلامي متكامل: مواقيت الصلاة والأذان والقرآن الكريم والقبلة والأذكار والتقويم وتعليم الصلاة.',
  'find_city': 'ابحث عن بلديتك أو مدينتك', 'find_hint': 'اكتب اسم البلدية أو المدينة', 'no_res': 'لا توجد نتائج',
  'net_need': 'يلزم اتصال بالإنترنت للبحث مرة واحدة، وبعدها يُحفظ الموقع ويعمل التطبيق بدون إنترنت.',
  'cur_loc': 'الموقع الحالي',
  'pick_comm': 'اختر البلدية', 'comm_sub': 'بلديات الولاية المختارة', 'filter': 'تصفية بالاسم',
  'mosques': 'المساجد القريبة', 'mosques_sub': 'مساجد قريبة منك مع الاتجاهات', 'mosque': 'مسجد', 'radius': 'النطاق',
  'no_mosque': 'لم أجد مساجد في هذا النطاق. قد تكون بيانات الخريطة ناقصة في منطقتك، جرّب نطاقاً أوسع.',
  'osm_note': 'البيانات من OpenStreetMap وقد تكون ناقصة في بعض المناطق. يلزم اتصال بالإنترنت.', 'directions': 'الاتجاهات',
  'adhan_title': 'الأذان', 'adhan_time': 'حان وقت صلاة', 'adhan_stop': 'إيقاف الأذان', 'playing': 'جارٍ تشغيل الأذان',
  'hayya': 'حيّ على الصلاة • حيّ على الفلاح', 'fajr_extra': 'الصلاة خير من النوم', 'next_tag': 'القادمة', 'close_btn': 'إغلاق',
};
const _fr = {
  'app': 'Salati', 'home': 'Accueil', 'quran': 'Coran', 'qibla': 'Qibla', 'adhkar': 'Invocations',
  'calendar': 'Calendrier', 'settings': 'Paramètres', 'next': 'Prochaine prière', 'left': 'Temps restant',
  'fajr': 'Fajr', 'sunrise': 'Lever du soleil', 'dhuhr': 'Dhouhr', 'asr': 'Asr', 'maghrib': 'Maghrib', 'isha': 'Icha',
  'gps_off': 'La localisation est désactivée. Activez-la ou choisissez votre wilaya', 'perm': 'Permission refusée. Choisissez votre wilaya dans les paramètres',
  'loc_fail': 'Position introuvable, dernière position utilisée', 'loc_ok': 'Position mise à jour',
  'gps_manual': 'Localisation auto désactivée. Choisissez la wilaya dans les paramètres',
  'search': 'Rechercher une sourate ou un verset', 'dl_title': 'Télécharger le Coran',
  'dl_desc': 'Le texte complet du Coran est téléchargé une seule fois puis enregistré sur votre téléphone, il fonctionne sans internet.',
  'dl_btn': 'Télécharger', 'dl_wait': 'Téléchargement...', 'dl_fail': 'Échec du téléchargement, vérifiez internet',
  'cont': 'Reprendre la lecture', 'ayat': 'versets', 'makki': 'Mecquoise', 'madani': 'Médinoise', 'reciter': 'Récitateur',
  'audio_fail': 'Lecture impossible, vérifiez internet', 'tap_listen': 'Touchez un verset pour écouter sa récitation',
  'qdir': 'Direction de la Qibla', 'dist': 'Distance jusqu’à la Kaaba', 'no_compass': 'Votre appareil n’a pas de boussole',
  'calib': 'Dessinez un 8 avec le téléphone pour calibrer', 'aligned': 'Vous faites face à la Qibla', 'heading': 'Cap du téléphone',
  'morning': 'Matin', 'evening': 'Soir', 'after': 'Après la prière', 'tasbih': 'Chapelet', 'reset': 'Réinitialiser',
  'lang': 'Langue', 'dark': 'Mode sombre', 'use_gps': 'Localisation automatique (GPS)', 'city': 'Wilaya / Ville',
  'refresh': 'Actualiser la position', 'method': 'Méthode de calcul', 'madhab': 'École pour l’Asr',
  'shafi': 'Majorité (ombre = 1x)', 'hanafi': 'Hanafite (ombre = 2x)', 'hadj': 'Ajuster la date hégirienne (jours)',
  'muezzin': 'Voix de l’adhan', 'def_snd': 'Son de notification par défaut', 'preview': 'Écouter', 'stop': 'Arrêter',
  'per': 'Adhan pour chaque prière', 'pre': 'Rappel avant la prière', 'min': 'min', 'off': 'Désactivé',
  'test': 'Tester la notification de l’adhan', 'ev_n': 'Rappels des fêtes (Ramadan et Aïds)', 'qsize': 'Taille du texte coranique',
  'redl': 'Retélécharger le Coran', 'sec_gen': 'Général', 'sec_loc': 'Position et horaires', 'sec_adhan': 'Adhan et notifications',
  'sec_quran': 'Coran',
  'battery': 'Pour que l’adhan sonne à l’heure : autorisez les notifications et les alarmes exactes, et désactivez l’économie de batterie pour l’application.',
  'no_files': 'Aucun fichier d’adhan inclus dans cette version, le son de notification par défaut est utilisé.',
  'upcoming': 'Prochaines occasions', 'days': 'j', 'tomorrow': 'Demain', 'today': 'Aujourd’hui',
  'adhan_t': 'C’est l’heure de la prière : {p}', 'adhan_b': '{c} — Venez à la prière', 'pre_t': '{p} dans {m} min',
  'pre_b': 'Préparez-vous pour la prière', 'ev_b': 'Que Dieu vous bénisse', 'ev_tom': 'Demain : {e}', 'hijri_ch': 'H',
  'target': 'Objectif', 'free': 'Libre', 'total': 'Total', 'sent': 'Notification de test envoyée',
  'count_tap': 'Touchez pour compter', 'done': 'Terminé ✓',
  'm_algeria': 'Algérie (Ministère des Affaires religieuses)', 'm_muslim_world_league': 'Ligue islamique mondiale',
  'm_egyptian': 'Autorité égyptienne', 'm_karachi': 'Université de Karachi', 'm_umm_al_qura': 'Umm al-Qura (La Mecque)',
  'm_north_america': 'Amérique du Nord (ISNA)', 'm_dubai': 'Dubaï', 'm_qatar': 'Qatar', 'm_kuwait': 'Koweït',
  'm_singapore': 'Singapour', 'm_turkey': 'Turquie (Diyanet)', 'm_tehran': 'Téhéran', 'm_moon_sighting_committee': 'Comité d’observation de la lune',
  'juz': 'Juz', 'surahs': 'Sourates', 'juzs': 'Juz', 'bookmarks': 'Favoris',
  'no_bm': 'Aucun verset enregistré. Touchez un verset puis « Ajouter aux favoris ».', 'page': 'Page',
  'play_from': 'Écouter à partir de ce verset', 'bm_add': 'Ajouter aux favoris', 'bm_del': 'Retirer des favoris',
  'copy': 'Copier le verset', 'copied': 'Copié', 'tafsir': 'Tafsir (arabe)', 'transl': 'Traduction française',
  'tf_dl': 'Ce contenu sera téléchargé une seule fois puis fonctionnera sans internet. Continuer ?', 'yes': 'Télécharger', 'cancel': 'Annuler',
  'mode_page': 'Affichage mushaf (pages)', 'mode_verse': 'Verset par verset', 'bg': 'Changer la couleur du fond',
  'bigger': 'Agrandir le texte', 'smaller': 'Réduire le texte', 'next_s': 'Sourate suivante', 'prev_s': 'Sourate précédente',
  'learn': 'Apprendre la prière', 'learn_sub': 'Ablutions, prière pas à pas, rak’as et règles', 'close': 'Fermer',
  'videos': 'Vidéos coraniques', 'no_videos': 'Aucune vidéo incluse dans cette version. Placez des fichiers mp4 dans assets/videos avant la compilation. Vous pouvez aussi chercher sur YouTube :',
  'yt': 'Chercher sur YouTube', 'offline': 'Récitations hors ligne', 'dl_all': 'Tout télécharger', 'dl_stop': 'Arrêter',
  'dl_surah': 'Télécharger la sourate (hors ligne)', 'del': 'Supprimer', 'ready_off': 'Disponible hors ligne',
  'storage_note': 'Une sourate prend quelques Mo, le Coran entier pour un récitateur peut dépasser 500 Mo. Préférez le Wi-Fi.',
  'dl_ok': 'Téléchargement terminé ✓', 'off_badge': 'Disponible hors ligne',
  'ayah_day': 'Verset du jour', 'ram_mub': 'Ramadan Moubarak 🌙', 'imsak': 'Imsak (Fajr)', 'iftar': 'Iftar (Maghrib)',
  'ram_day': 'Jour {n} du Ramadan', 'in_days': 'dans {n} j', 'night_mid': 'Milieu de la nuit', 'night_third': 'Dernier tiers de la nuit',
  'night': 'Nuit', 'about': 'À propos', 'about_t': 'Application islamique complète : horaires de prière, adhan, Coran, Qibla, invocations, calendrier et apprentissage de la prière.',
  'find_city': 'Rechercher votre commune ou ville', 'find_hint': 'Nom de la commune ou de la ville', 'no_res': 'Aucun résultat',
  'net_need': 'Internet est nécessaire une seule fois pour la recherche, ensuite la position est enregistrée et l’application fonctionne hors ligne.',
  'cur_loc': 'Position actuelle',
  'pick_comm': 'Choisir la commune', 'comm_sub': 'Communes de la wilaya choisie', 'filter': 'Filtrer par nom',
  'mosques': 'Mosquées proches', 'mosques_sub': 'Mosquées près de vous avec itinéraire', 'mosque': 'Mosquée', 'radius': 'Rayon',
  'no_mosque': 'Aucune mosquée trouvée dans ce rayon. Les données de la carte peuvent être incomplètes, essayez un rayon plus large.',
  'osm_note': 'Données OpenStreetMap, parfois incomplètes. Internet est nécessaire.', 'directions': 'Itinéraire',
  'adhan_title': 'Adhan', 'adhan_time': 'C’est l’heure de la prière', 'adhan_stop': 'Arrêter l’adhan', 'playing': 'Adhan en cours',
  'hayya': 'Venez à la prière • Venez au succès', 'fajr_extra': 'La prière est meilleure que le sommeil', 'next_tag': 'Prochaine', 'close_btn': 'Fermer',
};
String tr(String k) => (app.lang == 'fr' ? _fr : _ar)[k] ?? k;

const wdAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const wdFr = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
const mAr = ['جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان', 'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const mFr = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
const hmAr = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];
const hmFr = ['Muharram', 'Safar', 'Rabi’ al-awwal', 'Rabi’ ath-thani', 'Joumada al-oula', 'Joumada ath-thania', 'Rajab', 'Chaabane', 'Ramadan', 'Chawwal', 'Dhou al-qi’da', 'Dhou al-hijja'];

String gregStr(DateTime d) => app.lang == 'fr'
    ? '${wdFr[d.weekday - 1]} ${d.day} ${mFr[d.month - 1]} ${d.year}'
    : '${wdAr[d.weekday - 1]} ${d.day} ${mAr[d.month - 1]} ${d.year}';

/// تاريخ هجري حسابي (جدولي) مع إمكانية التعديل بالأيام. يرجع [سنة، شهر، يوم]
List<int> hijriOf(DateTime g0) {
  final g = DateTime(g0.year, g0.month, g0.day + app.hAdj);
  final a = (14 - g.month) ~/ 12;
  final yy = g.year + 4800 - a;
  final mm = g.month + 12 * a - 3;
  final jd = g.day + (153 * mm + 2) ~/ 5 + 365 * yy + yy ~/ 4 - yy ~/ 100 + yy ~/ 400 - 32045;
  int l = jd - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
  final m = (24 * l) ~/ 709;
  final d = l - (709 * m) ~/ 24;
  final y = 30 * n + j - 30;
  return [y, m, d];
}

String hijriStr(DateTime d) {
  final h = hijriOf(d);
  final names = app.lang == 'fr' ? hmFr : hmAr;
  return '${h[2]} ${names[h[1] - 1]} ${h[0]} ${tr('hijri_ch')}';
}

class Ev {
  final int m, d;
  final String ar, fr;
  const Ev(this.d, this.m, this.ar, this.fr); // (اليوم، الشهر)
  String get name => app.lang == 'fr' ? fr : ar;
}

const evs = [
  Ev(1, 1, 'رأس السنة الهجرية', 'Nouvel an hégirien'),
  Ev(10, 1, 'يوم عاشوراء', 'Achoura'),
  Ev(12, 3, 'المولد النبوي الشريف', 'Mawlid an-Nabawi'),
  Ev(27, 7, 'الإسراء والمعراج', 'Al-Isra wal-Mi’raj'),
  Ev(15, 8, 'ليلة النصف من شعبان', 'Nuit de la mi-Chaabane'),
  Ev(1, 9, 'بداية شهر رمضان', 'Début du Ramadan'),
  Ev(27, 9, 'ليلة القدر (27 رمضان)', 'Laylat al-Qadr (27 Ramadan)'),
  Ev(1, 10, 'عيد الفطر', 'Aïd al-Fitr'),
  Ev(9, 12, 'يوم عرفة', 'Jour de Arafat'),
  Ev(10, 12, 'عيد الأضحى', 'Aïd al-Adha'),
];

class Place {
  final String ar, fr;
  final double lat, lng;
  const Place(this.ar, this.fr, this.lat, this.lng);
}

const wilayas = <Place>[
  Place('أدرار', 'Adrar', 27.87, -0.29), Place('الشلف', 'Chlef', 36.16, 1.33), Place('الأغواط', 'Laghouat', 33.80, 2.88),
  Place('أم البواقي', 'Oum El Bouaghi', 35.88, 7.11), Place('باتنة', 'Batna', 35.56, 6.17), Place('بجاية', 'Béjaïa', 36.75, 5.06),
  Place('بسكرة', 'Biskra', 34.85, 5.73), Place('بشار', 'Béchar', 31.62, -2.22), Place('البليدة', 'Blida', 36.47, 2.83),
  Place('البويرة', 'Bouira', 36.37, 3.90), Place('تمنراست', 'Tamanrasset', 22.79, 5.52), Place('تبسة', 'Tébessa', 35.40, 8.12),
  Place('تلمسان', 'Tlemcen', 34.88, -1.32), Place('تيارت', 'Tiaret', 35.37, 1.32), Place('تيزي وزو', 'Tizi Ouzou', 36.71, 4.05),
  Place('الجزائر', 'Alger', 36.75, 3.06), Place('الجلفة', 'Djelfa', 34.67, 3.25), Place('جيجل', 'Jijel', 36.82, 5.77),
  Place('سطيف', 'Sétif', 36.19, 5.41), Place('سعيدة', 'Saïda', 34.83, 0.15), Place('سكيكدة', 'Skikda', 36.88, 6.91),
  Place('سيدي بلعباس', 'Sidi Bel Abbès', 35.19, -0.63), Place('عنابة', 'Annaba', 36.90, 7.77), Place('قالمة', 'Guelma', 36.46, 7.43),
  Place('قسنطينة', 'Constantine', 36.37, 6.61), Place('المدية', 'Médéa', 36.26, 2.75), Place('مستغانم', 'Mostaganem', 35.93, 0.09),
  Place('المسيلة', 'M’Sila', 35.70, 4.54), Place('معسكر', 'Mascara', 35.40, 0.14), Place('ورقلة', 'Ouargla', 31.95, 5.32),
  Place('وهران', 'Oran', 35.70, -0.63), Place('البيض', 'El Bayadh', 33.68, 1.02), Place('إليزي', 'Illizi', 26.51, 8.48),
  Place('برج بوعريريج', 'Bordj Bou Arréridj', 36.07, 4.76), Place('بومرداس', 'Boumerdès', 36.76, 3.48), Place('الطارف', 'El Tarf', 36.77, 8.31),
  Place('تندوف', 'Tindouf', 27.67, -8.15), Place('تيسمسيلت', 'Tissemsilt', 35.61, 1.81), Place('الوادي', 'El Oued', 33.37, 6.86),
  Place('خنشلة', 'Khenchela', 35.43, 7.14), Place('سوق أهراس', 'Souk Ahras', 36.29, 7.95), Place('تيبازة', 'Tipaza', 36.59, 2.45),
  Place('ميلة', 'Mila', 36.45, 6.26), Place('عين الدفلى', 'Aïn Defla', 36.26, 2.22), Place('النعامة', 'Naâma', 33.27, -0.31),
  Place('عين تموشنت', 'Aïn Témouchent', 35.30, -1.14), Place('غرداية', 'Ghardaïa', 32.49, 3.67), Place('غليزان', 'Relizane', 35.74, 0.56),
  Place('تيميمون', 'Timimoun', 29.26, 0.23), Place('برج باجي مختار', 'Bordj Badji Mokhtar', 21.33, 0.95), Place('أولاد جلال', 'Ouled Djellal', 34.43, 5.07),
  Place('بني عباس', 'Béni Abbès', 30.13, -2.17), Place('عين صالح', 'In Salah', 27.20, 2.48), Place('عين قزام', 'In Guezzam', 19.57, 5.77),
  Place('تقرت', 'Touggourt', 33.10, 6.07), Place('جانت', 'Djanet', 24.55, 9.48), Place('المغير', 'El M’Ghair', 33.95, 5.92),
  Place('المنيعة', 'El Meniaa', 30.58, 2.88),
];

// ================= DB =================
class DB {
  static late Database db;
  static final Map<String, String> kv = {};
  static Future<void> _mk(Database d) async {
    await d.execute('DROP TABLE IF EXISTS surah');
    await d.execute('DROP TABLE IF EXISTS ayah');
    await d.execute('CREATE TABLE surah(n INTEGER PRIMARY KEY, name TEXT, en TEXT, cnt INTEGER, type TEXT)');
    await d.execute('CREATE TABLE ayah(g INTEGER PRIMARY KEY, s INTEGER, n INTEGER, text TEXT, norm TEXT, juz INTEGER, page INTEGER)');
    await d.execute('CREATE INDEX ix_ayah_s ON ayah(s, n)');
    await d.execute('CREATE TABLE IF NOT EXISTS bookmark(g INTEGER PRIMARY KEY, s INTEGER, n INTEGER, ts INTEGER)');
    await d.execute('CREATE TABLE IF NOT EXISTS tafsir(ed TEXT, g INTEGER, text TEXT, PRIMARY KEY(ed, g))');
  }

  static Future<void> init() async {
    db = await openDatabase('${await getDatabasesPath()}/nur.db', version: 2, onCreate: (d, v) async {
      await d.execute('CREATE TABLE kv(k TEXT PRIMARY KEY, v TEXT)');
      await _mk(d);
    }, onUpgrade: (d, o, n) async {
      await _mk(d);
    });
    for (final r in await db.query('kv')) {
      kv[r['k'] as String] = r['v'] as String;
    }
  }

  static String get(String k, [String d = '']) => kv[k] ?? d;
  static int geti(String k, [int d = 0]) => int.tryParse(get(k)) ?? d;
  static double getd(String k, [double d = 0]) => double.tryParse(get(k)) ?? d;
  static bool getb(String k, [bool d = false]) => kv.containsKey(k) ? kv[k] == '1' : d;
  static Future<void> set(String k, Object v) async {
    final s = v is bool ? (v ? '1' : '0') : '$v';
    kv[k] = s;
    await db.insert('kv', {'k': k, 'v': s}, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

// ================= App state =================
final app = AppState();

class AppState extends ChangeNotifier {
  String get lang => DB.get('lang', 'ar');
  bool get dark => DB.getb('dark', true);
  bool get gps => DB.getb('gps', true);
  int get wilaya => DB.geti('wilaya', 15);
  double get lat => DB.getd('lat', 36.75);
  double get lng => DB.getd('lng', 3.06);
  String get method => DB.get('method', 'algeria');
  bool get hanafi => DB.getb('hanafi');
  int get hAdj => DB.geti('hadj', -1);
  String get muezzin {
    final s = DB.get('muezzin', '');
    return s.isNotEmpty ? s : Notif.firstRaw;
  }
  int get preMin => DB.geti('pre', 10);
  bool get events => DB.getb('events', true);
  double get qSize => DB.getd('qsize', 26);
  String get reciter => DB.get('reciter', 'ar.alafasy');
  bool adhanOn(int i) => DB.getb('adhan$i', true);
  bool get custom => DB.getb('custom');
  String get cName => DB.get('cname');
  double get cLat => DB.getd('clat', 36.75);
  double get cLng => DB.getd('clng', 3.06);

  Future<void> setCustom(String name, double a, double b) async {
    await DB.set('cname', name);
    await DB.set('clat', a);
    await DB.set('clng', b);
    await DB.set('custom', true);
    await DB.set('gps', false);
    await DB.set('lat', a);
    await DB.set('lng', b);
    notifyListeners();
    Notif.reschedule();
  }

  Future<void> set(String k, Object v, {bool resched = false}) async {
    await DB.set(k, v);
    notifyListeners();
    if (resched) Notif.reschedule();
  }

  Future<void> setLoc(double a, double b) async {
    await DB.set('lat', a);
    await DB.set('lng', b);
    notifyListeners();
    Notif.reschedule();
  }

  Future<void> setWilaya(int i) async {
    await DB.set('custom', false);
    await DB.set('wilaya', i);
    await DB.set('lat', wilayas[i].lat);
    await DB.set('lng', wilayas[i].lng);
    notifyListeners();
    Notif.reschedule();
  }

  String get placeLabel {
    if (!gps) {
      if (custom && cName.isNotEmpty) return cName;
      final w = wilayas[wilaya];
      return lang == 'fr' ? w.fr : w.ar;
    }
    final gn = DB.get('gname');
    if (gn.isNotEmpty && Geolocator.distanceBetween(lat, lng, DB.getd('gnlat'), DB.getd('gnlng')) < 5000) return '📍 $gn';
    Place? best;
    double bd = 80000;
    for (final w in wilayas) {
      final d = Geolocator.distanceBetween(lat, lng, w.lat, w.lng);
      if (d < bd) {
        bd = d;
        best = w;
      }
    }
    if (best != null) return '📍 ${lang == 'fr' ? best.fr : best.ar}';
    return '📍 ${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}';
  }
}

// ================= Prayer + location =================
class Nx {
  final int i;
  final DateTime t;
  Nx(this.i, this.t);
}

class Svc {
  static CalculationParameters params() {
    CalculationParameters p;
    if (app.method == 'algeria') {
      p = CalculationMethod.muslim_world_league.getParameters();
      p.fajrAngle = 18;
      p.ishaAngle = 17;
    } else {
      p = CalculationMethod.values
          .firstWhere((e) => e.name == app.method, orElse: () => CalculationMethod.muslim_world_league)
          .getParameters();
    }
    p.madhab = app.hanafi ? Madhab.hanafi : Madhab.shafi;
    return p;
  }

  static List<DateTime> day(DateTime d) {
    final pt = PrayerTimes(Coordinates(app.lat, app.lng), DateComponents.from(d), params());
    return [pt.fajr, pt.sunrise, pt.dhuhr, pt.asr, pt.maghrib, pt.isha].map((e) => e.toLocal()).toList();
  }

  static Nx next(DateTime now, List<DateTime> today) {
    for (final i in const [0, 2, 3, 4, 5]) {
      if (today[i].isAfter(now)) return Nx(i, today[i]);
    }
    return Nx(0, day(DateTime(now.year, now.month, now.day + 1))[0]);
  }

  static DateTime? eventDate(Ev e, DateTime from, [int max = 420]) {
    for (int i = 0; i < max; i++) {
      final g = DateTime(from.year, from.month, from.day + i);
      final h = hijriOf(g);
      if (h[1] == e.m && h[2] == e.d) return g;
    }
    return null;
  }

  /// يرجع null عند النجاح أو مفتاح رسالة الخطأ
  static Future<String?> refreshLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return 'gps_off';
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return 'perm';
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low, timeLimit: const Duration(seconds: 20));
      await app.setLoc(pos.latitude, pos.longitude);
      Geo.reverse(pos.latitude, pos.longitude);
      return null;
    } catch (_) {
      return 'loc_fail';
    }
  }
}

// ================= Notifications =================
class Notif {
  static final p = FlutterLocalNotificationsPlugin();
  static bool _busy = false, _again = false;
  static String firstRaw = '';
  static void Function(String?)? onTap;

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
    } catch (_) {}
    await p.initialize(const InitializationSettings(android: AndroidInitializationSettings('ic_stat')),
        onDidReceiveNotificationResponse: (r) => onTap?.call(r.payload));
    final l = await muezzins();
    if (l.isNotEmpty) firstRaw = rawName(l.first);
  }

  static AndroidFlutterLocalNotificationsPlugin? get _a =>
      p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> ask() async {
    try {
      await _a?.requestNotificationsPermission();
      if (!(await _a?.canScheduleExactNotifications() ?? true)) await _a?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  static Future<List<String>> muezzins() async {
    try {
      final m = await AssetManifest.loadFromAssetBundle(rootBundle);
      final l = m.listAssets().where((a) {
        final x = a.toLowerCase();
        return a.startsWith('assets/adhan/') && (x.endsWith('.mp3') || x.endsWith('.ogg') || x.endsWith('.wav'));
      }).toList();
      l.sort();
      return l;
    } catch (_) {
      return [];
    }
  }

  static String rawName(String asset) {
    var n = asset.split('/').last;
    final dot = n.lastIndexOf('.');
    if (dot > 0) n = n.substring(0, dot);
    n = n.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_');
    if (!RegExp(r'^[a-z]').hasMatch(n)) n = 'a_$n';
    return n;
  }

  static AndroidNotificationDetails _adhanDetails() {
    final s = app.muezzin;
    return AndroidNotificationDetails(
      s.isEmpty ? 'adhan_default' : 'adhan_$s',
      tr('muezzin'),
      channelDescription: tr('muezzin'),
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: s.isEmpty ? null : RawResourceAndroidNotificationSound(s),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,
      visibility: NotificationVisibility.public,
      icon: 'ic_stat',
    );
  }

  static const _reminder = AndroidNotificationDetails('reminders_silent', 'Reminders',
      importance: Importance.high, priority: Priority.high, playSound: false, icon: 'ic_stat');

  static Future<void> stopAdhan() async {
    try {
      final l = await _a?.getActiveNotifications() ?? [];
      for (final n in l) {
        if ((n.channelId ?? '').startsWith('adhan_') && n.id != null) await p.cancel(n.id!);
      }
    } catch (_) {}
  }

  static Future<void> test() async {
    await p.show(9999, tr('adhan_t').replaceAll('{p}', tr('dhuhr')),
        tr('adhan_b').replaceAll('{c}', app.placeLabel.replaceAll('📍 ', '')),
        NotificationDetails(android: _adhanDetails()),
        payload: '2|${DateTime.now().millisecondsSinceEpoch}');
  }

  static Future<void> reschedule() async {
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      do {
        _again = false;
        await _do();
      } while (_again);
    } catch (_) {
    } finally {
      _busy = false;
    }
  }

  static Future<void> _do() async {
    await p.cancelAll();
    final exact = await _a?.canScheduleExactNotifications() ?? false;
    final mode = exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;
    final now = DateTime.now();
    final city = app.placeLabel.replaceAll('📍 ', '');
    Future<void> sched(int id, String t, String b, DateTime when, AndroidNotificationDetails d, {String? payload}) =>
        p.zonedSchedule(id, t, b, tz.TZDateTime.from(when, tz.local), NotificationDetails(android: d), payload: payload,
            androidScheduleMode: mode, uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);

    for (int d = 0; d < 14; d++) {
      final times = Svc.day(DateTime(now.year, now.month, now.day + d));
      for (final i in const [0, 2, 3, 4, 5]) {
        final t = times[i];
        if (!t.isAfter(now) || !app.adhanOn(i)) continue;
        final name = tr(pk[i]);
        await sched(d * 20 + i, tr('adhan_t').replaceAll('{p}', name), tr('adhan_b').replaceAll('{c}', city), t, _adhanDetails(),
            payload: '$i|${t.millisecondsSinceEpoch}');
        final pre = app.preMin;
        if (pre > 0) {
          final w = t.subtract(Duration(minutes: pre));
          if (w.isAfter(now)) {
            await sched(d * 20 + 10 + i, tr('pre_t').replaceAll('{p}', name).replaceAll('{m}', '$pre'), tr('pre_b'), w, _reminder);
          }
        }
      }
    }
    if (app.events) {
      for (int k = 0; k < evs.length; k++) {
        final e = evs[k];
        final g = Svc.eventDate(e, now, 90);
        if (g == null) continue;
        final at = DateTime(g.year, g.month, g.day, 8);
        if (at.isAfter(now)) await sched(800 + k * 2, e.name, tr('ev_b'), at, _reminder);
        final eve = DateTime(g.year, g.month, g.day - 1, 20);
        if (eve.isAfter(now) && (e.m == 9 && e.d == 1 || e.m == 10 && e.d == 1 || e.m == 12 && e.d == 10)) {
          await sched(801 + k * 2, tr('ev_tom').replaceAll('{e}', e.name), tr('ev_b'), eve, _reminder);
        }
      }
    }
  }
}

// ================= Quran data =================
class Quran {
  static Future<bool> ready() async =>
      Sqflite.firstIntValue(await DB.db.rawQuery('SELECT COUNT(*) FROM ayah')) == 6236;

  static Future<void> download() async {
    final r = await http
        .get(Uri.parse('https://api.alquran.cloud/v1/quran/quran-uthmani'))
        .timeout(const Duration(seconds: 120));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    await _import(utf8.decode(r.bodyBytes));
  }

  /// المصحف مضمّن داخل التطبيق أثناء البناء، فيعمل بدون إنترنت من أول تشغيل
  static Future<bool> fromAsset() async {
    try {
      if (await ready()) return true;
      await _import(await rootBundle.loadString('assets/quran/quran-uthmani.json'));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _import(String body) async {
    final surahs = ((jsonDecode(body) as Map)['data'] as Map)['surahs'] as List;
    final b = DB.db.batch();
    b.delete('ayah');
    b.delete('surah');
    for (final s in surahs) {
      final sn = s['number'] as int;
      b.insert('surah', {
        'n': sn,
        'name': s['name'],
        'en': s['englishName'],
        'cnt': s['numberOfAyahs'],
        'type': s['revelationType'],
      });
      for (final a in (s['ayahs'] as List)) {
        final n = a['numberInSurah'] as int;
        var text = (a['text'] as String).trim();
        if (n == 1 && sn != 1 && sn != 9) {
          final w = text.split(' ');
          if (w.length > 4 && norm(w[0]) == 'بسم') text = w.sublist(4).join(' ');
        }
        b.insert('ayah', {'g': a['number'], 's': sn, 'n': n, 'text': text, 'norm': norm(text), 'juz': a['juz'], 'page': a['page']});
      }
    }
    await b.commit(noResult: true);
    if (!await ready()) throw Exception('incomplete');
  }

  static Future<bool> editionReady(String ed) async =>
      (Sqflite.firstIntValue(await DB.db.rawQuery('SELECT COUNT(*) FROM tafsir WHERE ed=?', [ed])) ?? 0) >= 6000;

  static Future<void> downloadEdition(String ed) async {
    final r = await http.get(Uri.parse('https://api.alquran.cloud/v1/quran/$ed')).timeout(const Duration(seconds: 120));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    await _importEd(ed, utf8.decode(r.bodyBytes));
  }

  static Future<bool> editionFromAsset(String ed) async {
    try {
      if (await editionReady(ed)) return true;
      await _importEd(ed, await rootBundle.loadString('assets/quran/$ed.json'));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _importEd(String ed, String body) async {
    final surahs = ((jsonDecode(body) as Map)['data'] as Map)['surahs'] as List;
    final b = DB.db.batch();
    b.delete('tafsir', where: 'ed=?', whereArgs: [ed]);
    for (final s in surahs) {
      for (final a in (s['ayahs'] as List)) {
        b.insert('tafsir', {'ed': ed, 'g': a['number'], 'text': a['text']}, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
    await b.commit(noResult: true);
    if (!await editionReady(ed)) throw Exception('incomplete');
  }
}

// ================= Offline recitations =================
class Aud {
  static String url(String rec, int g) => 'https://cdn.islamic.network/quran/audio/128/$rec/$g.mp3';

  static Future<String> dir(String rec) async {
    final d = Directory('${await getDatabasesPath()}/audio/$rec');
    if (!await d.exists()) await d.create(recursive: true);
    return d.path;
  }

  static bool has(String dir, int g) {
    final f = File('$dir/$g.mp3');
    return f.existsSync() && f.lengthSync() > 0;
  }

  static bool ready(String dir, int first, int cnt) {
    for (int i = 0; i < cnt; i++) {
      if (!has(dir, first + i)) return false;
    }
    return true;
  }

  static Future<void> downloadSurah(String rec, int first, int cnt,
      {void Function(int done)? onProgress, bool Function()? cancelled}) async {
    final d = await dir(rec);
    int done = 0, next = 0;
    Future<void> worker() async {
      while (true) {
        if (cancelled?.call() == true) return;
        final i = next++;
        if (i >= cnt) return;
        final g = first + i;
        if (!has(d, g)) {
          final r = await http.get(Uri.parse(url(rec, g))).timeout(const Duration(seconds: 60));
          if (r.statusCode != 200 || r.bodyBytes.isEmpty) throw Exception('http ${r.statusCode}');
          final tmp = File('$d/$g.part');
          await tmp.writeAsBytes(r.bodyBytes, flush: true);
          await tmp.rename('$d/$g.mp3');
        }
        done++;
        onProgress?.call(done);
      }
    }

    await Future.wait([for (int k = 0; k < 3; k++) worker()]);
  }

  static Future<void> deleteSurah(String rec, int first, int cnt) async {
    final d = await dir(rec);
    for (int i = 0; i < cnt; i++) {
      final f = File('$d/${first + i}.mp3');
      if (f.existsSync()) await f.delete();
    }
  }
}

// ================= Geocoding (OpenStreetMap Nominatim) =================
class Geo {
  static const _h = {'User-Agent': 'NurAlIslamAdhani/1.1 (Android prayer app)'};

  static Future<List<Map<String, Object>>> _q(String q, bool dz) async {
    final u = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': q,
      'format': 'jsonv2',
      'limit': '10',
      'accept-language': app.lang,
      if (dz) 'countrycodes': 'dz',
    });
    final r = await http.get(u, headers: _h).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    final l = jsonDecode(utf8.decode(r.bodyBytes)) as List;
    return [
      for (final e in l)
        <String, Object>{
          'name': (e['display_name'] as String).split(',').map((x) => x.trim()).take(3).join('، '),
          'lat': double.parse(e['lat'] as String),
          'lng': double.parse(e['lon'] as String),
        }
    ];
  }

  static Future<List<Map<String, Object>>> search(String q) async {
    final r = await _q(q, true);
    return r.isNotEmpty ? r : await _q(q, false);
  }

  static Future<void> reverse(double lat, double lng) async {
    try {
      final u = Uri.https('nominatim.openstreetmap.org', '/reverse',
          {'lat': '$lat', 'lon': '$lng', 'format': 'jsonv2', 'zoom': '12', 'accept-language': app.lang});
      final r = await http.get(u, headers: _h).timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return;
      final a = (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['address'] as Map?;
      if (a == null) return;
      final n = (a['city'] ?? a['town'] ?? a['village'] ?? a['municipality'] ?? a['suburb'] ?? a['county'] ?? a['state']) as String?;
      if (n == null || n.isEmpty) return;
      await DB.set('gnlat', lat);
      await DB.set('gnlng', lng);
      await app.set('gname', n);
    } catch (_) {}
  }

  static Future<List<dynamic>> _overpass(String q) async {
    final r = await http
        .post(Uri.parse('https://overpass-api.de/api/interpreter'), headers: _h, body: {'data': q})
        .timeout(const Duration(seconds: 45));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    return (jsonDecode(utf8.decode(r.bodyBytes)) as Map)['elements'] as List;
  }

  /// بلديات ولاية (index من 0 إلى 57)
  static Future<List<Map<String, Object>>> communes(int w) async {
    final code = 'DZ-${two(w + 1)}';
    final els = await _overpass(
        '[out:json][timeout:30];rel["ISO3166-2"="$code"]["boundary"="administrative"];map_to_area->.a;rel(area.a)["boundary"="administrative"]["admin_level"="8"];out center tags;');
    final out = <Map<String, Object>>[];
    for (final e in els) {
      final t = (e['tags'] as Map?) ?? {};
      final c = e['center'] as Map?;
      final n = (app.lang == 'fr' ? (t['name:fr'] ?? t['name:en'] ?? t['name']) : (t['name:ar'] ?? t['name'])) as String?;
      if (n == null || c == null) continue;
      out.add(<String, Object>{'name': n, 'lat': (c['lat'] as num).toDouble(), 'lng': (c['lon'] as num).toDouble()});
    }
    out.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
    return out;
  }

  static Future<List<Map<String, Object>>> mosques(double lat, double lng, int radius) async {
    final els = await _overpass(
        '[out:json][timeout:30];(node["amenity"="place_of_worship"]["religion"="muslim"](around:$radius,$lat,$lng);way["amenity"="place_of_worship"]["religion"="muslim"](around:$radius,$lat,$lng););out center tags 80;');
    final out = <Map<String, Object>>[];
    for (final e in els) {
      final c = e['center'] as Map?;
      final la = (e['lat'] ?? c?['lat']) as num?;
      final lo = (e['lon'] ?? c?['lon']) as num?;
      if (la == null || lo == null) continue;
      final t = (e['tags'] as Map?) ?? {};
      final n = (t['name:ar'] ?? t['name'] ?? t['name:fr'] ?? '') as String;
      out.add(<String, Object>{
        'name': n,
        'lat': la.toDouble(),
        'lng': lo.toDouble(),
        'd': Geolocator.distanceBetween(lat, lng, la.toDouble(), lo.toDouble()),
      });
    }
    out.sort((a, b) => (a['d'] as double).compareTo(b['d'] as double));
    return out.take(40).toList();
  }
}
