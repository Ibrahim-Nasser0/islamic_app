# 🕊️ زاد المسلم | Zad Al-Muslim

<div align="center">

<img src="assets/images/app_logo.png" alt="Zad Al-Muslim Logo" width="120" />

### رفيقك اليومي في الصلاة والقرآن والأذكار — بلا إعلانات ولا تتبع
**An offline-first Flutter Islamic companion with infinite native Android (`adhan2`) and iOS (`Swift` + `BGTaskScheduler`) Adhan & Azkar engines, Drift SQLite storage, and zero ads or tracking.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android Native](https://img.shields.io/badge/Android-Kotlin%20%2B%20adhan2%20%2B%20AlarmClock-3DDC84?logo=android&logoColor=white)](#-محرك-الأذان-اللانهائي-بلا-إنترنت--infinite-offline-engine)
[![iOS Native](https://img.shields.io/badge/iOS-Swift%2060--Slot%20Cap%20%2B%20BGTaskScheduler-000000?logo=apple&logoColor=white)](ios/NATIVE_IOS_SETUP.md)
[![Storage](https://img.shields.io/badge/Storage-Drift%20SQLite-0D9488)](#-التقنيات-المستخدمة--tech-stack)
[![License](https://img.shields.io/badge/License-Waqf%20%2F%20Open%20Source-teal)](#-صدقة-جارية--waqf)

> **﴿ وَتَزَوَّدُوا فَإِنَّ خَيْرَ الزَّادِ التَّقْوَىٰ وَاتَّقُونِ يَا أُولِي الْأَلْبَابِ ﴾** — *[سورة البقرة: 197]*

</div>

---

## ✨ المميزات الرئيسية | Key Features

| الميزة | الوصف المختصر |
| :--- | :--- |
| **الشاشة الرئيسية المتكيفة وشريط التنقل** | واجهة `CustomScrollView` مع بطاقة رئيسية مقصوصة الحواف ناعمة الظل (`KaabaAtmosphericHeroCard` + `HeroCardNextPrayerRow`)، وشريط علوي مثبّت (`CompactPinnedHeroCard`)، وشريط تنقل سفلي باستجابة لمسية متدرجة (`MorphingNavBar` + `AppHaptics`). |
| **مواقيت الصلاة والقبلة** | حساب فلكي محلي دون إنترنت عبر `adhan` مع GPS أو اختيار المدينة يدوياً، وبوصلة قبلة تفاعلية. |
| **محرك الأذان اللانهائي وشاشة القفل** | جدولة متدحرجة ذاتية التجديد في الخلفية لنظامَي Android (`com.batoulapps.adhan:adhan2`) وiOS (`IosPrayerCalculator` + `BGAppRefreshTask`) تعمل فوق شاشة القفل دون حاجة لفتح التطبيق. |
| **المصحف والوِرد اليومي والأدعية** | تلاوة القرآن بالرسم العثماني مع البحث والإشارات، ومتتبع **الوِرد القرآني اليومي**، والتقويم الهجري الكامل بمواقيته وضبط تحري الهلال (`-4` إلى `+4` أيام)، ومكتبة الأدعية الشاملة في Drift. |
| **لوحة إحصاءات العبادات والمواسم** | متابعة الصلوات الخمس والصيام والتسبيح وحالة الختمة، مع وضع رمضان والإمساكية الفلكية وتكبيرات وسنن العيد. |
| **منظومة التنبيهات والأصوات الكاملة** | تخصيص تنبيه ما قبل الأذان (`5/10/15 د` + نداء باسم الصلاة/ZEDGE/نغمة هادئة)، وتذكير **«صلِّ على محمد ﷺ»** بساعات الهدوء القابلة للتعديل، ومشغّل وتكبيرات العيد وتنبيهات السحور والتراويح والليالي الوترية. |
| **الأذكار والسبحة الإلكترونية** | أذكار مؤقتة حسب الوقت ومزامنة ثنائية مع نافذة شاشة القفل، وسبحة تفاعلية بوضعَي الحر والوِرد. |
| **المساجد القريبة والحديث** | خريطة `OpenStreetMap` للمساجد القريبة عند الطلب فقط، ومكتبة أحاديث نبوية محلية بالكامل. |
| **الخصوصية وتشخيص الجاهزية** | شاشة **سياسة الخصوصية** داخل الإعدادات وقائمة فحص الجاهزية (`PermissionsChecklistSheet`) مع شارة حالة التغطية التلقائية (`AlarmCoverageBadge`). |

---

## 🕰️ محرك الأذان اللانهائي بلا إنترنت | Infinite Offline Engine

تمت معالجة توقف الأذان عند عدم فتح التطبيق لفترات طويلة عبر حساب فلكي وتجديد ذاتي بالكامل داخل الطبقة الأصلية:

| المنصة | الآلية والتفاصيل التقنية |
| :--- | :--- |
| **Android (`Kotlin`)** | يعتمد على **`com.batoulapps.adhan:adhan2:0.0.7`** (`NativeCalendarCache.kt` + `NativeHijriHelper.kt`) لحساب الـ **14 يوماً** القادمة لا محدوداً من الإحداثيات المحفوظة وإعدادات المذهب (`Egyptian` / `Shafi`)، مع تجديد يومي تلقائي عبر `AlarmReplenishReceiver` (`03:15 AM`) و`AlarmReplenishJobService` و`NativeBootReceiver` والمستقبلات دون حد زمني. |
| **iOS (`Swift`)** | يطبّق حاسبة صلاة فلكية مكافئة بـ Swift (`IosPrayerCalculator.swift`) ومجدول (`IosAlarmScheduler.swift`) يرتب التنبيهات زمنياً بسقف **60** إشعار صلاة وتنبيه مسبق ضمن حد Apple البالغ 64 إشعاراً (مع إشعارَي أذكار يوميين متكررين)، وحل سباق الإلغاء غير المتزامن، والتجديد عبر `BGAppRefreshTask` ودورة حياة التطبيق (`AppDelegate.swift` + `Info.plist`). |
| **جسر Flutter وتشخيص التغطية** | يمرر `PrayerAlarmScheduler` الإحداثيات ومعايير الحساب إلى `NativeAlarmBridgeService`، ويعرض `PermissionReadinessCubit` + `AlarmCoverageBadge` (`AlarmCoverageStatus`) حالة التغطية المتواصلة (`infiniteCalculation`). |

---

## 🎙️ المصادر الصوتية والشرعية | Credits & Sources

- **تسجيلات صوت الأذان (مكة المكرمة، عبد الباسط عبد الصمد، مشاري العفاسي)**: مأخوذة من موقع **[islamweb.net](https://www.islamweb.net)** ومضمّنة محلياً للعمل دون اتصال بالإنترنت.
- **تكبيرات العيد (الحرم المكي — الشيخ علي ملا)**: من تسجيلات الحرمين عبر **[Archive.org (`EidTakbirBySheikhAliMullah`)](https://archive.org/details/EidTakbirBySheikhAliMullah)**.
- **صوت تذكير «صلِّ على محمد ﷺ»**: مقطع التنبيه للمبدع **`Ahmed_AbdElnaser`** عبر **[ZEDGE (`notification-sounds/b26c`)](https://www.zedge.net/notification-sounds/52c7f4e7-c53f-487b-8545-0869994bb26c)**.
- **نداء ما قبل الأذان القصير**: مقطع تنبيه الأذان للمبدع **`3mrmokhtar`** عبر **[ZEDGE (`notification-sounds/e187`)](https://www.zedge.net/notification-sounds/51fc9794-83f7-4161-960f-c80aeb52e187)**.
- **نداء ما قبل الأذان الناطق باسم الصلاة والنغمة الهادئة**: مقاطع صوتية مضبوطة بالتشكيل الفصيح عبر `Edge Arabic Neural Voice` مع نغمة رنين توافقية مولّدة محلياً (`pre_adhan_chime.wav`).
- **النصوص المقدسة**: تبقى آيات القرآن الكريم والأذكار والأدعية النبوية وصيغ التكبيرات والصلاة على النبي ﷺ بنصها العربي الأصيل في جميع لغات التطبيق (`ar` / `en`).

---

## 🏗️ هيكلية المشروع | Architecture

يتبع المشروع معمارية **Clean Architecture + MVVM (`BLoC / Cubit`)** مع قاعدة بيانات **Drift SQLite** وحقن اعتماديات عبر **GetIt**:

```text
lib/
├── core/
│   ├── config/         # AppConfig (الهوية ومصدر صوت الأذان)
│   ├── database/       # AppDatabase (Drift SQLite) + DAOs + SharedPrefsToDriftMigrator
│   ├── di/             # تسجيل GetIt (lib/core/di/injection_container.dart)
│   ├── routes/         # Routes & AppRouter
│   ├── services/       # native/ (NativeAlarmBridgeService, AlarmCoverageStatus) & notification/
│   ├── theme/          # Semantic ThemeExtensions (بدون أي شروط isDark)
│   └── widgets/        # المكونات الموحدة (AppDialogs, MorphingNavBar, AlarmCoverageBadge...)
├── features/
│   ├── adhan/          # شاشة الأذان والتنبيهات
│   ├── azkar/          # الأذكار اليومية والمؤقتة والمزامنة الأصلية
│   ├── hadith/         # كتب الحديث وشروحها
│   ├── home/           # CustomScrollView + Hero Card + Pinned Hero + Timed Azkar + Daily Wird
│   ├── mosques/        # خريطة ودليل المساجد القريبة (Photon / Overpass / OSM)
│   ├── onboarding/     # شرائح التهيئة وميثاق الأذونات
│   ├── qibla/          # بوصلة القبلة
│   ├── quran/          # المصحف الشريف والوِرد اليومي
│   ├── settings/       # الإعدادات، اختيار المؤذن، وشاشة سياسة الخصوصية
│   ├── splash/         # الإطلاق الذكي وتوجيه الإشعارات
│   └── tasbeeh/        # السبحة الإلكترونية وسجلات الأوراد
└── main.dart
```

<details>
<summary>📂 الطبقات الأصلية (Android Kotlin & iOS Swift)</summary>

- **Android (`android/app/src/main/kotlin/com/example/islamic_app/alarm/`)**: `NativeAlarmScheduler.kt`, `NativeCalendarCache.kt`, `NativeHijriHelper.kt`, `NativeAlarmReplenisher.kt`, `NativeAlarmDispatcher.kt`, `NativeScheduleStore.kt`, `AdhanForegroundService.kt`, `SanctuaryLockActivity.kt`, `AdhanLockPresenter.kt`, `AzkarLockPresenter.kt`, `Receivers.kt`, `NativeMethodChannelHandler.kt`.
- **iOS (`ios/`)**: `Runner/AppDelegate.swift`, `Runner/IosPrayerCalculator.swift`, `Runner/IosAlarmScheduler.swift`, `Runner/NativeSanctuarySheet.swift`, `ZadNotificationUI/NotificationViewController.swift`, راجع [ios/NATIVE_IOS_SETUP.md](ios/NATIVE_IOS_SETUP.md).

</details>

---

## 🛠️ التقنيات المستخدمة | Tech Stack

| التقنية | الدور |
| :--- | :--- |
| `flutter_bloc` / `bloc` | إدارة الحالة (MVVM / Cubit) |
| `drift` / `drift_flutter` | التخزين المحلي المنظّم (SQLite) |
| `get_it` / `dartz` | حقن الاعتماديات ومعالجة الأخطاء الوظيفية |
| `easy_localization` | التعريب الكامل (`assets/lang/ar.json` & `en.json`) |
| `adhan` / `com.batoulapps.adhan:adhan2` | حساب مواقيت الصلاة محلياً في Flutter وAndroid الأصلي |
| `geolocator` / `flutter_compass` | الموقع المحلي وبوصلة القبلة |
| `flutter_map` / `dio` | خرائط المساجد القريبة (`OpenStreetMap`) |
| `UserNotifications` / `BGTaskScheduler` | جدولة وتجديد الإشعارات بالخلفية على iOS |

---

## 📦 إعداد النشر على Google Play | Release & Play Store Config

| الإعداد | التفاصيل |
| :--- | :--- |
| **Application ID** | `com.ibrahimnasser.zadalmuslim` في `android/app/build.gradle.kts` |
| **توقيع الإصدار (Release Signing)** | يقرأ `android/key.properties` محلياً عند التوقيع ويسقط بأمان للتوقيع التجريبي عند غيابه (مستبعد مع `*.jks` في `.gitignore`). |
| **الصلاحيات** | يستخدم `SCHEDULE_EXACT_ALARM` و`USE_FULL_SCREEN_INTENT` و`FOREGROUND_SERVICE_MEDIA_PLAYBACK` مع استبعاد الأذونات المقيدة (`USE_EXACT_ALARM` و`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`). |
| **رابط سياسة الخصوصية** | صفحة `/privacy` في الموقع التعريفي الرسمي (`islamic_app_landing`) مطابقة تماماً لشاشة الخصوصية داخل التطبيق. |

---

## 🤲 صدقة جارية | Waqf

تطبيق **زاد المسلم** مجاني بالكامل وخالٍ من الإعلانات والتتبع، متاح كصدقة جارية لوجه الله تعالى.
