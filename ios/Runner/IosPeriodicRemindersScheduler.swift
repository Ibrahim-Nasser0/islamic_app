import Foundation
import UserNotifications

/// Manages iOS Salawat periodic notifications and Ramadan/Eid seasonal alerts
/// while strictly coexisting inside Apple's 64-notification pending cap.
enum IosPeriodicRemindersScheduler {
  static func registerSalawatCategory() -> UNNotificationCategory {
    let markAction = UNNotificationAction(
      identifier: "MARK_SALAWAT",
      title: "صلّيت عليه ﷺ ✓",
      options: []
    )
    return UNNotificationCategory(
      identifier: "SALAWAT_CATEGORY",
      actions: [markAction],
      intentIdentifiers: [],
      options: []
    )
  }

  static func resolveNotificationSound(raw: String, silent: Bool = false) -> UNNotificationSound? {
    if silent || raw.isEmpty { return nil }
    let base = raw.replacingOccurrences(of: ".caf", with: "").replacingOccurrences(of: ".wav", with: "")
    for ext in ["caf", "wav"] {
      if Bundle.main.url(forResource: base, withExtension: ext) != nil {
        return UNNotificationSound(named: UNNotificationSoundName(rawValue: "\(base).\(ext)"))
      }
    }
    if Bundle.main.url(forResource: "pre_adhan_chime", withExtension: "wav") != nil {
      return UNNotificationSound(named: UNNotificationSoundName(rawValue: "pre_adhan_chime.wav"))
    }
    return .default
  }

