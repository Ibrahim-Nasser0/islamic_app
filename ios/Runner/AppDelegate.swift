import AVFoundation
import BackgroundTasks
import Flutter
import SwiftUI
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UNUserNotificationCenterDelegate {
  private var nativeChannel: FlutterMethodChannel?
  private var audioPlayer: AVAudioPlayer?
  private var sharedDefaults: UserDefaults { IosAlarmScheduler.sharedDefaults }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let center = UNUserNotificationCenter.current()
    center.delegate = self
    registerNotificationCategories(center: center)
    registerBackgroundRefresh()
    registerLifecycleObservers()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func registerLifecycleObservers() {
    NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
      IosAlarmScheduler.replenishIfActive()
    }
    NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { _ in
      IosAlarmScheduler.scheduleBackgroundRefresh()
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "com.example.islamic_app/native_alarms",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    nativeChannel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handleMethodCall(call, result: result)
    }
  }

  private func registerBackgroundRefresh() {
    BGTaskScheduler.shared.register(forTaskWithIdentifier: IosAlarmScheduler.refreshTaskId, using: nil) { task in
      guard let refreshTask = task as? BGAppRefreshTask else {
        task.setTaskCompleted(success: false)
        return
      }
      refreshTask.expirationHandler = { refreshTask.setTaskCompleted(success: false) }
      IosAlarmScheduler.replenishIfActive { ok in
        IosAlarmScheduler.scheduleBackgroundRefresh()
        refreshTask.setTaskCompleted(success: ok)
      }
    }
  }

  private func registerNotificationCategories(center: UNUserNotificationCenter) {
    let stopAdhan = UNNotificationAction(identifier: "STOP_ADHAN", title: "إيقاف الأذان • Stop", options: [.destructive])
    let openQibla = UNNotificationAction(identifier: "OPEN_QIBLA", title: "القبلة • Qibla", options: [.foreground])
    let adhanCat = UNNotificationCategory(identifier: "ADHAN_CATEGORY", actions: [openQibla, stopAdhan], intentIdentifiers: [], options: [.customDismissAction])
    let startAzkar = UNNotificationAction(identifier: "START_AZKAR", title: "بدء الأذكار • Start Azkar", options: [.foreground])
    let snoozeAzkar = UNNotificationAction(identifier: "SNOOZE_AZKAR", title: "تأجيل ٣٠ د • Snooze 30m", options: [])
    let azkarCat = UNNotificationCategory(identifier: "AZKAR_CATEGORY", actions: [startAzkar, snoozeAzkar], intentIdentifiers: [], options: [])
    let salawatCat = IosPeriodicRemindersScheduler.registerSalawatCategory()
    let postDone = UNNotificationAction(identifier: "POST_PRAYER_DONE", title: "صلّيت ✓ • Prayed ✓", options: [])
    let postSnooze = UNNotificationAction(identifier: "POST_PRAYER_SNOOZE", title: "لم أصلِّ بعد (ذكّرني) • Remind Later", options: [])
    let postCat = UNNotificationCategory(identifier: "POST_PRAYER_CHECKIN", actions: [postDone, postSnooze], intentIdentifiers: [], options: [])
    center.setNotificationCategories([adhanCat, azkarCat, salawatCat, postCat])
  }

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "syncPrayerSchedule":
      guard let args = call.arguments as? [String: Any] else { result(false); return }
      IosAlarmScheduler.syncPrayerSchedule(args) { ok in DispatchQueue.main.async { result(ok) } }
    case "syncAzkarSchedule":
      guard let args = call.arguments as? [String: Any] else { result(false); return }
      IosAlarmScheduler.syncAzkarSchedule(args) { ok in DispatchQueue.main.async { result(ok) } }
    case "syncSalawatSchedule":
      guard let args = call.arguments as? [String: Any] else { result(false); return }
      IosPeriodicRemindersScheduler.syncSalawatSchedule(args) { ok in DispatchQueue.main.async { result(ok) } }
    case "syncSeasonalAudioSchedule":
      guard let args = call.arguments as? [String: Any] else { result(false); return }
      IosPeriodicRemindersScheduler.syncSeasonalAudio(args) { ok in DispatchQueue.main.async { result(ok) } }
    case "consumeSalawatCount": result(IosPeriodicRemindersScheduler.consumeSalawatCount())
    case "consumePrayerCheckins": result(IosAlarmScheduler.consumePrayerCheckins())
    case "setPostPrayerSuppressed":
      if let args = call.arguments as? [String: Any],
         let dateKey = args["dateKey"] as? String,
         let prayerKey = args["prayerKey"] as? String {
        IosAlarmScheduler.setPostPrayerSuppressed(dateKey: dateKey, prayerKey: prayerKey, suppressed: args["suppressed"] as? Bool ?? true)
      }
      result(nil)
    case "cancelPrayerAlarms":
      IosAlarmScheduler.cancelRequests(withPrefixes: ["zad_pre_", "zad_adhan_", "zad_post_"]) { DispatchQueue.main.async { result(nil) } }
    case "cancelAzkarAlarms":
      IosAlarmScheduler.cancelRequests(withPrefixes: ["zad_azkar_"]) { DispatchQueue.main.async { result(nil) } }
    case "consumePendingLaunchRoute": result(consumePendingRoute())
    case "consumeDhikrUpdates": result(consumeDhikrUpdates())
    case "checkReliability":
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        let allowed = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
        DispatchQueue.main.async { result(["notifications": allowed, "exactAlarms": true, "batteryUnrestricted": true, "fullScreenIntent": true]) }
      }
    case "getAlarmCoverage":
      IosAlarmScheduler.computeCoverage { coverage in DispatchQueue.main.async { result(coverage) } }
    case "requestPermissions":
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in DispatchQueue.main.async { result(granted) } }
    case "previewNativeAdhan":
      if let args = call.arguments as? [String: Any] { presentNativeSanctuary(mode: "adhan", payload: args) }
      result(nil)
    case "previewNativeAzkar":
      if let args = call.arguments as? [String: Any] { presentNativeSanctuary(mode: "azkar", payload: args) }
      result(nil)
    case "openNotificationSettings", "openBatterySettings", "openExactAlarmSettings", "openFullScreenIntentSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
      result(nil)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func presentNativeSanctuary(mode: String, payload: [String: Any]) {
    DispatchQueue.main.async {
      guard let rootVc = self.topViewController() else { return }
      if mode == "adhan" { self.startFullAdhanAudio(rawSound: payload["rawSound"] as? String ?? "al_harram_fajr") }
      let view = NativeSanctuarySheet(
        mode: mode, payload: payload, onStopAudio: { [weak self] in self?.stopAudio() },
        onRecordDhikrUpdate: { [weak self] c, d, r in self?.recordDhikrUpdate(categoryId: c, dhikrId: d, remaining: r) },
        onOpenRoute: { [weak self, weak rootVc] route, args in self?.stopAudio(); rootVc?.dismiss(animated: true) { self?.dispatchOrStoreRoute(route, args: args) } },
        onDismiss: { [weak self, weak rootVc] in self?.stopAudio(); rootVc?.dismiss(animated: true) }
      )
      let host = UIHostingController(rootView: view)
      host.modalPresentationStyle = .fullScreen
      rootVc.present(host, animated: true)
    }
  }

  private func startFullAdhanAudio(rawSound: String) {
    stopAudio()
    let map = [
      "abdulbasit_fajr": "audio/abdulbasit/abd-elbaset-fajr",
      "abdulbasit_regular": "audio/abdulbasit/abd-elbaset-regular",
      "alafasy_fajr": "audio/alafasy/alafasy-fajr",
      "alafasy_regular": "audio/alafasy/alafasy-regular",
      "al_harram_fajr": "audio/harram/al-harram-fajr",
    ]
    let subpath = map[rawSound] ?? "audio/harram/al-harram-regular"
    guard let path = Bundle.main.path(forResource: "Frameworks/App.framework/flutter_assets/assets/\(subpath)", ofType: "mp3") else { return }
    do {
      try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
      try AVAudioSession.sharedInstance().setActive(true)
      audioPlayer = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
      audioPlayer?.play()
    } catch { print("[AppDelegate] Adhan audio playback failed: \(error.localizedDescription)") }
  }

  private func stopAudio() { audioPlayer?.stop(); audioPlayer = nil }

  private func recordDhikrUpdate(categoryId: String, dhikrId: String, remaining: Int) {
    var list = (sharedDefaults.array(forKey: "pending_dhikr_updates") as? [[String: Any]]) ?? []
    list.removeAll { ($0["categoryId"] as? String) == categoryId && ($0["dhikrId"] as? String) == dhikrId }
    list.append(["categoryId": categoryId, "dhikrId": dhikrId, "remaining": remaining])
    sharedDefaults.set(list, forKey: "pending_dhikr_updates")
  }

  private func consumeDhikrUpdates() -> [[String: Any]] {
    let list = (sharedDefaults.array(forKey: "pending_dhikr_updates") as? [[String: Any]]) ?? []
    sharedDefaults.removeObject(forKey: "pending_dhikr_updates")
    return list
  }

  private func dispatchOrStoreRoute(_ route: String, args: [String: Any]?) {
    if let channel = nativeChannel {
      channel.invokeMethod("openRoute", arguments: ["route": route, "args": args as Any])
    } else {
      sharedDefaults.set(route, forKey: "pending_launch_route")
      if let args { sharedDefaults.set(args, forKey: "pending_launch_args") }
    }
  }

  private func consumePendingRoute() -> [String: Any]? {
    guard let route = sharedDefaults.string(forKey: "pending_launch_route") else { return nil }
    let args = sharedDefaults.dictionary(forKey: "pending_launch_args")
    sharedDefaults.removeObject(forKey: "pending_launch_route")
    sharedDefaults.removeObject(forKey: "pending_launch_args")
    return ["route": route, "args": args as Any]
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    var top = scenes.first(where: { $0.activationState == .foregroundActive })?.windows.first(where: \.isKeyWindow)?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }

  override func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    IosAlarmScheduler.replenishIfActive()
    completionHandler([.banner, .sound, .list])
  }

  override func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
    let userInfo = response.notification.request.content.userInfo
    if response.actionIdentifier == "STOP_ADHAN" { stopAudio() }
    else if response.actionIdentifier == "MARK_SALAWAT" { IosPeriodicRemindersScheduler.incrementSalawatCount() }
    else if response.actionIdentifier == "POST_PRAYER_DONE" {
      if let dk = userInfo["dateKey"] as? String, let pk = userInfo["prayerKey"] as? String {
        IosAlarmScheduler.recordPrayerCheckin(dateKey: dk, prayerKey: pk)
      }
    } else if response.actionIdentifier == "POST_PRAYER_SNOOZE" {
      let pk = userInfo["prayerKey"] as? String ?? "fajr", dk = userInfo["dateKey"] as? String ?? ""
      let tAr = userInfo["titleAr"] as? String ?? "الصلاة", tEn = userInfo["titleEn"] as? String ?? "Prayer"
      let lang = userInfo["languageCode"] as? String ?? "ar", snooze = userInfo["snoozeMinutes"] as? Int ?? 15
      let c = UNMutableNotificationContent()
      c.title = lang == "ar" ? "هل صلّيت \(tAr)؟" : "Did you pray \(tEn)?"
      c.body = lang == "ar" ? "تذكير لطيف بأداء صلاة \(tAr)" : "Gentle reminder for \(tEn) Prayer"
      c.categoryIdentifier = "POST_PRAYER_CHECKIN"
      c.userInfo = ["mode": "post_checkin", "prayerKey": pk, "dateKey": dk, "titleAr": tAr, "titleEn": tEn, "languageCode": lang]
      center.add(UNNotificationRequest(identifier: "zad_post_snooze_\(pk)", content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: Double(snooze * 60), repeats: false)))
    } else if (userInfo["mode"] as? String) == "post_checkin" {
      dispatchOrStoreRoute("/worship-stats", args: nil)
    }
    else if response.actionIdentifier == "OPEN_QIBLA" { dispatchOrStoreRoute("/qibla", args: nil) }
    else if let route = userInfo["route"] as? String { dispatchOrStoreRoute(route, args: nil) }
    else if response.actionIdentifier == "START_AZKAR" || (userInfo["mode"] as? String) == "azkar" {
      dispatchOrStoreRoute("/azkar-category", args: ["categoryId": userInfo["categoryId"] as? String ?? "morning"])
    } else if response.actionIdentifier == "SNOOZE_AZKAR" {
      let cat = userInfo["categoryId"] as? String ?? "morning", lang = userInfo["languageCode"] as? String ?? "ar"
      let content = UNMutableNotificationContent()
      content.title = lang == "ar" ? "تذكير الأذكار" : "Azkar Reminder"
      content.body = lang == "ar" ? "حان موعد الأذكار المؤجل" : "Time for your snoozed Azkar"
      content.categoryIdentifier = "AZKAR_CATEGORY"
      content.userInfo = ["mode": "azkar", "categoryId": cat, "languageCode": lang]
      center.add(UNNotificationRequest(identifier: "zad_azkar_snooze", content: content, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 30 * 60, repeats: false)))
    } else if (userInfo["mode"] as? String) == "adhan" {
      var mapped: [String: Any] = [:]
      for (k, v) in userInfo { mapped["\(k)"] = v }
      presentNativeSanctuary(mode: "adhan", payload: mapped)
    }
    IosAlarmScheduler.replenishIfActive()
    completionHandler()
  }
}
