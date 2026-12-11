import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../../core/database/daos/worship_stats_dao.dart';
import '../../../settings/data/datasources/windows_desktop_store.dart';
import '../../../settings/domain/entities/windows_desktop_prefs.dart';
import 'windows_audio_player.dart';
import 'windows_island_bridge.dart';

typedef WindowsToastInvoker = Future<void> Function({
  required int id,
  required String title,
  required String body,
  String? payload,
  List<WindowsAction> actions,
  WindowsNotificationScenario? scenario,
});

/// Maps raw Android sound keys to bundled Flutter asset paths for `audioplayers_windows`.
String resolveWindowsAudioAsset(String rawSound) {
  if (rawSound.isEmpty) return '';
  if (rawSound.contains('/')) return rawSound;
  return switch (rawSound) {
    'abdulbasit_fajr' => 'audio/abdulbasit/abd-elbaset-fajr.mp3',
    'abdulbasit_regular' => 'audio/abdulbasit/abd-elbaset-regular.mp3',
    'alafasy_fajr' => 'audio/alafasy/alafasy-fajr.mp3',
    'alafasy_regular' => 'audio/alafasy/alafasy-regular.mp3',
    'harram_fajr' => 'audio/harram/al-harram-fajr.mp3',
    'harram_regular' => 'audio/harram/al-harram-regular.mp3',
    'eid_takbeerat_makkah' || 'takbeerat_eid' => 'audio/seasonal/takbeerat_eid.mp3',
    'pre_adhan_chime' => 'audio/tones/pre_adhan_chime.wav',
    'salawat_short' || 'salawat_voice' => 'audio/tones/salawat_voice.mp3',
    _ => 'audio/tones/$rawSound.mp3',
  };
}

/// Dispatches Windows Adhan, Pre-Adhan, Check-In, and Salawat alerts via Island + Audio + Toast.
class WindowsAlarmDispatcher {
  final WindowsIslandBridge island;
  final WindowsAlarmAudioPlayer audio;
  final WindowsDesktopStore? desktopStore;
  final WorshipStatsDao? worshipStatsDao;
  WindowsToastInvoker? toastInvoker;
  VoidCallback? onAdhanStarted;

  WindowsAlarmDispatcher({
    required this.island,
    required this.audio,
    this.desktopStore,
    this.worshipStatsDao,
  });

  WindowsDesktopPrefs get _prefs =>
      desktopStore?.load() ?? const WindowsDesktopPrefs();

  Future<void> fireAdhan({
    required String prayerKey,
    required String prayerName,
    required bool isAr,
    required String rawSound,
  }) async {
    onAdhanStarted?.call();
    final prefs = _prefs;
    final asset = resolveWindowsAudioAsset(rawSound);
    if (asset.isNotEmpty) await audio.playAsset(asset, volume: prefs.adhanVolume);
    final title = isAr ? 'حان الآن موعد صلاة $prayerName' : 'Time for $prayerName Prayer';
    final sub = isAr ? 'الله أكبر • الأذان يصدح الآن' : 'Allahu Akbar • Adhan playing';
    if (prefs.islandMode != WindowsIslandMode.off) {
      await island.showAlert(
        alertType: 'adhan', title: title, subtitle: sub,
        primaryActionId: 'stop_adhan', primaryLabel: isAr ? 'إيقاف الأذان' : 'Stop Adhan',
        secondaryActionId: 'open_app', secondaryLabel: isAr ? 'فتح نُورَك' : 'Open App',
        autoDismissMs: 240000, meta: {'prayerKey': prayerKey},
      );
    } else {
      await toastInvoker?.call(
        id: 8100, title: title, body: sub, payload: 'adhan:$prayerKey',
        scenario: WindowsNotificationScenario.alarm,
        actions: [WindowsAction(content: isAr ? 'إيقاف الأذان' : 'Stop Adhan', arguments: 'stop_adhan')],
      );
    }
  }

  Future<void> firePreAdhan({
    required String prayerName,
    required int offsetMin,
    required bool isAr,
    required String rawSound,
  }) async {
    final prefs = _prefs;
    final asset = resolveWindowsAudioAsset(rawSound);
    if (asset.isNotEmpty) await audio.playAsset(asset, volume: prefs.adhanVolume);
    final title = isAr ? 'اقتربت صلاة $prayerName' : '$prayerName is approaching';
    final sub = isAr
        ? 'بعد $offsetMin دقائق — استعد للوضوء والصلاة'
        : 'In $offsetMin min — prepare for prayer';
    if (prefs.islandMode != WindowsIslandMode.off) {
      await island.showAlert(alertType: 'pre_adhan', title: title, subtitle: sub, autoDismissMs: 8500);
    } else {
      await toastInvoker?.call(id: 8200, title: title, body: sub);
    }
  }

