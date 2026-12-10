# 🕊️ زاد المسلم | Zad Al-Muslim

<div align="center">

<img src="assets/images/app_logo.png" alt="Zad Al-Muslim Logo" width="120" />

### رفيقك اليومي في الصلاة والقرآن والأذكار — بلا إعلانات ولا تتبع
**An offline-first Flutter Islamic companion crafted with the *Celestial Sanctuary* design language, infinite native Android (`adhan2`) & iOS (`Swift`) alarm engines, Drift SQLite storage, and zero ads or tracking.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android Native](https://img.shields.io/badge/Android-Kotlin%20%2B%20adhan2-3DDC84?logo=android&logoColor=white)](#native-engine)
[![iOS Native](https://img.shields.io/badge/iOS-Swift%20%2B%20BGTaskScheduler-000000?logo=apple&logoColor=white)](ios/NATIVE_IOS_SETUP.md)
[![Storage](https://img.shields.io/badge/Storage-Drift%20SQLite-0D9488)](#architecture)
[![Tests](https://img.shields.io/badge/Tests-111%20Passing%20(31%20Suites)-10B981)](#tech-stack-qa)
[![License](https://img.shields.io/badge/Waqf-Free%20%26%20Ad--Free-teal)](#waqf)

> **﴿ وَتَزَوَّدُوا فَإِنَّ خَيْرَ الزَّادِ التَّقْوَىٰ وَاتَّقُونِ يَا أُولِي الْأَلْبَابِ ﴾** — *[سورة البقرة: 197]*

[نظرة عامة](#overview) · [المميزات والوظائف](#capabilities) · [المحرك الأصلي اللانهائي](#native-engine) · [نظام التصميم](#design-system) · [المعمارية](#architecture) · [التقنيات والجودة](#tech-stack-qa) · [المصادر الصوتية](#credits) · [الخصوصية والنشر](#privacy-release)

</div>

---

<a id="overview"></a>
## 1. 🎯 نظرة عامة وقيمة المنتج | Product Overview

**زاد المسلم** تطبيق إسلامي شامل يعمل **بلا إنترنت أولاً (Offline-First)**، صُمّم لحل أبرز مشكلات تطبيقات المواقيت التقليدية: توقف الأذان بعد أيام من عدم فتح التطبيق، تشتّت الواجهات وكثرة الإعلانات، وغياب المتابعة اليومية للعبادات.

| الركيزة | ما يقدّمه التطبيق |
| :--- | :--- |
| **اعتمادية بلا حدود** | حساب فلكي وتجديد ذاتي للمواعيد داخل الطبقة الأصلية (Android Kotlin & iOS Swift) يعمل فوق شاشة القفل دون الحاجة لفتح التطبيق أو الاتصال بالإنترنت. |
| **تجربة هادئة بلا تشتيت** | لغة تصميم **Celestial Sanctuary** المتكيفة بين الوضعين الفاتح والداكن بظلال ناعمة وتفاعلات لمسية مدروسة، وبصفر إعلانات أو تتبع. |
| **متابعة عبادية متكاملة** | ربط مباشر بين مواقيت الصلاة، إشعار المتابعة بعد الأذان، الأذكار المؤقتة، الوِرد القرآني، السبحة، ولوحة الإحصاءات اليومية. |
| **خصوصية مطلقة** | جميع بيانات العبادة والتفضيلات تُحفظ محلياً في `Drift SQLite`؛ ولا يُستخدم الإنترنت إلا عند طلب خريطة المساجد القريبة اختيارياً. |

---

<a id="capabilities"></a>
## 2. ✨ المميزات والوظائف | Product Capabilities

### 🏠 الشاشة الرئيسية والتنقل | Home & Navigation
- **البطاقة الرئيسية التفاعلية (`KaabaAtmosphericHeroCard`)**: عرض الصلاة القادمة والعد التنازلي وشريط التقدم واليوم الهجري والموقع وملخص سريع لليوم، تتحوّل بسلاسة أثناء التمرير إلى شريط علوي مثبّت (`CompactPinnedHeroCard`).
- **شريط الصلوات اليومية (`TodayPrayersHorizontalList`)**: تمركز تلقائي على الصلاة القادمة مع 4 حالات بصرية واضحة (القادمة، المؤدّاة، الفائتة غير المسجّلة، والشروق غير القابل للنقر).
- **الاختصارات السريعة والبطاقات التحريرية الموحدة**: اختصارات سريعة بإطار ثماني إسلامي (`OctagonalIconFrame`) تضم إحصاءات العبادة والقبلة والمساجد والمواسم، مع بطاقة تحريرية موحدة (`SanctuaryEditorialCard`) لكلٍّ من **حديث اليوم**، **أذكار الوقت الحالي** (مع انتقال مباشر لتبويب الأذكار)، و**الوِرد القرآني اليومي**.
- **شريط التنقل السفلي (`MorphingNavBar`)**: تنقل متكيف بين التبويبات الرئيسية باستجابة لمسية (`AppHaptics`).

### 🕌 مواقيت الصلاة، المتابعة الذكية، والقبلة | Prayer Times, Check-In & Qibla
- **حساب فلكي محلي دقيق**: حساب المواقيت دون اتصال عبر `adhan` مع دعم الموقع عبر GPS أو الاختيار اليدوي للمدينة، وضبط طريقة الحساب والمذهب الفقهي.
- **متابعة الصلاة بعد الأذان (Post-Prayer Check-In)**: إشعار لطيف بعد كل صلاة بمدة يختارها المستخدم (`15 · 20 · 30 · 45 · 60 د` أو أي رقم مخصص بين `5` و`120` دقيقة بضبط `±5`)، يحتوي على زرَّي تفاعل فوري من الإشعار دون فتح التطبيق:
  - **«صلّيت ✓»**: يسجّل الصلاة فوراً في قاعدة البيانات بتزامن مضمون (`idempotent`) ويُغلق الإشعار.
  - **«لم أصلِّ بعد (ذكّرني)»**: يجدول تذكيراً لطيفاً واحداً (`10 / 15 / 20 د`) بشرط أن يسبق الصلاة التالية.
  - **الكتم الذكي (Smart Suppression)**: إذا سجّل المستخدم الصلاة من التطبيق مسبقاً، يُكتم إشعار المتابعة لتلك الصلاة تلقائياً، ويمكن تعطيل الميزة أو كتم صوتها بالكامل من الإعدادات.
- **بوصلة القبلة التفاعلية**: تحديد اتجاه الكعبة المشرفة لحظياً عبر حساسات الجهاز (`flutter_compass`) مع عرض الزاوية والمسافة.

### 📖 القرآن الكريم، الأذكار، الحديث، والأدعية | Sacred Content Library
- **المصحف الشريف والوِرد اليومي**: قراءة القرآن بالرسم العثماني مع البحث والإشارات المرجعية وتتبع **الوِرد القرآني اليومي** والختمات.
- **الأذكار والسبحة الإلكترونية**: تصنيف الأذكار حسب الوقت (الصباح، المساء، بعد الصلاة، مع **فصل أذكار النوم عن أذكار الاستيقاظ**)، مزامنة ثنائية مع نافذة أذكار شاشة القفل، وسبحة إلكترونية بوضعَي **الحر** و**الوِرد**.
- **مكتبة الأحاديث والأدعية المحلية**: قاعدة بيانات Drift مستقلة للحديث النبوي (`HadithCatalogDatabase`) تدعم البحث الفوري والتصفية حسب الكتب، إلى جانب مكتبة أدعية مصنّفة بالكامل في Drift.

### 📊 لوحة العبادات، التقويم الهجري، والمواسم | Worship Analytics, Hijri & Seasons
- **لوحة إحصاءات العبادات (`WorshipDashboard`)**: متابعة الصلوات الخمس، الصيام، التسبيح، تقدّم الختمة، وسلاسل الالتزام اليومي (Streaks) مع تسجيل فوري للصلوات.
- **التقويم الهجري الكامل**: عرض شهري ومناسبات إسلامية ومواقيت كل يوم، مع إمكانية تعديل **تحرّي الهلال من `-4` إلى `+4` أيام**.
- **المواسم (رمضان والعيد)**: وضع رمضان والإمساكية الفلكية وتنبيهات السحور والتراويح والليالي الوترية، ومشغّل **تكبيرات العيد** وسننه.

### 🗺️ دليل المساجد القريبة | Nearby Mosques Sanctuary
- خريطة تفاعلية عبر `OpenStreetMap` (تعمل عند الطلب فقط) مع دوائر النطاق الجغرافي، وبطاقات مساجد عائمة قابلة للتمرير (`MosqueFloatingDeck`)، وعرض قائمة ببحث فوري وسحب للتحديث (`AppRefreshIndicator`).

### ⚙️ الإعدادات، الأصوات، والجاهزية | Settings, Audio & Readiness
- **منظومة التنبيهات الصوتية**: اختيار المؤذن، تخصيص تنبيه ما قبل الأذان (`5 / 10 / 15 د` بصوت ناطق باسم الصلاة أو نداء قصير أو نغمة هادئة أو صامت)، وتذكير **«صلِّ على محمد ﷺ»** بفترة تكرار وساعات هدوء قابلة للتخصيص وزر `+1` مباشر في الإشعار يضيف للتسبيح اليومي.
- **تشخيص الجاهزية والخصوصية**: نافذة فحص الأذونات (`PermissionsChecklistSheet`) مع شارة حالة التغطية (`AlarmCoverageBadge`)، وشاشة **سياسة الخصوصية** داخل الإعدادات.

---

<a id="native-engine"></a>
## 3. 🕰️ محرك الأذان والتنبيهات اللانهائي | Infinite Offline Engine

تم بناء طبقة أصلية متكاملة لكلٍّ من Android وiOS لضمان استمرار الأذان والأذكار والمتابعات دون الحاجة لفتح التطبيق لفترات طويلة:

| المنصة | الآلية والتنفيذ التقني |
| :--- | :--- |
| **Android (`Kotlin`)** | يعتمد على `com.batoulapps.adhan:adhan2:0.0.7` (`NativeCalendarCache.kt` + `NativeHijriHelper.kt`) لحساب **14 يوماً** قادمة متجددة ذاتياً من الإحداثيات والمذهب المحفوظين، مع تجديد يومي تلقائي (`AlarmReplenishReceiver` الساعة `03:15 AM` + `AlarmReplenishJobService` + `NativeBootReceiver`)، وشاشة قفل أصلية كاملة (`SanctuaryLockActivity` + `AdhanForegroundService`)، ومستقبلات مستقلة لمتابعة الصلاة (`PostPrayerCheckinReceiver`) والصلاة على النبي (`SalawatAlarmReceiver`) والمواسم (`SeasonalAudioReceiver`). |
| **iOS (`Swift`)** | حاسبة صلاة فلكية مكافئة بـ Swift (`IosPrayerCalculator.swift`) ومجدول متدحرج (`IosAlarmScheduler.swift` + `IosPeriodicRemindersScheduler.swift`) يرتب التنبيهات ضمن سقف Apple (`60` خانة صلاة وتنبيه مسبق + إشعارات دورية ضمن حد 64 إشعاراً)، مع امتداد واجهة الإشعارات (`ZadNotificationUI`) والتجديد بالخلفية عبر `BGAppRefreshTask` (`AppDelegate.swift`). |
| **جسر المزامنة (`Flutter`)** | يربط `NativeAlarmBridgeService` و`NativeSyncCoordinator` بين الطبقة الأصلية وDrift لمزامنة تسبيحات «صلِّ على محمد ﷺ»، إتمام الأذكار من شاشة القفل، وتسجيل الصلوات من إشعار «صلّيت ✓»، مع عرض حالة التغطية عبر `PermissionReadinessCubit`. |

---

<a id="design-system"></a>
## 4. 🎨 نظام التصميم وتجربة المستخدم | Design System & UX

- **هوية Celestial Sanctuary**: عمق بصري هادئ عبر تباين الأسطح والحدود الشعرية (`0.8–1.0px`) والظلال الخفيفة دون توهجات حادة.
- **سياسة Zero-Conditional Theme**: جميع الألوان والحدود والظلال تُشتق حصراً من `ColorScheme` و`AppThemeColors` و`HeroCardThemeTokens` دون أي شروط `isDark` داخل واجهات العرض.
- **مكونات أساسية موحّدة**: نوافذ سفلية عبر `showCustomBottomSheet`، تنبيهات وحوارات عبر `AppDialogs`، قوائم تصفية عبر `CustomFilterDropdown`، أزرار تبديل عبر `CustomSegmentedControl`، حقول نصية عبر `CustomTextField`، مؤشرات تحميل هيكلية (`CustomSkeleton`)، وتحديث بالسحب (`AppRefreshIndicator`).
- **التعريب وحفظ النصوص الشرعية**: دعم كامل للعربية والإنجليزية (`assets/lang/ar.json` & `en.json` بتماثل تام للمفاتيح)، مع بقاء **آيات القرآن الكريم والأذكار والأدعية النبوية** بنصها العربي الأصيل في جميع اللغات.
- **الاستجابة والتفاعلية**: مقاسات متجاوبة عبر `flutter_screenutil` ونقاط توقف متعددة (`AppResponsive`)، احترام `MediaQuery.disableAnimationsOf` لتقليل الحركة، واستجابة لمسية متدرجة عبر `AppHaptics`.

---

<a id="architecture"></a>
## 5. 🏗️ المعمارية وهيكلة المشروع | Architecture

يتبع التطبيق معمارية **Clean Architecture + MVVM (`BLoC / Cubit`)** مع فصل صارم بين طبقات `domain` و`data` و`presentation`، وحقن اعتماديات عبر **GetIt**، ومعالجة أخطاء وظيفية بـ `Either<Failure, T>` (`dartz`)، وقاعدتَي بيانات محليتين عبر **Drift SQLite**:

```text
lib/
├── core/
│   ├── config/         # AppConfig (الهوية، الإصدار، ومصادر الإسناد)
│   ├── database/       # AppDatabase + HadithCatalogDatabase + 6 DAOs + SharedPrefsMigrator
│   ├── di/             # حقن الاعتماديات (GetIt)
│   ├── routes/         # Routes & AppRouter
│   ├── services/       # native/ (Bridge, SyncCoordinator, Coverage) & notification/ (Schedulers)
│   ├── theme/          # Light/Dark Themes + Semantic ThemeExtensions + Typography
│   └── widgets/        # المكونات الموحدة (AppDialogs, MorphingNavBar, SanctuaryEditorialCard...)
├── features/           # 15 ميزة معزولة (Clean Architecture + Cubit)
│   ├── adhan/          # شاشة الأذان والتشغيل الصوتي
│   ├── azkar/          # الأذكار المؤقتة واليومية ومزامنة شاشة القفل
│   ├── duas/           # مكتبة الأدعية الشاملة
│   ├── hadith/         # كتب الأحاديث والبحث والشروح
│   ├── hijri_calendar/ # التقويم الهجري وتعديل تحرّي الهلال (±4 أيام)
│   ├── home/           # الشاشة الرئيسية، Hero Card، الصلوات، الاختصارات، والبطاقات التحريرية
│   ├── mosques/        # خريطة وقائمة المساجد القريبة (OSM / Overpass / Photon)
│   ├── onboarding/     # شرائح التهيئة الأولى وميثاق الأذونات
│   ├── qibla/          # بوصلة القبلة التفاعلية
│   ├── quran/          # المصحف الشريف، البحث، الإشارات، والوِرد اليومي
│   ├── seasonal/       # وضع رمضان، الإمساكية، وتكبيرات وسنن العيد
│   ├── settings/       # الإعدادات، المؤذن، التنبيهات الصوتية، متابعة الصلاة، وسياسة الخصوصية
│   ├── splash/         # الإطلاق الذكي وتوجيه الإشعارات
│   ├── tasbeeh/        # السبحة الإلكترونية (الحر والوِرد)
│   └── worship_stats/  # لوحة إحصاءات العبادات وسجل الصلوات اليومي
└── main.dart
```

<details>
<summary>📂 تفاصيل الطبقة الأصلية (Android Kotlin & iOS Swift) وقواعد البيانات</summary>

- **Drift SQLite (`lib/core/database/`)**:
  - `AppDatabase`: `AzkarDao`, `DuasDao`, `QuranDao`, `TasbeehDao`, `WorshipStatsDao` + `SharedPrefsToDriftMigrator`.
  - `HadithCatalogDatabase`: `HadithDao` + `hadith_search_helper.dart`.
- **Android Native (`android/app/src/main/kotlin/com/example/islamic_app/alarm/`)**:
  - الجدولة والحساب: `NativeAlarmScheduler.kt`, `NativeCalendarCache.kt`, `NativeHijriHelper.kt`, `NativeAlarmReplenisher.kt`, `NativeScheduleStore.kt`, `NotificationChannelRegistry.kt`.
  - المستقبلات والجسر: `NativeAlarmDispatcher.kt`, `Receivers.kt`, `PostPrayerCheckinReceiver.kt`, `SalawatAlarmReceiver.kt`, `AzkarAlarmReceiver.kt`, `SeasonalAudioReceiver.kt`, `NativeMethodChannelHandler.kt`.
  - واجهات شاشة القفل والخدمة: `AdhanForegroundService.kt`, `SanctuaryLockActivity.kt`, `AdhanLockPresenter.kt`, `AzkarLockPresenter.kt`, `AtmosphericSkyView.kt`, `BreathingRosetteView.kt`, `MihrabArchDrawable.kt`, `SanctuaryDesignTokens.kt`.
- **iOS Native (`ios/`)**:
  - `Runner/AppDelegate.swift`, `Runner/IosPrayerCalculator.swift`, `Runner/IosAlarmScheduler.swift`, `Runner/IosPeriodicRemindersScheduler.swift`, `Runner/NativeSanctuarySheet.swift`, `ZadNotificationUI/NotificationViewController.swift` — تفاصيل إضافية في [ios/NATIVE_IOS_SETUP.md](ios/NATIVE_IOS_SETUP.md).

</details>

---

<a id="tech-stack-qa"></a>
## 6. 🛠️ التقنيات وضمان الجودة | Tech Stack & QA

| المجال | التقنيات المعتمدة |
| :--- | :--- |
| **إدارة الحالة والمعمارية** | `flutter_bloc` · `bloc` · `equatable` · `get_it` · `dartz` |
| **التخزين المحلي** | `drift` · `drift_flutter` (SQLite) · `shared_preferences` |
| **الفلك والموقع والقبلة** | `adhan` · `com.batoulapps.adhan:adhan2` · `geolocator` · `geocoding` · `flutter_compass` |
| **المحتوى والخرائط والصوت** | `quran` · `flutter_map` · `latlong2` · `dio` · `audioplayers` |
| **التنبيهات والتعريب والواجهة** | `flutter_local_notifications` · `timezone` · `easy_localization` · `flutter_screenutil` · `flutter_islamic_icons` · `gap` · `shimmer` · `flutter_animate` |

**التغطية الاختبارية ومعايير الجودة**:
- **31 ملف اختبار آلي (111 اختبار وحدة وواجهة)** تغطي: حساب المواقيت ومتابعة ما بعد الصلاة، ترحيل قواعد Drift، المزامنة مع الطبقة الأصلية، الاستجابة على مقاسات الهواتف والأجهزة اللوحية مع تكبير الخطوط (`1.25x`)، والتحقق باللغتين العربية والإنجليزية.
- سياسات جودة صارمة: حد أقصى `200` سطر للملف البرمجي، منع ابتلاع الاستثناءات الصامت، ومنع أي شروط ثيم مباشرة داخل الـ UI.

---

<a id="credits"></a>
## 7. 🎙️ المصادر الصوتية والشرعية | Credits & Sources

- **تسجيلات صوت الأذان (مكة المكرمة، عبد الباسط عبد الصمد، مشاري العفاسي)**: مأخوذة من موقع **[islamweb.net](https://www.islamweb.net)** ومضمّنة محلياً للعمل دون اتصال بالإنترنت.
- **تكبيرات العيد (الحرم المكي — الشيخ علي ملا)**: من تسجيلات الحرمين عبر **[Archive.org (`EidTakbirBySheikhAliMullah`)](https://archive.org/details/EidTakbirBySheikhAliMullah)**.
- **صوت تذكير «صلِّ على محمد ﷺ»**: مقطع التنبيه للمبدع **`Ahmed_AbdElnaser`** عبر **[ZEDGE (`notification-sounds/b26c`)](https://www.zedge.net/notification-sounds/52c7f4e7-c53f-487b-8545-0869994bb26c)**.
- **نداء ما قبل الأذان القصير**: مقطع تنبيه الأذان للمبدع **`3mrmokhtar`** عبر **[ZEDGE (`notification-sounds/e187`)](https://www.zedge.net/notification-sounds/51fc9794-83f7-4161-960f-c80aeb52e187)**.
- **نداء ما قبل الأذان الناطق باسم الصلاة والنغمة الهادئة**: مقاطع مضبوطة بالتشكيل الفصيح عبر `Edge Arabic Neural Voice` مع نغمة رنين توافقية مولّدة محلياً (`pre_adhan_chime.wav`).
- **النصوص الشرعية**: تبقى آيات القرآن الكريم والأذكار والأدعية النبوية وصيغ التكبيرات والصلاة على النبي ﷺ بنصها العربي الأصيل في جميع لغات التطبيق (`ar` / `en`).

---

<a id="privacy-release"></a>
## 8. 📦 الخصوصية وتجهيز النشر | Privacy & Release

| البند | التفاصيل |
| :--- | :--- |
| **معرّف التطبيق (Application ID)** | `com.ibrahimnasser.zadalmuslim` في `android/app/build.gradle.kts` |
| **توقيع الإصدار (Release Signing)** | يقرأ `android/key.properties` محلياً عند التوقيع مع استبعاد مفاتيح التوقيع (`*.jks` و`key.properties`) من المستودع. |
| **انضباط الصلاحيات** | يستخدم `SCHEDULE_EXACT_ALARM` و`USE_FULL_SCREEN_INTENT` و`FOREGROUND_SERVICE_MEDIA_PLAYBACK` مع استبعاد الأذونات المقيدة (`USE_EXACT_ALARM` و`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`). |
| **الموقع وسياسة الخصوصية** | الموقع الرسمي [zad-almuslim-lac.vercel.app](https://zad-almuslim-lac.vercel.app/) وصفحة `/privacy` متطابقتان مع شاشة سياسة الخصوصية داخل التطبيق. |

---

<a id="waqf"></a>
## 9. 🤲 صدقة جارية | Waqf

تطبيق **زاد المسلم** مجاني بالكامل وخالٍ من الإعلانات والتتبع، متاح كصدقة جارية لوجه الله تعالى.
