import os, re, shutil, glob

A = 'android/app'
MAIN = A + '/src/main'

# ---- Manifest ----
mp = MAIN + '/AndroidManifest.xml'
m = open(mp, encoding='utf-8').read()
perms = ['INTERNET', 'ACCESS_FINE_LOCATION', 'ACCESS_COARSE_LOCATION', 'POST_NOTIFICATIONS',
         'SCHEDULE_EXACT_ALARM', 'RECEIVE_BOOT_COMPLETED', 'VIBRATE', 'WAKE_LOCK', 'USE_FULL_SCREEN_INTENT']
add = ''.join('    <uses-permission android:name="android.permission.%s"/>\n' % p
              for p in perms if 'android.permission.%s"' % p not in m)
q = '' if '<queries>' in m else '    <queries><intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent></queries>\n'
m = m.replace('<application', add + q + '    <application', 1)
m = re.sub(r'android:label="[^"]*"', 'android:label="صلاتي"', m, count=1)
if 'android:showWhenLocked' not in m:
    m = m.replace('android:name=".MainActivity"', 'android:name=".MainActivity" android:showWhenLocked="true" android:turnScreenOn="true"', 1)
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
    # ---- توقيع ثابت: حتى يُثبَّت كل تحديث فوق النسخة القديمة بدون حذفها ----
    if os.path.exists('release.keystore'):
        if kts:
            sc = ('signingConfigs {\n        create("release") {\n            storeFile = rootProject.file("../release.keystore")\n'
                  '            storePassword = "R1JQ1JUpTaRM5vgRMwlEQ2"\n            keyAlias = "salati"\n            keyPassword = "R1JQ1JUpTaRM5vgRMwlEQ2"\n        }\n    }\n    buildTypes {')
            g = g.replace('signingConfigs.getByName("debug")', 'signingConfigs.getByName("release")')
        else:
            sc = ("signingConfigs {\n        release {\n            storeFile rootProject.file('../release.keystore')\n"
                  "            storePassword 'R1JQ1JUpTaRM5vgRMwlEQ2'\n            keyAlias 'salati'\n            keyPassword 'R1JQ1JUpTaRM5vgRMwlEQ2'\n        }\n    }\n    buildTypes {")
        g = g.replace('buildTypes {', sc, 1)
        g = g.replace('signingConfigs.debug', 'signingConfigs.release')
        print('signing: fixed release keystore')
    else:
        print('WARNING: release.keystore missing, using debug signing (updates will not install over old versions)')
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
    <path android:fillColor="#D4AF37" android:pathData="M54,22 a7,7 0 1,0 0.01,0 z"/>
    <path android:fillColor="#0B3D2E" android:pathData="M57,20 a6,6 0 1,0 0.01,0 z"/>
    <path android:fillColor="#D4AF37" android:pathData="M53,32 h2 v8 h-2 z"/>
    <path android:fillColor="#D4AF37" android:pathData="M34,68 C34,52 44,46 54,40 C64,46 74,52 74,68 Z"/>
    <path android:fillColor="#D4AF37" android:pathData="M25,50 h5 v20 h-5 z"/>
    <path android:fillColor="#D4AF37" android:pathData="M24,50 L27.5,42 L31,50 Z"/>
    <path android:fillColor="#D4AF37" android:pathData="M78,50 h5 v20 h-5 z"/>
    <path android:fillColor="#D4AF37" android:pathData="M77,50 L80.5,42 L84,50 Z"/>
    <path android:fillColor="#D4AF37" android:pathData="M24,68 h60 v6 h-60 z"/>
    <path android:fillColor="#0B3D2E" android:pathData="M49,68 v-7 a5,5 0 0,1 10,0 v7 z"/>
</vector>
''')
open(MAIN + '/res/mipmap-anydpi-v26/ic_launcher.xml', 'w').write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/nur_icon_bg"/>
    <foreground android:drawable="@drawable/ic_launcher_fg"/>
</adaptive-icon>
''')
print('patched')
