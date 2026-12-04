import os, re, shutil, glob

A = 'android/app'
MAIN = A + '/src/main'

# ---- Manifest ----
mp = MAIN + '/AndroidManifest.xml'
m = open(mp, encoding='utf-8').read()
perms = ['INTERNET', 'ACCESS_FINE_LOCATION', 'ACCESS_COARSE_LOCATION', 'POST_NOTIFICATIONS',
         'SCHEDULE_EXACT_ALARM', 'RECEIVE_BOOT_COMPLETED', 'VIBRATE', 'WAKE_LOCK']
add = ''.join('    <uses-permission android:name="android.permission.%s"/>\n' % p
              for p in perms if 'android.permission.%s"' % p not in m)
q = '' if '<queries>' in m else '    <queries><intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent></queries>\n'
m = m.replace('<application', add + q + '    <application', 1)
m = re.sub(r'android:label="[^"]*"', 'android:label="نور الإسلام – أذاني"', m, count=1)
if 'ScheduledNotificationReceiver' not in m:
    rec = '''
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
    '''
    m = m.replace('</application>', rec + '</application>', 1)
open(mp, 'w', encoding='utf-8').write(m)

# ---- Gradle: desugaring + no minify (keeps raw sounds & notification plugin safe) ----
for name in ('build.gradle', 'build.gradle.kts'):
    p = A + '/' + name
    if not os.path.exists(p):
        continue
    g = open(p, encoding='utf-8').read()
    kts = name.endswith('.kts')
    ds = 'isCoreLibraryDesugaringEnabled = true' if kts else 'coreLibraryDesugaringEnabled true'
    g = g.replace('compileOptions {', 'compileOptions {\n        ' + ds, 1)
    mn = ('isMinifyEnabled = false\n            isShrinkResources = false' if kts
          else 'minifyEnabled false\n            shrinkResources false')
    g = re.sub(r'(buildTypes\s*\{\s*(?:getByName\("release"\)|release)\s*\{)',
               lambda x: x.group(1) + '\n            ' + mn, g, count=1)
    dep = ('coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")' if kts
           else "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'")
    g += '\ndependencies {\n    ' + dep + '\n}\n'
    open(p, 'w', encoding='utf-8').write(g)

# ---- Adhan sounds -> res/raw ----
def raw(n):
    n = os.path.splitext(n)[0].lower()
    n = re.sub(r'[^a-z0-9_]', '_', n)
    if not re.match(r'[a-z]', n):
        n = 'a_' + n
    return n

os.makedirs(MAIN + '/res/raw', exist_ok=True)
for f in glob.glob('assets/adhan/*'):
    ext = os.path.splitext(f)[1].lower()
    if ext in ('.mp3', '.ogg', '.wav'):
        shutil.copy(f, MAIN + '/res/raw/' + raw(os.path.basename(f)) + ext)
open(MAIN + '/res/raw/keep.xml', 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources xmlns:tools="http://schemas.android.com/tools" tools:keep="@raw/*" />\n')

# ---- Icons ----
os.makedirs(MAIN + '/res/drawable', exist_ok=True)
os.makedirs(MAIN + '/res/values', exist_ok=True)
os.makedirs(MAIN + '/res/mipmap-anydpi-v26', exist_ok=True)
open(MAIN + '/res/values/nur_colors.xml', 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources><color name="nur_icon_bg">#0B3D2E</color></resources>\n')
open(MAIN + '/res/drawable/ic_stat.xml', 'w').write('''<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="24dp" android:height="24dp" android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#FFFFFFFF" android:pathData="M18.5,4.4 A10,10 0 1,0 18.5,19.6 A8,8 0 1,1 18.5,4.4 Z"/>
</vector>
''')
open(MAIN + '/res/drawable/ic_launcher_fg.xml', 'w').write('''<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#D4AF37" android:pathData="M32,54 a22,22 0 1,0 44,0 a22,22 0 1,0 -44,0 z"/>
    <path android:fillColor="#0B3D2E" android:pathData="M44,49 a19,19 0 1,0 38,0 a19,19 0 1,0 -38,0 z"/>
    <path android:fillColor="#D4AF37" android:pathData="M69,38 a3,3 0 1,0 6,0 a3,3 0 1,0 -6,0 z"/>
</vector>
''')
open(MAIN + '/res/mipmap-anydpi-v26/ic_launcher.xml', 'w').write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/nur_icon_bg"/>
    <foreground android:drawable="@drawable/ic_launcher_fg"/>
</adaptive-icon>
''')
print('patched')
