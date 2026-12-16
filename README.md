# 🕊️ نُورَك | Noorak

<div align="center">

<img src="assets/images/app_logo.png" alt="Noorak Logo" width="120" />

### رفيقك اليومي في الصلاة والقرآن والأذكار على الموبايل وسطح المكتب — بلا إعلانات ولا تتبع
**An offline-first cross-platform Flutter Islamic companion (Android, iOS & Windows Desktop) crafted with the *Celestial Sanctuary* design language, autonomous native alarm & Dynamic Island engines, Drift SQLite storage, and zero ads or tracking.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Windows-0D9488)](#architecture)
[![Android Native](https://img.shields.io/badge/Android-Kotlin%20%2B%20adhan2-3DDC84?logo=android&logoColor=white)](#native-engine)
[![Windows Native](https://img.shields.io/badge/Windows-v0.1.0--beta.1%20(Beta)-0078D4?logo=windows&logoColor=white)](#desktop-island)
[![Tests](https://img.shields.io/badge/Tests-159%20Passing%20(41%20Suites)-10B981)](#tech-stack-qa)
[![License](https://img.shields.io/badge/Waqf-Free%20%26%20Ad--Free-teal)](#waqf)

> **﴿ رَبَّنَا أَتْمِمْ لَنَا نُورَنَا وَاغْفِرْ لَنَا إِنَّكَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ ﴾** — *[سورة التحريم: 8]*

[نظرة عامة](#overview) · [المميزات والوظائف](#capabilities) · [تجربة Windows والجزيرة التفاعلية](#desktop-island) · [المحرك الأصلي اللانهائي](#native-engine) · [نظام التصميم والاستجابة](#design-system) · [المعمارية](#architecture) · [التقنيات والجودة](#tech-stack-qa) · [المصادر الصوتية](#credits) · [الخصوصية والنشر](#privacy-release)

</div>

---

<a id="overview"></a>
## 1. 🎯 نظرة عامة وقيمة المنتج | Product Overview

**نُورَك** تطبيق إسلامي شامل متعدد المنصات (**Android · iOS · Windows**) يعمل **بلا إنترنت أولاً (Offline-First)**، صُمّم لحل أبرز مشكلات تطبيقات المواقيت التقليدية: توقف الأذان في الخلفية، تشتّت الواجهات وكثرة الإعلانات، وغياب المتابعة اليومية للعبادات.

| الركيزة | ما يقدّمه التطبيق |
| :--- | :--- |
| **اعتمادية بلا حدود** | حساب فلكي وتجديد ذاتي للمواعيد داخل الطبقة الأصلية (`Android Kotlin` و`iOS Swift`)، ومحرك توقيت فوري في `Windows` مع صينية النظام دون الحاجة لفتح التطبيق. |
| **حضور هادئ على سطح المكتب** | شريط علوي متمركز بصرياً (`SanctuaryTopNavBar v2`) + **جزيرة تفاعلية Win32/Direct2D (`Noorak Sanctuary Deck v3`)** تظل مفتوحة للقراءة الحرة دون سرقة التركيز وبصفر استنزاف للموارد. |
| **تجربة هادئة متكيفة** | معمارية استجابة ثلاثية الأجهزة × خمس درجات (`Mobile / Tablet / Desktop × sm..xxl`) بلغة **Celestial Sanctuary**، وبصفر إعلانات أو تتبع. |
| **متابعة عبادية متكاملة** | ربط مباشر بين مواقيت الصلاة، إشعار المتابعة بعد الأذان، الأذكار المؤقتة، الوِرد القرآني، السبحة، ولوحة الإحصاءات اليومية والختمة. |
| **خصوصية مطلقة** | جميع بيانات العبادة والتفضيلات تُحفظ محلياً في `Drift SQLite` و`SharedPreferences`؛ ولا يُستخدم الإنترنت إلا اختيارياً لخريطة المساجد القريبة. |

---

<a id="capabilities"></a>
## 2. ✨ المميزات والوظائف | Product Capabilities

### 🏠 الشاشة الرئيسية والتنقل المتكيف | Adaptive Home & Navigation
- **بطاقة البؤرة الرئيسية (`KaabaAtmosphericHeroCard`)**:
  - **على الموبايل والتابلت**: بطاقة جوية متكيفة بالزمن تضم الصلاة القادمة والعدّاد التنازلي وشريط التقدم واليوم الهجري والموقع وملخص اليوم، وتتحوّل عند التمرير إلى شريط علوي مثبّت (`CompactPinnedHeroCard`).
  - **على سطح المكتب (`Hero Cockpit`)**: تصميم متوازن بنسبة `5:7` يضع **`HeroFocusZone`** (الصلاة القادمة والعدّاد التنازلي الثابت العرض) في البؤرة بجانب لوحة القياس اليومية (`HeroDesktopSanctuaryPanel`: صلوات اليوم، أذكار الصباح/المساء، الصلاة على النبي ﷺ والتسبيح، سجل الأسبوع ذي الأعمدة السبعة وسلسلة الالتزام، وحلقة نسبة الختمة والوِرد اليومي)، ويربط الأسفل بـ **`HeroDayArc`** كمسار زمني أفقي واحد من الفجر إلى العشاء بمؤشر حي للحظة الراهنة ووقت الثلث الأخير من الليل — بدون شريط `Compact` مكرر على الديسكتوب.
- **شريط الصلوات والبطاقات الموحدة**: شريط صلوات يومي (`TodayPrayersHorizontalList`) بأربع حالات بصرية واضحة، واختصارات سريعة بإطار ثماني (`OctagonalIconFrame`)، وبطاقة تحريرية موحدة (`SanctuaryEditorialCard`) لكلٍّ من **حديث اليوم**، **أذكار الوقت الحالي**، و**الوِرد القرآني اليومي**.
- **تنقل ثلاثي المستويات (`AdaptiveNavScaffold`)**: شريط سفلي عائم على الموبايل (`MorphingNavBar`)، شريط جانبي على التابلت (`SanctuaryNavRail`)، وشريط علوي متكامل على سطح المكتب (`SanctuaryTopNavBar v2`).

### 🕌 مواقيت الصلاة، المتابعة الذكية، والقبلة | Prayer Times, Check-In & Qibla
- **حساب فلكي محلي دقيق**: عبر `adhan` مع دعم GPS أو الاختيار اليدوي للمدينة، وضبط طريقة الحساب والمذهب الفقهي.
- **متابعة الصلاة بعد الأذان (Post-Prayer Check-In)**: إشعار لطيف بعد كل صلاة بمدة يختارها المستخدم (`15 · 20 · 30 · 45 · 60 د` أو أي رقم مخصص بين `5` و`120` دقيقة بضبط `±5`)، بزرَّي تفاعل فوري من الإشعار دون فتح التطبيق:
  - **«صلّيت ✓»**: يسجّل الصلاة فوراً في قاعدة البيانات بتزامن مضمون (`idempotent`) ويُغلق الإشعار.
  - **«لم أصلِّ بعد (ذكّرني)»**: يجدول تذكيراً لطيفاً واحداً (`10 / 15 / 20 د`) قبل الصلاة التالية.
  - **الكتم الذكي**: تُكتم المتابعة تلقائياً إذا سُجّلت الصلاة مسبقاً، مع إتاحة تعطيل الميزة أو كتم صوتها من الإعدادات.
- **بوصلة القبلة التفاعلية**: تحديد اتجاه الكعبة المشرفة لحظياً عبر حساسات الجهاز (`flutter_compass`) مع عرض الزاوية والمسافة.

### 📖 القرآن الكريم، الأذكار، الحديث، والأدعية | Sacred Content Library
- **المصحف الشريف والوِرد اليومي**: قراءة القرآن بالرسم العثماني مع البحث والإشارات المرجعية وتتبع **الوِرد القرآني اليومي** ونسبة الختمة الكلية.
- **الأذكار والسبحة الإلكترونية**: تصنيف الأذكار حسب الفترة (الاستيقاظ، الصباح، المساء، بعد الصلاة، والنوم مع فصل تام بين الاستيقاظ والنوم)، ومزامنة ثنائية مع نافذة القفل/الجزيرة، وسبحة بوضعَي **الحر** و**الوِرد**.
- **مكتبة الأحاديث والأدعية المحلية**: قاعدة بيانات Drift مستقلة للحديث النبوي (`HadithCatalogDatabase`) مع البحث والتصفية، ومكتبة أدعية مصنّفة في `AppDatabase`.

### 📊 لوحة العبادات، التقويم الهجري، المواسم، والمساجد | Worship, Calendar, Seasons & Mosques
- **لوحة إحصاءات العبادات (`WorshipDashboard`)**: متابعة الصلوات الخمس، سجل الـ 7 أيام، التسبيح، الصيام، الختمة، وسلاسل الالتزام اليومية (`Streaks`).
- **التقويم الهجري والمواسم**: عرض شهري ومناسبات وتعديل **تحرّي الهلال من `-4` إلى `+4` أيام**، ووضع رمضان والإمساكية الفلكية ومشغّل **تكبيرات العيد** وسننه.
- **دليل المساجد القريبة**: خريطة تفاعلية عبر `OpenStreetMap` مع بحث فوري وبطاقات مساجد عائمة ودوائر النطاق الجغرافي.

### ⚙️ منظومة التنبيهات والأصوات | Notifications, Audio & Readiness
- **ميزة التنبيهات المستقلة (`features/notifications/`)**: توحيد منطق الجدولة عبر Android وiOS وWindows، مع اختيار المؤذن، تخصيص تنبيه ما قبل الأذان (`5 / 10 / 15 د`)، تذكير **«صلِّ على محمد ﷺ»** بساعات هدوء وزر `+1`، ونافذة تشخيص جاهزية الأذونات (`PermissionsChecklistSheet`).

---

<a id="desktop-island"></a>
## 3. 🖥️ تجربة سطح المكتب والجزيرة التفاعلية (Beta) | Windows Desktop `v0.1.0-beta.1`

تم بناء **الإصدار التجريبي الأول لسطح المكتب (`0.1.0-beta.1`)** بإصدار مستقل عن نسخة الموبايل (`1.1.0`) وشارة **`تجريبي / BETA`** ظاهرة في شريط التنقل العلوي، شاشة البداية، بطاقة الإعدادات، وإطار النافذة، مع تجربة Windows أصلية تجمع بين واجهة Flutter ونافذة Win32/Direct2D عالية الأداء:

### 🏝️ الجزيرة التفاعلية — `Noorak Sanctuary Deck v3` (`windows/runner/island/`)
- **نافذة علوية غير خاطفة للتركيز**: مبنية بـ `WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE` مع رسم Direct2D/DirectWrite على سطح شفاف بدقة البيكسل (`UpdateLayeredWindow`).
- **ثلاث وضعيات مقصودة + قراءة حرة بدون ماوس**:
  1. **`Always Open Deck` (الوضع المفتوح للقراءة)**: تبقى الجزيرة مفتوحة تلقائياً للقراءة الحرة أثناء العمل مع زر طيّ/فتح بنقرة واحدة (`▴ / ▾`).
  2. **`Slim Countdown Pill` (شريط العدّاد المدمج)**: يعرض دائماً **اسم الصلاة القادمة + وقتها بنظام 12 ساعة (`hh:mm ص/م`) + كبسولة عداد `HH:MM:SS` ثابت العرض (`tnum`)**، مع خيار **«فتح تلقائي أثناء الأذكار»** يفتحها لحين إتمام أذكار الفترة ثم يطويها تلقائياً.
  3. **`Mini Rub el-Hizb Orb`**: تصغير لأيقونة ربع الحزب (`۞`) أو عدسة تفاعلية تتوهج أثناء تشغيل الصوت (`Equalizer`).
- **بث سياقي ذكي بدون `TabBar`**: يستبدل شريط التبويبات المزدحم ببث هادئ يتنقل تلقائياً وبالأسهم `‹ • • • • ›`: أذكار الفترة أولاً حتى تكتمل ← تناوب الوِرد القرآني وحديث اليوم ← المسبحة السريعة، مع إجراءات فورية (`صلّيت ✓`، إيقاف الأذان، وضع التركيز، الهدوء ساعة، وتقليب الصفحات بعجلة الماوس والأزرار) وخط **`Amiri`** المضمّن.
- **استهلاك موارد صفري في الاستقرار**: عداد `1Hz` محلي في C++ بدون استدعاءات `MethodChannel` كل ثانية، تخزين مؤقت لفرش Direct2D وتخطيطات `IDWriteTextLayout` وسطح الـ DIB، وتجميد تلقائي للمؤقتات عند قفل الشاشة (`WTSRegisterSessionNotification`)، وضع السكون، أو تطبيقات ملء الشاشة.
- **سحب وتخصيص كامل**: سحب أفقي بمحاذاة أعلى الشاشة مع التثبيت على الوسط/اليمين/اليسار، تعتيم هادئ عند الخمول، واختصارات عالمية (`Ctrl+Alt+N` للتصغير/التكبير و`Ctrl+Alt+S` لتسبيحة سريعة).

### 🧭 الشريط العلوي المتوازن وإطار النافذة | `SanctuaryTopNavBar v2` & Window Shell
- **تمركز بصري متطابق (`True Optical Center`)**: محاذاة عمودية دقيقة بين نجمة شريط البسملة بالأعلى وكبسولة التبويبات المنزلقة (`DesktopNavPillGroup`) وجوهرة الفاصل الذهبي بالأسفل عبر جميع المستويات (`sm..xxl`).
- **إنتاجية سطح المكتب**: اختصارات لوحة المفاتيح **`Ctrl+1..5`** بين الأقسام الخمسة، شعار تفاعلي للعودة للرئيسية، شارة الصلاة القادمة خارج الرئيسية (`DesktopPrayerStatusChip`)، وتبديل سريع للثيم واللغة.
- **إطار نافذة Windows موحّد**: أزرار التصغير والتكبير/الاستعادة والإغلاق لصينية النظام (`DesktopWindowControls`) مدمجة في كلٍّ من `SanctuaryTopNavBar` و`CustomAppBar` للشاشات الفرعية، مع بوابة `TickerMode` لإيقاف Tickers الواجهة عند التصغير للـ Tray، والتشغيل الاختياري مع بدء Windows (`launch_at_startup`).

---

<a id="native-engine"></a>
## 4. 🕰️ محرك الأذان والتنبيهات اللانهائي | Infinite Offline Engine

طبقة أصلية متخصصة لكل منصة لضمان دقة الأذان والأذكار والمتابعات دون الحاجة لفتح التطبيق لفترات طويلة:

| المنصة | الآلية والتنفيذ التقني |
| :--- | :--- |
| **Android (`Kotlin`)** | `com.batoulapps.adhan:adhan2:0.0.7` (`NativeCalendarCache.kt` + `NativeHijriHelper.kt`) لحساب **14 يوماً** قادمة متجددة ذاتياً، وتجديد يومي تلقائي (`AlarmReplenishReceiver` الساعة `03:15 AM` + `AlarmReplenishJobService` + `NativeBootReceiver`)، وشاشة قفل أصلية كاملة (`SanctuaryLockActivity` + `AdhanForegroundService`)، ومستقبلات مستقلة لمتابعة الصلاة والصلوات على النبي والمواسم. |
| **iOS (`Swift`)** | حاسبة صلاة فلكية بـ Swift (`IosPrayerCalculator.swift`) ومجدول متدحرج (`IosAlarmScheduler.swift` + `IosPeriodicRemindersScheduler.swift`) ضمن حد Apple (`64` إشعاراً)، مع امتداد الواجهة (`ZadNotificationUI`) والتجديد بالخلفية عبر `BGAppRefreshTask` (`AppDelegate.swift`). |
| **Windows (`C++ / Dart`)** | محرك مؤقتات `WindowsAlarmRuntime` مع مشغّل صوت محلي (`AudioPlayersWindowsAlarmPlayer`)، إشعارات Windows Toast، وجسر ثنائي الاتجاه مع جزيرة `NoorakIslandWindow` عبر القناة `com.ibrahimnasser.noorak/windows_island`. |
| **جسر المزامنة (`Flutter`)** | يربط `NativeAlarmBridgeService` و`NativeSyncCoordinator` بين الطبقات الأصلية وDrift لمزامنة التسبيح والأذكار وإتمام الصلوات فورياً. |

---

<a id="design-system"></a>
## 5. 🎨 نظام التصميم والاستجابة | Design System & Adaptive UI

- **مصفوفة الاستجابة (`3 Devices × 5 Tiers`)**: تخطيط متكيف (`AdaptiveLayoutBuilder` / `ResponsiveSpec`) عبر الموبايل (`< 600dp`)، التابلت (`600–1023dp`)، وسطح المكتب (`>= 1024dp`) مع المستويات الخمسة (`sm · md · lg · xl · xxl`) في كل فئة.
- **هوية Celestial Sanctuary & Zero-`isDark`**: ظلال هادئة منخفضة الشفافية، حدود شعرية (`0.8–1.0px`)، واستخلاص كافة الألوان حصراً من `ColorScheme` و`AppThemeColors` و`HeroCardThemeTokens` دون أي شروط `isDark`.
- **مكونات أساسية موحّدة**: نوافذ سفلية عبر `showCustomBottomSheet`، حوارات موحدة عبر `AppDialogs`، قوائم عبر `CustomFilterDropdown`، تحكم مجزأ (`CustomSegmentedControl`)، حقول نصية (`CustomTextField`)، تحميل هيكلي (`CustomSkeleton`)، وتحديث بالسحب (`AppRefreshIndicator`).
- **التعريب وحفظ النصوص الشرعية**: تعريب ثنائي متطابق (`assets/lang/ar.json` & `en.json`) مع بقاء **آيات القرآن الكريم والأذكار والأدعية وصيغ الصلاة على النبي ﷺ** بنصها العربي الأصيل في جميع اللغات.

---

<a id="architecture"></a>
## 6. 🏗️ المعمارية وهيكلة المشروع | Architecture

يتبع التطبيق معمارية **Clean Architecture + MVVM (`BLoC / Cubit`)** مع فصل `domain/` و`data/` و`presentation/` (مقسّمة إلى `mobile/` و`tablet/` و`desktop/` عند اختلاف البنية)، وحقن اعتماديات عبر **GetIt**، ومعالجة أخطاء بـ `Either<Failure, T>` (`dartz`)، وتخزين محلي عبر **Drift SQLite**:

```text
lib/
├── core/
│   ├── config/         # AppConfig (الهوية، الإصدار، ومصادر الإسناد)
│   ├── database/       # AppDatabase + HadithCatalogDatabase + DAOs + SharedPrefsMigrator
│   ├── di/             # حقن الاعتماديات (GetIt)
│   ├── responsive/     # WindowSizeClass + Desktop/Tablet/Mobile ResponsiveSpec + AdaptiveLayoutBuilder
│   ├── routes/         # Routes & AppRouter
│   ├── services/       # native/ (Android/iOS Bridge & Sync) & windows/ (Shell, Island Binder, Focus, Tasbeeh)
│   ├── theme/          # Light/Dark Themes, ThemeCubit, AppThemeColors & HeroCardThemeTokens
│   └── widgets/        # المكونات الموحدة + navbar/ (MorphingNavBar, SanctuaryNavRail, SanctuaryTopNavBar v2)
├── features/           # 16 ميزة معزولة (Clean Architecture + Cubit)
│   ├── adhan/          # شاشة الأذان والتشغيل الصوتي
│   ├── azkar/          # الأذكار المؤقتة واليومية ومزامنة القفل والجزيرة
│   ├── duas/           # مكتبة الأدعية الشاملة
│   ├── hadith/         # كتب الأحاديث والبحث والشروح
│   ├── hijri_calendar/ # التقويم الهجري وتعديل تحرّي الهلال (±4 أيام)
│   ├── home/           # الرئيسية، Hero Cockpit + HeroDayArc (Desktop)، شريط الصلوات، والبطاقات التحريرية
│   ├── mosques/        # خريطة وقائمة المساجد القريبة (OSM / Overpass / Photon)
│   ├── notifications/  # جدولة التنبيهات الموحّدة، تشخيص الأذونات، وطبقة Windows HUD Runtime
│   ├── onboarding/     # التهيئة الأولى وميثاق الأذونات
│   ├── qibla/          # بوصلة القبلة التفاعلية
│   ├── quran/          # المصحف الشريف، البحث، الإشارات، والوِرد اليومي
│   ├── seasonal/       # وضع رمضان، الإمساكية، وتكبيرات وسنن العيد
│   ├── settings/       # الإعدادات، المؤذن، التنبيهات، تفضيلات Windows، وسياسة الخصوصية
│   ├── splash/         # الإطلاق الذكي وتوجيه الإشعارات
│   ├── tasbeeh/        # السبحة الإلكترونية (الحر والوِرد)
│   └── worship_stats/  # لوحة إحصاءات العبادات وسجل الصلوات اليومي
└── main.dart
```

<details>
<summary>📂 تفاصيل الطبقة الأصلية (Android Kotlin · iOS Swift · Windows C++/Direct2D)</summary>

- **Drift SQLite (`lib/core/database/`)**:
  - `AppDatabase`: `AzkarDao`, `DuasDao`, `QuranDao`, `TasbeehDao`, `WorshipStatsDao` + `SharedPrefsToDriftMigrator`.
  - `HadithCatalogDatabase`: `HadithDao` + `hadith_search_helper.dart`.
- **Windows Native (`windows/runner/`)**:
  - `flutter_window.cpp` + `island/`: `noorak_island_window*.cpp`, `noorak_island_renderer.cpp`, `noorak_island_render_pass.cpp`, `noorak_island_deck.cpp`, `noorak_island_paging.cpp`, `noorak_island_primitives.cpp`, `noorak_island_state.h`, `noorak_island_channel_codec.h`.
- **Android Native (`android/app/src/main/kotlin/.../alarm/`)**:
  - الجدولة والحساب: `NativeAlarmScheduler.kt`, `NativeCalendarCache.kt`, `NativeHijriHelper.kt`, `NativeAlarmReplenisher.kt`, `NativeScheduleStore.kt`, `NotificationChannelRegistry.kt`.
  - المستقبلات والشاشة: `NativeAlarmDispatcher.kt`, `PostPrayerCheckinReceiver.kt`, `SalawatAlarmReceiver.kt`, `AzkarAlarmReceiver.kt`, `SeasonalAudioReceiver.kt`, `AdhanForegroundService.kt`, `SanctuaryLockActivity.kt`.
- **iOS Native (`ios/`)**:
  - `Runner/AppDelegate.swift`, `Runner/IosPrayerCalculator.swift`, `Runner/IosAlarmScheduler.swift`, `Runner/IosPeriodicRemindersScheduler.swift`, `Runner/NativeSanctuarySheet.swift`, `ZadNotificationUI/NotificationViewController.swift` — تفاصيل إضافية في [ios/NATIVE_IOS_SETUP.md](ios/NATIVE_IOS_SETUP.md).

</details>

---

<a id="tech-stack-qa"></a>
## 7. 🛠️ التقنيات وضمان الجودة | Tech Stack & QA

| المجال | التقنيات المعتمدة |
| :--- | :--- |
| **إدارة الحالة والمعمارية** | `flutter_bloc` · `bloc` · `equatable` · `get_it` · `dartz` |
| **التخزين المحلي** | `drift` · `drift_flutter` (SQLite) · `shared_preferences` |
| **الفلك والموقع والقبلة** | `adhan` · `com.batoulapps.adhan:adhan2` · `geolocator` · `geocoding` · `flutter_compass` |
| **سطح المكتب (Windows)** | Win32 `UpdateLayeredWindow` · Direct2D & DirectWrite (`Amiri` + `Cairo`) · `window_manager` · `tray_manager` · `launch_at_startup` |
| **المحتوى والخرائط والصوت** | `quran` · `flutter_map` · `latlong2` · `dio` · `audioplayers` |
| **التنبيهات والتعريب والواجهة** | `flutter_local_notifications` · `timezone` · `easy_localization` · `flutter_screenutil` · `flutter_islamic_icons` · `gap` · `shimmer` · `flutter_animate` |

**التغطية الاختبارية ومعايير الجودة**:
- **41 ملف اختبار آلي (159 اختبار وحدة وواجهة)** تغطي: حساب المواقيت ومتابعة ما بعد الصلاة، ترحيل قواعد Drift، المزامنة مع الطبقة الأصلية، منطق الجزيرة التفاعلية ووضعيات Windows، مسار `HeroDayArc` وتخطيط `SanctuaryTopNavBar v2` عبر المستويات الخمسة (`sm..xxl`) مع تكبير الخطوط (`1.25x`) وباللغتين العربية والإنجليزية.
- سياسات جودة صارمة: حد أقصى `200` سطر للملف البرمجي، منع ابتلاع الاستثناءات الصامت، ومنع أي شروط `isDark` داخل الـ UI.

---

<a id="credits"></a>
## 8. 🎙️ المصادر الصوتية والشرعية | Credits & Sources

- **تسجيلات صوت الأذان (مكة المكرمة، عبد الباسط عبد الصمد، مشاري العفاسي)**: مأخوذة من موقع **[islamweb.net](https://www.islamweb.net)** ومضمّنة محلياً للعمل دون اتصال بالإنترنت.
- **تكبيرات العيد (الحرم المكي — الشيخ علي ملا)**: من تسجيلات الحرمين عبر **[Archive.org (`EidTakbirBySheikhAliMullah`)](https://archive.org/details/EidTakbirBySheikhAliMullah)**.
- **صوت تذكير «صلِّ على محمد ﷺ»**: مقطع التنبيه للمبدع **`Ahmed_AbdElnaser`** عبر **[ZEDGE (`notification-sounds/b26c`)](https://www.zedge.net/notification-sounds/52c7f4e7-c53f-487b-8545-0869994bb26c)**.
- **نداء ما قبل الأذان القصير**: مقطع تنبيه الأذان للمبدع **`3mrmokhtar`** عبر **[ZEDGE (`notification-sounds/e187`)](https://www.zedge.net/notification-sounds/51fc9794-83f7-4161-960f-c80aeb52e187)**.
- **نداء ما قبل الأذان الناطق باسم الصلاة والنغمة الهادئة**: مقاطع مضبوطة بالتشكيل الفصيح عبر `Edge Arabic Neural Voice` مع نغمة رنين توافقية مولّدة محلياً (`pre_adhan_chime.wav`).
- **النصوص الشرعية**: تبقى آيات القرآن الكريم والأذكار والأدعية النبوية وصيغ التكبيرات والصلاة على النبي ﷺ بنصها العربي الأصيل في جميع لغات التطبيق (`ar` / `en`).

---

<a id="privacy-release"></a>
## 9. 📦 الخصوصية وتجهيز النشر | Privacy & Release

| البند | التفاصيل |
| :--- | :--- |
| **معرّف التطبيق (Application ID)** | `com.ibrahimnasser.noorak` في `android/app/build.gradle.kts` |
| **توقيع الإصدار (Release Signing)** | يقرأ `android/key.properties` محلياً عند التوقيع مع استبعاد مفاتيح التوقيع (`*.jks` و`key.properties`) من المستودع. |
| **انضباط الصلاحيات** | يستخدم `SCHEDULE_EXACT_ALARM` و`USE_FULL_SCREEN_INTENT` و`FOREGROUND_SERVICE_MEDIA_PLAYBACK` مع استبعاد الأذونات المقيدة (`USE_EXACT_ALARM` و`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`). |
| **الموقع وسياسة الخصوصية** | الموقع الرسمي [noorak.vercel.app](https://noorak.vercel.app/) وصفحة `/privacy` متطابقتان مع شاشة سياسة الخصوصية داخل التطبيق. |

---

<a id="waqf"></a>
## 10. 🤲 صدقة جارية | Waqf

تطبيق **نُورَك** مجاني بالكامل وخالٍ من الإعلانات والتتبع، متاح كصدقة جارية لوجه الله تعالى.