  Future<void> firePostPrayerCheckin({
    required String dateKey,
    required String prayerKey,
    required String prayerName,
    required bool isAr,
    required bool silent,
    required int snoozeMin,
    required Set<String> suppressedKeys,
  }) async {
    if (suppressedKeys.contains('$dateKey:$prayerKey')) return;
    if (worshipStatsDao != null) {
      final row = await worshipStatsDao!.getPrayerLogForDate(dateKey);
      final done = switch (prayerKey) {
        'fajr' => row?.fajrDone == true, 'dhuhr' => row?.dhuhrDone == true,
        'asr' => row?.asrDone == true, 'maghrib' => row?.maghribDone == true,
        'isha' => row?.ishaDone == true, _ => false,
      };
      if (done) return;
    }
    final prefs = _prefs;
    if (!silent) await audio.playAsset('audio/tones/pre_adhan_chime.wav', volume: prefs.adhanVolume);
    final title = isAr ? 'هل أدّيت صلاة $prayerName؟' : 'Did you pray $prayerName?';
    final sub = isAr ? 'سجّل صلاتك لمتابعة وردك اليومي' : 'Log your prayer in your daily record';
    if (prefs.islandMode != WindowsIslandMode.off) {
      await island.showAlert(
        alertType: 'checkin', title: title, subtitle: sub,
        primaryActionId: 'post_prayer_done', primaryLabel: isAr ? 'صلّيت ✓' : 'Prayed ✓',
        secondaryActionId: 'post_prayer_snooze', secondaryLabel: isAr ? 'ذكّرني' : 'Remind me',
        autoDismissMs: 25000,
        meta: {'dateKey': dateKey, 'prayerKey': prayerKey, 'prayerName': prayerName, 'snoozeMin': '$snoozeMin'},
      );
    } else {
      await toastInvoker?.call(
        id: 8300, title: title, body: sub, payload: 'checkin:$dateKey:$prayerKey',
        actions: [WindowsAction(content: isAr ? 'صلّيت ✓' : 'Prayed ✓', arguments: 'post_prayer_done:$dateKey:$prayerKey')],
      );
    }
  }

  Future<void> fireSalawat(Map<String, dynamic> payload) async {
    final prefs = _prefs;
    final asset = resolveWindowsAudioAsset(payload['soundName']?.toString() ?? 'salawat_short');
    if (asset.isNotEmpty) await audio.playAsset(asset, volume: prefs.adhanVolume);
    final isAr = (payload['languageCode']?.toString() ?? 'ar') == 'ar';
    final title = isAr ? 'صلِّ على محمد ﷺ' : 'Send blessings upon the Prophet ﷺ';
    final sub = isAr ? 'اللهم صلِّ وسلِّم على نبينا محمد' : 'Allahumma salli ala Muhammad';
    if (prefs.islandMode != WindowsIslandMode.off) {
      await island.showAlert(
        alertType: 'salawat', title: title, subtitle: sub,
        primaryActionId: 'salawat_plus_one', primaryLabel: isAr ? 'صلّيت عليه ﷺ (+1)' : 'Done (+1)',
        autoDismissMs: 12000,
      );
    } else {
      await toastInvoker?.call(id: 8400, title: title, body: sub);
    }
  }

  /// Schedules Adhan, Pre-Adhan, and Post-Prayer Check-In timers for a single prayer entry.
  void schedulePrayerEntry({
    required Map<String, dynamic> entry,
    required Map<String, dynamic> payload,
    required DateTime now,
    required Set<String> suppressedKeys,
    required void Function(Duration delay, Future<void> Function() task) enqueue,
  }) {
    final at = DateTime.fromMillisecondsSinceEpoch((entry['epochMillis'] as num?)?.toInt() ?? 0);
    if (at.difference(now) > const Duration(hours: 36)) return;
    final isAr = (payload['languageCode']?.toString() ?? 'ar') == 'ar';
    final key = entry['prayerKey']?.toString() ?? 'dhuhr';
    final name = isAr ? (entry['nameAr']?.toString() ?? key) : (entry['nameEn']?.toString() ?? key);
    final dateKey = entry['dateKey']?.toString() ?? '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}';

    if (payload['adhanEnabled'] == true && at.isAfter(now)) {
      final sound = key == 'fajr'
          ? (payload['fajrRawSound']?.toString() ?? 'harram_fajr')
          : (payload['regularRawSound']?.toString() ?? 'harram_regular');
      enqueue(at.difference(now), () => fireAdhan(prayerKey: key, prayerName: name, isAr: isAr, rawSound: sound));
    }
    final preOffset = (payload['prePrayerOffsetMinutes'] as num?)?.toInt() ?? 5;
    final preAt = at.subtract(Duration(minutes: preOffset));
    if (payload['preAlertEnabled'] == true && preAt.isAfter(now)) {
      enqueue(preAt.difference(now), () => firePreAdhan(
        prayerName: name, offsetMin: preOffset, isAr: isAr,
        rawSound: entry['preRawSound']?.toString() ?? 'pre_adhan_chime',
      ));
    }
    final postMs = (entry['postCheckinEpochMillis'] as num?)?.toInt() ?? 0;
    final postAt = postMs > 0 ? DateTime.fromMillisecondsSinceEpoch(postMs) : null;
    if (payload['postPrayerCheckinEnabled'] == true && postAt != null && postAt.isAfter(now)) {
      enqueue(postAt.difference(now), () => firePostPrayerCheckin(
        dateKey: dateKey, prayerKey: key, prayerName: name, isAr: isAr,
        silent: payload['postPrayerSilent'] == true,
        snoozeMin: (payload['postPrayerSnoozeMinutes'] as num?)?.toInt() ?? 15,
        suppressedKeys: suppressedKeys,
      ));
    }
  }
}
