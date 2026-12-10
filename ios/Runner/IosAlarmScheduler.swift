import BackgroundTasks
import Foundation
import UserNotifications

enum IosAlarmScheduler {
  static let suiteName = "group.com.ibrahimnasser.zadalmuslim.shared"
  static let refreshTaskId = "com.ibrahimnasser.zadalmuslim.refreshAlarms"
  private static let maxPrayerNotifications = 60
  private static let bufferSeconds: TimeInterval = 5
  private static let queue = DispatchQueue(label: "com.ibrahimnasser.zadalmuslim.alarmQueue")

  private struct PendingSlot {
    let id: String
    let date: Date
    let content: UNMutableNotificationContent
  }

  static var sharedDefaults: UserDefaults {
    UserDefaults(suiteName: suiteName) ?? .standard
  }

  static func syncPrayerSchedule(_ payload: [String: Any], savePayload: Bool = true, completion: ((Bool) -> Void)? = nil) {
    queue.async {
      if savePayload, let data = try? JSONSerialization.data(withJSONObject: payload) {
        sharedDefaults.set(data, forKey: "prayer_payload_json")
      }
      cancelRequests(withPrefixes: ["zad_pre_", "zad_adhan_", "zad_post_"]) {
        let adhanOn = payload["adhanEnabled"] as? Bool ?? false
        let preOn = payload["preAlertEnabled"] as? Bool ?? false
        let postOn = payload["postCheckinEnabled"] as? Bool ?? false
        guard adhanOn || preOn || postOn else { completion?(true); return }
        let slots = buildPrayerSlots(payload: payload, adhanOn: adhanOn, preOn: preOn, postOn: postOn)
        let center = UNUserNotificationCenter.current()
        let prayerBudget = dynamicPrayerLimit()
        for slot in slots.sorted(by: { $0.date < $1.date }).prefix(prayerBudget) {
          let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: slot.date)
          let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
          center.add(UNNotificationRequest(identifier: slot.id, content: slot.content, trigger: trigger))
        }
        scheduleBackgroundRefresh()
        completion?(true)
      }
    }
  }

  static func syncAzkarSchedule(_ payload: [String: Any], savePayload: Bool = true, completion: ((Bool) -> Void)? = nil) {
    queue.async {
      if savePayload, let data = try? JSONSerialization.data(withJSONObject: payload) {
        sharedDefaults.set(data, forKey: "azkar_payload_json")
      }
      cancelRequests(withPrefixes: ["zad_azkar_"]) {
        guard payload["enabled"] as? Bool ?? false else { completion?(true); return }
        let lang = payload["languageCode"] as? String ?? "ar", isArabic = lang == "ar"
        let center = UNUserNotificationCenter.current()
        let slots = [
          ("morning", 3000, payload["morningHour"] as? Int ?? 7, payload["morningMinute"] as? Int ?? 0),
          ("evening", 3001, payload["eveningHour"] as? Int ?? 17, payload["eveningMinute"] as? Int ?? 0),
        ]
        for (cat, id, hour, minute) in slots {
          let isM = cat == "morning", c = UNMutableNotificationContent()
          c.title = isArabic ? (isM ? "أذكار الصباح ☀️" : "أذكار المساء 🌙") : (isM ? "Morning Azkar ☀️" : "Evening Azkar 🌙")
          c.body = isArabic ? "اضغط مطولاً أو افتح لقراءة الأذكار التفاعلية" : "Press & hold or tap for interactive Azkar"
          c.sound = .default
          c.categoryIdentifier = "AZKAR_CATEGORY"
          c.userInfo = ["mode": "azkar", "categoryId": cat, "languageCode": lang]
          if #available(iOS 15.0, *) { c.interruptionLevel = .timeSensitive }
          var comps = DateComponents(); comps.hour = hour; comps.minute = minute
          center.add(UNNotificationRequest(identifier: "zad_azkar_\(id)", content: c, trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)))
        }
        completion?(true)
      }
    }
  }

  static func replenishIfActive(completion: ((Bool) -> Void)? = nil) {
    IosPeriodicRemindersScheduler.replenishIfActive()
    guard let payload = loadPayload(key: "prayer_payload_json"), isPrayerEnabled(payload) else {
      completion?(true)
      return
    }
    syncPrayerSchedule(payload, savePayload: false, completion: completion)
  }

  private static func dynamicPrayerLimit() -> Int {
    let azkarOn = (loadPayload(key: "azkar_payload_json")?["enabled"] as? Bool ?? false) ? 2 : 0
    let salawatOn = (loadPayload(key: "salawat_payload_json")?["enabled"] as? Bool ?? false) ? 8 : 0
    let seasonalCount = (loadPayload(key: "seasonal_payload_json")?["events"] as? [[String: Any]])?.prefix(6).count ?? 0
    return max(36, maxPrayerNotifications - azkarOn - salawatOn - seasonalCount)
  }

  static func scheduleBackgroundRefresh() {
    guard let payload = loadPayload(key: "prayer_payload_json"), isPrayerEnabled(payload) else { return }
    let request = BGAppRefreshTaskRequest(identifier: refreshTaskId)
    request.earliestBeginDate = Date(timeIntervalSinceNow: 6 * 3600)
    do {
      try BGTaskScheduler.shared.submit(request)
    } catch {
      print("[IosAlarmScheduler] BGTaskScheduler submit failed: \(error.localizedDescription)")
    }
  }

  static func cancelRequests(withPrefixes prefixes: [String], completion: (() -> Void)? = nil) {
    let center = UNUserNotificationCenter.current()
    center.getPendingNotificationRequests { requests in
      let matching = requests.map(\.identifier).filter { id in prefixes.contains { id.hasPrefix($0) } }
      if !matching.isEmpty { center.removePendingNotificationRequests(withIdentifiers: matching) }
      completion?()
    }
  }

  static func computeCoverage(completion: @escaping ([String: Any]) -> Void) {
    UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
      let now = Date()
      let prayerDates = requests
        .filter { $0.identifier.hasPrefix("zad_adhan_") || $0.identifier.hasPrefix("zad_pre_") }
        .compactMap { ($0.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() }
      let daysAhead = prayerDates.max().map { max(0, Int(ceil($0.timeIntervalSince(now) / 86400.0))) } ?? 0
      let hasAzkar = requests.contains { $0.identifier.hasPrefix("zad_azkar_") }
      let p = loadPayload(key: "prayer_payload_json")
      let hasCoords = (p?["latitude"] as? Double) != nil && (p?["longitude"] as? Double) != nil
      let active = !prayerDates.isEmpty || hasAzkar
      completion([
        "scheduledDaysAhead": daysAhead > 0 ? daysAhead : (hasAzkar ? 1 : 0),
        "cachedDaysRemaining": daysAhead > 0 ? daysAhead : (hasAzkar ? 1 : 0),
        "autoRenewActive": active,
        "infiniteCalculation": active && (hasCoords || hasAzkar),
      ])
    }
  }

  private static func loadPayload(key: String) -> [String: Any]? {
    guard let data = sharedDefaults.data(forKey: key) else { return nil }
    return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
  }

  private static func isPrayerEnabled(_ p: [String: Any]) -> Bool {
    (p["adhanEnabled"] as? Bool ?? false) || (p["preAlertEnabled"] as? Bool ?? false) || (p["postCheckinEnabled"] as? Bool ?? false)
  }

  static func recordPrayerCheckin(dateKey: String, prayerKey: String) {
    var list = (sharedDefaults.array(forKey: "pending_prayer_checkins") as? [[String: String]]) ?? []
    if !list.contains(where: { $0["dateKey"] == dateKey && $0["prayerKey"] == prayerKey }) {
      list.append(["dateKey": dateKey, "prayerKey": prayerKey])
      sharedDefaults.set(list, forKey: "pending_prayer_checkins")
    }
  }

  static func consumePrayerCheckins() -> [[String: String]] {
    let list = (sharedDefaults.array(forKey: "pending_prayer_checkins") as? [[String: String]]) ?? []
    if !list.isEmpty { sharedDefaults.removeObject(forKey: "pending_prayer_checkins") }
    return list
  }

  static func setPostPrayerSuppressed(dateKey: String, prayerKey: String, suppressed: Bool) {
    if suppressed {
      let id = "zad_post_\(dateKey)_\(prayerKey)"
      let snoozeId = "zad_post_snooze_\(prayerKey)"
      UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id, snoozeId])
      UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id, snoozeId])
    }
  }

  private static func formatDateKey(_ date: Date) -> String {
    let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", comps.year ?? 2026, comps.month ?? 1, comps.day ?? 1)
  }

  private static func buildPrayerSlots(payload: [String: Any], adhanOn: Bool, preOn: Bool, postOn: Bool) -> [PendingSlot] {
    let now = Date(), cutoff = now.addingTimeInterval(bufferSeconds), lang = payload["languageCode"] as? String ?? "ar", isAr = lang == "ar"
    let mAr = payload["muezzinNameAr"] as? String ?? "", mEn = payload["muezzinNameEn"] as? String ?? ""
    let preOffsetMin = max(1, payload["preAlertOffsetMinutes"] as? Int ?? 5)
    let preTone = payload["preAlertTone"] as? String ?? "prayer_voice"
    let postDelayMin = min(120, max(5, payload["postCheckinDelayMinutes"] as? Int ?? 30))
    let postSnoozeMin = min(45, max(5, payload["postCheckinSnoozeMinutes"] as? Int ?? 15))
    let postSilent = payload["postCheckinSilent"] as? Bool ?? false
    let regRaw = payload["regularRawSound"] as? String ?? "al_harram_regular", fajrRaw = payload["fajrRawSound"] as? String ?? "al_harram_fajr"
    var slots: [PendingSlot] = []

    if let lat = payload["latitude"] as? Double, let lng = payload["longitude"] as? Double {
      let method = payload["calculationMethod"] as? String ?? "egyptian", madhab = payload["madhab"] as? String ?? "shafi"
      for dayOffset in 0..<14 {
        guard let target = Calendar.current.date(byAdding: .day, value: dayOffset, to: now),
              let day = IosPrayerCalculator.calculateDay(latitude: lat, longitude: lng, method: method, madhab: madhab, date: target) else { continue }
        for (idx, item) in day.times.enumerated() {
          let preDate = item.date.addingTimeInterval(-Double(preOffsetMin * 60))
          let preRaw = preTone == "silent" ? "" : (preTone == "chime" ? "pre_adhan_chime" : "pre_adhan_\(item.key)")
          if preOn && preDate > cutoff { slots.append(PendingSlot(id: "zad_pre_\(1000 + dayOffset * 10 + idx)", date: preDate, content: makePreContent(item.titleAr, item.titleEn, preOffsetMin, isAr, preTone, preRaw))) }
          if adhanOn && item.date > cutoff { slots.append(PendingSlot(id: "zad_adhan_\(2000 + dayOffset * 10 + idx)", date: item.date, content: makeAdhanContent(item.key, item.titleAr, item.titleEn, item.date, mAr, mEn, item.key == "fajr" ? fajrRaw : regRaw, lang, isAr))) }
          if postOn {
            var postDate = item.date.addingTimeInterval(Double(postDelayMin * 60))
            if idx + 1 < day.times.count {
              let maxAllowed = day.times[idx + 1].date.addingTimeInterval(-5 * 60)
              if postDate > maxAllowed { postDate = maxAllowed }
            }
            if postDate > cutoff {
              let dk = formatDateKey(item.date)
              slots.append(PendingSlot(id: "zad_post_\(dk)_\(item.key)", date: postDate, content: makePostContent(item.key, dk, item.titleAr, item.titleEn, postDelayMin, postSnoozeMin, postSilent, lang, isAr)))
            }
          }
        }
      }
      if !slots.isEmpty { return slots }
    }

    for e in (payload["entries"] as? [[String: Any]]) ?? [] {
      let key = e["prayerKey"] as? String ?? "fajr", tAr = e["titleAr"] as? String ?? "الفجر", tEn = e["titleEn"] as? String ?? "Fajr"
      let preRaw = e["preRawSound"] as? String ?? "pre_adhan_chime"
      if preOn, let ms = e["preAtMillis"] as? Double {
        let d = Date(timeIntervalSince1970: ms / 1000.0)
        if d > cutoff { slots.append(PendingSlot(id: "zad_pre_\(e["preId"] as? Int ?? 1000)", date: d, content: makePreContent(tAr, tEn, preOffsetMin, isAr, preTone, preRaw))) }
      }
      if adhanOn, let ms = e["adhanAtMillis"] as? Double {
        let d = Date(timeIntervalSince1970: ms / 1000.0)
        if d > cutoff { slots.append(PendingSlot(id: "zad_adhan_\(e["adhanId"] as? Int ?? 2000)", date: d, content: makeAdhanContent(key, tAr, tEn, d, mAr, mEn, e["iosSound"] as? String ?? regRaw, lang, isAr))) }
      }
    }
    return slots
  }

  private static func makePreContent(_ titleAr: String, _ titleEn: String, _ offset: Int, _ isAr: Bool, _ tone: String, _ rawSound: String) -> UNMutableNotificationContent {
    let c = UNMutableNotificationContent()
    c.title = isAr ? "اقتربت صلاة \(titleAr)" : "\(titleEn) Prayer in \(offset)m"
    c.body = isAr ? "بقي \(offset) دقائق لدخول وقت الصلاة • استعد للوضوء" : "\(offset) minutes until prayer • Prepare for Wudu"
    c.sound = IosPeriodicRemindersScheduler.resolveNotificationSound(raw: rawSound, silent: tone == "silent")
    if #available(iOS 15.0, *) { c.interruptionLevel = .timeSensitive }
    return c
  }

  private static func makeAdhanContent(_ key: String, _ tAr: String, _ tEn: String, _ date: Date, _ mAr: String, _ mEn: String, _ raw: String, _ lang: String, _ isAr: Bool) -> UNMutableNotificationContent {
    let c = UNMutableNotificationContent()
    c.title = isAr ? "حان الآن موعد صلاة \(tAr)" : "Time for \(tEn) Prayer"
    c.subtitle = isAr ? mAr : mEn
    c.body = isAr ? "الله أكبر • حي على الصلاة • حي على الفلاح" : "Allahu Akbar • Come to Prayer"
    c.categoryIdentifier = "ADHAN_CATEGORY"
    c.userInfo = ["mode": "adhan", "prayerKey": key, "titleAr": tAr, "titleEn": tEn, "prayerTimeMillis": date.timeIntervalSince1970 * 1000.0, "muezzinNameAr": mAr, "muezzinNameEn": mEn, "rawSound": raw, "languageCode": lang]
    let base = raw.replacingOccurrences(of: ".caf", with: "")
    c.sound = (!base.isEmpty && Bundle.main.url(forResource: base, withExtension: "caf") != nil) ? UNNotificationSound(named: UNNotificationSoundName(rawValue: "\(base).caf")) : .default
    if #available(iOS 15.0, *) { c.interruptionLevel = .timeSensitive }
    return c
  }

  private static func makePostContent(_ key: String, _ dateKey: String, _ tAr: String, _ tEn: String, _ delay: Int, _ snooze: Int, _ silent: Bool, _ lang: String, _ isAr: Bool) -> UNMutableNotificationContent {
    let c = UNMutableNotificationContent()
    c.title = isAr ? "هل صلّيت \(tAr)؟" : "Did you pray \(tEn)?"
    c.body = isAr ? "مرّت \(delay) دقيقة على أذان \(tAr) • سجّل صلاتك بلمسة واحدة" : "\(delay)m since \(tEn) Adhan • Log your prayer in one tap"
    c.categoryIdentifier = "POST_PRAYER_CHECKIN"
    c.userInfo = ["mode": "post_checkin", "prayerKey": key, "dateKey": dateKey, "titleAr": tAr, "titleEn": tEn, "snoozeMinutes": snooze, "silent": silent, "languageCode": lang]
    c.sound = IosPeriodicRemindersScheduler.resolveNotificationSound(raw: silent ? "" : "pre_adhan_chime", silent: silent)
    if #available(iOS 15.0, *) { c.interruptionLevel = .timeSensitive }
    return c
  }
}