  static func syncSalawatSchedule(_ payload: [String: Any], savePayload: Bool = true, completion: ((Bool) -> Void)? = nil) {
    if savePayload, let data = try? JSONSerialization.data(withJSONObject: payload) {
      IosAlarmScheduler.sharedDefaults.set(data, forKey: "salawat_payload_json")
    }
    IosAlarmScheduler.cancelRequests(withPrefixes: ["zad_salawat_"]) {
      let enabled = payload["enabled"] as? Bool ?? false
      guard enabled else {
        IosAlarmScheduler.replenishIfActive { completion?($0) }
        return
      }
      let lang = payload["languageCode"] as? String ?? "ar", isAr = lang == "ar"
      let soundMode = payload["soundMode"] as? String ?? "voice"
      let rawSound = payload["rawSound"] as? String ?? "salawat_voice"
      let quickOn = payload["quickActionEnabled"] as? Bool ?? true
      let intervalMin = max(5, min(720, payload["intervalMinutes"] as? Int ?? 60))
      let quietOn = payload["quietEnabled"] as? Bool ?? true
      let qStart = payload["quietStartMinutes"] as? Int ?? (23 * 60)
      let qEnd = payload["quietEndMinutes"] as? Int ?? (5 * 60)
      let dates = nextDates(from: Date(), intervalMin: intervalMin, quietOn: quietOn, qStart: qStart, qEnd: qEnd, count: 8)
      let center = UNUserNotificationCenter.current()
      for (idx, dt) in dates.enumerated() {
        let c = UNMutableNotificationContent()
        c.title = isAr ? "صلِّ على محمد ﷺ" : "Salli ala Muhammad ﷺ"
        c.body = isAr
          ? "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ"
          : "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ • Dhikr Reminder"
        c.sound = resolveNotificationSound(raw: rawSound, silent: soundMode == "silent")
        if quickOn { c.categoryIdentifier = "SALAWAT_CATEGORY" }
        c.userInfo = ["mode": "salawat", "route": "/tasbeeh"]
        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: dt)
        center.add(UNNotificationRequest(
          identifier: "zad_salawat_\(5900 + idx)",
          content: c,
          trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        ))
      }
      IosAlarmScheduler.scheduleBackgroundRefresh()
      completion?(true)
    }
  }

  static func syncSeasonalAudio(_ payload: [String: Any], savePayload: Bool = true, completion: ((Bool) -> Void)? = nil) {
    if savePayload, let data = try? JSONSerialization.data(withJSONObject: payload) {
      IosAlarmScheduler.sharedDefaults.set(data, forKey: "seasonal_payload_json")
    }
    IosAlarmScheduler.cancelRequests(withPrefixes: ["zad_seasonal_"]) {
      guard payload["enabled"] as? Bool ?? false else { completion?(true); return }
      let lang = payload["languageCode"] as? String ?? "ar", isAr = lang == "ar"
      let now = Date(), center = UNUserNotificationCenter.current()
      let events = (payload["events"] as? [[String: Any]] ?? []).prefix(6)
      for ev in events {
        guard let ms = ev["atMillis"] as? Double else { continue }
        let dt = Date(timeIntervalSince1970: ms / 1000.0)
        if dt <= now.addingTimeInterval(5) { continue }
        let id = ev["id"] as? Int ?? 6100
        let type = ev["type"] as? String ?? "suhoor"
        let raw = ev["rawSound"] as? String ?? "pre_adhan_chime"
        let off = ev["offsetMin"] as? Int ?? 0
        let isEid = type == "eid_fitr" || type == "eid_adha"
        let c = UNMutableNotificationContent()
        (c.title, c.body) = seasonalCopy(type: type, isAr: isAr, offset: off)
        c.sound = resolveNotificationSound(raw: raw)
        c.userInfo = ["mode": "seasonal", "route": isEid ? "/eid-mode" : "/ramadan-mode"]
        if #available(iOS 15.0, *) { c.interruptionLevel = .timeSensitive }
        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: dt)
        center.add(UNNotificationRequest(
          identifier: "zad_seasonal_\(id)",
          content: c,
          trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        ))
      }
      completion?(true)
    }
  }

  static func replenishIfActive() {
    if let data = IosAlarmScheduler.sharedDefaults.data(forKey: "salawat_payload_json"),
       let p = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
       (p["enabled"] as? Bool ?? false) {
      syncSalawatSchedule(p, savePayload: false)
    }
    if let data = IosAlarmScheduler.sharedDefaults.data(forKey: "seasonal_payload_json"),
       let p = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
       (p["enabled"] as? Bool ?? false) {
      syncSeasonalAudio(p, savePayload: false)
    }
  }

  static func incrementSalawatCount() {
    let cur = IosAlarmScheduler.sharedDefaults.integer(forKey: "pending_salawat_count")
    IosAlarmScheduler.sharedDefaults.set(cur + 1, forKey: "pending_salawat_count")
  }

  static func consumeSalawatCount() -> Int {
    let cur = IosAlarmScheduler.sharedDefaults.integer(forKey: "pending_salawat_count")
    if cur > 0 { IosAlarmScheduler.sharedDefaults.removeObject(forKey: "pending_salawat_count") }
    return cur
  }

  private static func nextDates(from start: Date, intervalMin: Int, quietOn: Bool, qStart: Int, qEnd: Int, count: Int) -> [Date] {
    var result: [Date] = []
    var cursor = start
    for _ in 0..<count {
      var cand = cursor.addingTimeInterval(Double(intervalMin * 60))
      if quietOn && qStart != qEnd {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: cand)
        let mod = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        let inQuiet = qStart < qEnd ? (mod >= qStart && mod < qEnd) : (mod >= qStart || mod < qEnd)
        if inQuiet {
          var endComps = Calendar.current.dateComponents([.year, .month, .day], from: cand)
          endComps.hour = (qEnd % 1440) / 60; endComps.minute = (qEnd % 1440) % 60; endComps.second = 0
          var resume = Calendar.current.date(from: endComps) ?? cand
          if resume <= cand { resume = Calendar.current.date(byAdding: .day, value: 1, to: resume) ?? resume }
          cand = resume.addingTimeInterval(60)
        }
      }
      result.append(cand)
      cursor = cand
    }
    return result
  }

  private static func seasonalCopy(type: String, isAr: Bool, offset: Int) -> (String, String) {
    switch type {
    case "suhoor":
      return isAr
        ? ("وقت السحور • رمضان المبارك", "بقي \(offset) دقيقة على الفجر • تسحّروا فإن في السحور بركة")
        : ("Suhoor Time • Ramadan", "\(offset)m until Fajr • Blessed Suhoor")
    case "tarawih":
      return isAr ? ("صلاة التراويح والقيام", "تهيّأ لقيام الليل وتلاوة القرآن") : ("Tarawih & Night Prayer", "Prepare for Qiyam")
    case "qadr":
      return isAr
        ? ("الثلث الأخير من الليل • ليلة \(offset) رمضان", "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي")
        : ("Last Third of Night • Night \(offset)", "اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي")
    default:
      return isAr
        ? ("الله أكبر الله أكبر • صباح العيد", "تكبيرات العيد وسنن صباح العيد المبارك")
        : ("Allahu Akbar • Eid Morning", "الله أكبر الله أكبر لا إله إلا الله")
    }
  }
}
