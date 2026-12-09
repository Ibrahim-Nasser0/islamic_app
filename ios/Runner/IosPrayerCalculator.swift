import Foundation

struct IosComputedDay {
  let hijriAr: String
  let hijriEn: String
  let times: [(key: String, titleAr: String, titleEn: String, date: Date)]
}

private struct IosPrayerParams {
  let fajrAngle: Double
  let ishaAngle: Double
  let ishaIntervalMinutes: Int
  let dhuhrAdjustMin: Int
  let sunriseAdjustMin: Int
  let asrAdjustMin: Int
  let maghribAdjustMin: Int
  let madhabShadow: Double
  let roundUp: Bool

  static func resolve(method: String, madhab: String) -> IosPrayerParams {
    let shadow = madhab.lowercased() == "hanafi" ? 2.0 : 1.0
    switch method.lowercased() {
    case "muslim_world_league", "turkey":
      return IosPrayerParams(fajrAngle: 18.0, ishaAngle: 17.0, ishaIntervalMinutes: 0, dhuhrAdjustMin: method.lowercased() == "turkey" ? 5 : 1, sunriseAdjustMin: method.lowercased() == "turkey" ? -7 : 0, asrAdjustMin: method.lowercased() == "turkey" ? 4 : 0, maghribAdjustMin: method.lowercased() == "turkey" ? 7 : 0, madhabShadow: shadow, roundUp: false)
    case "karachi":
      return IosPrayerParams(fajrAngle: 18.0, ishaAngle: 18.0, ishaIntervalMinutes: 0, dhuhrAdjustMin: 1, sunriseAdjustMin: 0, asrAdjustMin: 0, maghribAdjustMin: 0, madhabShadow: shadow, roundUp: false)
    case "umm_al_qura", "qatar":
      return IosPrayerParams(fajrAngle: method.lowercased() == "qatar" ? 18.0 : 18.5, ishaAngle: 0.0, ishaIntervalMinutes: 90, dhuhrAdjustMin: 0, sunriseAdjustMin: 0, asrAdjustMin: 0, maghribAdjustMin: 0, madhabShadow: shadow, roundUp: false)
    case "dubai":
      return IosPrayerParams(fajrAngle: 18.2, ishaAngle: 18.2, ishaIntervalMinutes: 0, dhuhrAdjustMin: 3, sunriseAdjustMin: -3, asrAdjustMin: 3, maghribAdjustMin: 3, madhabShadow: shadow, roundUp: false)
    case "moon_sighting_committee":
      return IosPrayerParams(fajrAngle: 18.0, ishaAngle: 18.0, ishaIntervalMinutes: 0, dhuhrAdjustMin: 5, sunriseAdjustMin: 0, asrAdjustMin: 0, maghribAdjustMin: 3, madhabShadow: shadow, roundUp: false)
    case "north_america":
      return IosPrayerParams(fajrAngle: 15.0, ishaAngle: 15.0, ishaIntervalMinutes: 0, dhuhrAdjustMin: 1, sunriseAdjustMin: 0, asrAdjustMin: 0, maghribAdjustMin: 0, madhabShadow: shadow, roundUp: false)
    case "kuwait":
      return IosPrayerParams(fajrAngle: 18.0, ishaAngle: 17.5, ishaIntervalMinutes: 0, dhuhrAdjustMin: 0, sunriseAdjustMin: 0, asrAdjustMin: 0, maghribAdjustMin: 0, madhabShadow: shadow, roundUp: false)
    case "singapore":
      return IosPrayerParams(fajrAngle: 20.0, ishaAngle: 18.0, ishaIntervalMinutes: 0, dhuhrAdjustMin: 1, sunriseAdjustMin: 0, asrAdjustMin: 0, maghribAdjustMin: 0, madhabShadow: shadow, roundUp: true)
    default:
      return IosPrayerParams(fajrAngle: 19.5, ishaAngle: 17.5, ishaIntervalMinutes: 0, dhuhrAdjustMin: 1, sunriseAdjustMin: 0, asrAdjustMin: 0, maghribAdjustMin: 0, madhabShadow: shadow, roundUp: false)
    }
  }
}

private struct IosSolarCoords {
  let dec: Double
  let ra: Double
  let sidereal: Double

  init(jd: Double) {
    let t = (jd - 2451545.0) / 36525.0
    let l0 = IosPrayerCalculator.unwind(280.4664567 + 36000.76983 * t + 0.0003032 * t * t)
    let lp = IosPrayerCalculator.unwind(218.3165 + 481267.8813 * t)
    let m = IosPrayerCalculator.unwind(357.52911 + 35999.05029 * t - 0.0001537 * t * t)
    let om = IosPrayerCalculator.unwind(125.04452 - 1934.136261 * t + 0.0020708 * t * t + t * t * t / 450000.0)
    let mr = m * .pi / 180.0
    let c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * sin(mr) + (0.019993 - 0.000101 * t) * sin(2 * mr) + 0.000289 * sin(3 * mr)
    let lam = IosPrayerCalculator.unwind(l0 + c - 0.00569 - 0.00478 * sin((125.04 - 1934.136 * t) * .pi / 180.0)) * .pi / 180.0
    let theta0 = IosPrayerCalculator.unwind(280.46061837 + 360.98564736629 * (jd - 2451545.0) + 0.000387933 * t * t - t * t * t / 38710000.0)
    let dPsi = (-17.2 * sin(om * .pi / 180.0) - 1.32 * sin(2 * l0 * .pi / 180.0) - 0.23 * sin(2 * lp * .pi / 180.0) + 0.21 * sin(2 * om * .pi / 180.0)) / 3600.0
    let dEps = (9.2 * cos(om * .pi / 180.0) + 0.57 * cos(2 * l0 * .pi / 180.0) + 0.10 * cos(2 * lp * .pi / 180.0) - 0.09 * cos(2 * om * .pi / 180.0)) / 3600.0
    let e0 = 23.439291 - 0.013004167 * t - 0.0000001639 * t * t + 0.0000005036 * t * t * t
    let eApp = (e0 + 0.00256 * cos((125.04 - 1934.136 * t) * .pi / 180.0)) * .pi / 180.0
    dec = asin(sin(eApp) * sin(lam)) * 180.0 / .pi
    ra = IosPrayerCalculator.unwind(atan2(cos(eApp) * sin(lam), cos(lam)) * 180.0 / .pi)
    sidereal = theta0 + dPsi * cos((e0 + dEps) * .pi / 180.0)
  }
}

enum IosPrayerCalculator {
  static func calculateDay(latitude: Double, longitude: Double, method: String, madhab: String, date: Date) -> IosComputedDay? {
    let localCal = Calendar(identifier: .gregorian)
    let dc = localCal.dateComponents([.year, .month, .day], from: date)
    guard let year = dc.year, let month = dc.month, let day = dc.day else { return nil }
    var utcCal = Calendar(identifier: .gregorian)
    utcCal.timeZone = TimeZone(secondsFromGMT: 0)!
    guard let utcMidnight = utcCal.date(from: DateComponents(year: year, month: month, day: day, hour: 0, minute: 0, second: 0)),
          let nextUtc = utcCal.date(byAdding: .day, value: 1, to: utcMidnight) else { return nil }
    let ndc = utcCal.dateComponents([.year, .month, .day], from: nextUtc)
    guard let ny = ndc.year, let nm = ndc.month, let nd = ndc.day else { return nil }

    let params = IosPrayerParams.resolve(method: method, madhab: madhab)
    let jd = julianDay(year, month, day)
    let njd = julianDay(ny, nm, nd)
    let sPrev = IosSolarCoords(jd: jd - 1), sCurr = IosSolarCoords(jd: jd), sNext = IosSolarCoords(jd: jd + 1), sTom = IosSolarCoords(jd: njd)
    let m0 = approxTransit(longitude, sCurr.sidereal, sCurr.ra)
    let nm0 = approxTransit(longitude, sTom.sidereal, sTom.ra)
    let lw = -longitude

    let transitH = m0 + closestAngle(unwind(sCurr.sidereal + 360.985647 * m0) - lw - unwind(interpAngles(sCurr.ra, sPrev.ra, sNext.ra, m0))) / -360.0
    let dhuhrDate = dateFromHours(utcMidnight, transitH * 24.0)
    let sunriseDate = dateFromHours(utcMidnight, hourAngle(m0, -50.0 / 60.0, latitude, longitude, false, sCurr, sPrev, sNext))
    let sunsetDate = dateFromHours(utcMidnight, hourAngle(m0, -50.0 / 60.0, latitude, longitude, true, sCurr, sPrev, sNext))
    let tomSunrise = dateFromHours(nextUtc, hourAngle(nm0, -50.0 / 60.0, latitude, longitude, false, sTom, sCurr, IosSolarCoords(jd: njd + 1)))
    guard let rawDhuhr = dhuhrDate, let rawSunrise = sunriseDate, let rawSunset = sunsetDate, let tomRise = tomSunrise else { return nil }

    let asrAngle = atan(1.0 / (params.madhabShadow + tan(abs(latitude - sCurr.dec) * .pi / 180.0))) * 180.0 / .pi
    guard let rawAsr = dateFromHours(utcMidnight, hourAngle(m0, asrAngle, latitude, longitude, true, sCurr, sPrev, sNext)) else { return nil }

    let night = tomRise.timeIntervalSince(rawSunset)
    let portion = latitude > 48.0 ? 1.0 / 7.0 : 0.5
    var fajr = dateFromHours(utcMidnight, hourAngle(m0, -params.fajrAngle, latitude, longitude, false, sCurr, sPrev, sNext))
    let safeFajr = rawSunrise.addingTimeInterval(-portion * night)
    if fajr == nil || fajr! < safeFajr { fajr = safeFajr }
    var isha: Date?
    if params.ishaIntervalMinutes > 0 {
      isha = rawSunset.addingTimeInterval(Double(params.ishaIntervalMinutes * 60))
    } else {
      isha = dateFromHours(utcMidnight, hourAngle(m0, -params.ishaAngle, latitude, longitude, true, sCurr, sPrev, sNext))
      let safeIsha = rawSunset.addingTimeInterval(portion * night)
      if isha == nil || isha! > safeIsha { isha = safeIsha }
    }
    guard let rawFajr = fajr, let rawIsha = isha else { return nil }

    let hijri = formatHijri(year: year, month: month, day: day)
    let finalTimes: [(String, String, String, Date)] = [
      ("fajr", "الفجر", "Fajr", roundMinute(rawFajr, roundUp: params.roundUp)),
      ("dhuhr", "الظهر", "Dhuhr", roundMinute(rawDhuhr.addingTimeInterval(Double(params.dhuhrAdjustMin * 60)), roundUp: params.roundUp)),
      ("asr", "العصر", "Asr", roundMinute(rawAsr.addingTimeInterval(Double(params.asrAdjustMin * 60)), roundUp: params.roundUp)),
      ("maghrib", "المغرب", "Maghrib", roundMinute(rawSunset.addingTimeInterval(Double(params.maghribAdjustMin * 60)), roundUp: params.roundUp)),
      ("isha", "العشاء", "Isha", roundMinute(rawIsha, roundUp: params.roundUp)),
    ]
    return IosComputedDay(hijriAr: hijri.0, hijriEn: hijri.1, times: finalTimes)
  }

  private static func julianDay(_ y: Int, _ m: Int, _ d: Int) -> Double {
    let yy = m > 2 ? y : y - 1, mm = m > 2 ? m : m + 12
    let a = yy / 100, b = 2 - a + a / 4
    return Double(Int(365.25 * Double(yy + 4716))) + Double(Int(30.6001 * Double(mm + 1))) + Double(d) + Double(b) - 1524.5
  }

  private static func approxTransit(_ lon: Double, _ theta0: Double, _ ra: Double) -> Double {
    let lw = -lon
    let m0 = unwind((ra + lw - theta0) / 360.0, maxVal: 1.0)
    let expT = unwind((12.0 - lon / 15.0) / 24.0, maxVal: 1.0)
    if m0 - expT > 0.5 { return m0 - 1.0 }
    if expT - m0 > 0.5 { return m0 + 1.0 }
    return m0
  }

  private static func hourAngle(_ m0: Double, _ h0: Double, _ lat: Double, _ lon: Double, _ after: Bool, _ c: IosSolarCoords, _ p: IosSolarCoords, _ n: IosSolarCoords) -> Double {
    let lw = -lon, lr = lat * .pi / 180.0, dr2 = c.dec * .pi / 180.0
    let cosVal = (sin(h0 * .pi / 180.0) - sin(lr) * sin(dr2)) / (cos(lr) * cos(dr2))
    let hBig = acos(cosVal) * 180.0 / .pi
    let m = after ? m0 + hBig / 360.0 : m0 - hBig / 360.0
    let theta = unwind(c.sidereal + 360.985647 * m)
    let alpha = unwind(interpAngles(c.ra, p.ra, n.ra, m))
    let delta = interp(c.dec, p.dec, n.dec, m)
    let hLoc = theta - lw - alpha
    let alt = asin(sin(lr) * sin(delta * .pi / 180.0) + cos(lr) * cos(delta * .pi / 180.0) * cos(hLoc * .pi / 180.0)) * 180.0 / .pi
    let dm = (alt - h0) / (360.0 * cos(delta * .pi / 180.0) * cos(lr) * sin(hLoc * .pi / 180.0))
    return (m + dm) * 24.0
  }

  private static func dateFromHours(_ utcMidnight: Date, _ hoursVal: Double) -> Date? {
    guard hoursVal.isFinite else { return nil }
    let h = floor(hoursVal), m = floor((hoursVal - h) * 60.0), s = floor((hoursVal - h - m / 60.0) * 3600.0)
    return utcMidnight.addingTimeInterval(h * 3600.0 + m * 60.0 + s)
  }

  private static func roundMinute(_ date: Date, roundUp: Bool) -> Date {
    let totalSec = date.timeIntervalSince1970.rounded()
    let sec = Int(totalSec) % 60
    let rem = sec < 0 ? sec + 60 : sec
    let base = Date(timeIntervalSince1970: totalSec - Double(rem))
    return (roundUp ? rem > 0 : rem >= 30) ? base.addingTimeInterval(60.0) : base
  }

  private static func interp(_ y2: Double, _ y1: Double, _ y3: Double, _ n: Double) -> Double {
    let a = y2 - y1, b = y3 - y2
    return y2 + (n / 2.0) * (a + b + n * (b - a))
  }

  private static func interpAngles(_ y2: Double, _ y1: Double, _ y3: Double, _ n: Double) -> Double {
    let a = unwind(y2 - y1), b = unwind(y3 - y2)
    return y2 + (n / 2.0) * (a + b + n * (b - a))
  }

  static func unwind(_ v: Double, maxVal: Double = 360.0) -> Double { v - maxVal * floor(v / maxVal) }
  private static func closestAngle(_ a: Double) -> Double { (a >= -180 && a <= 180) ? a : a - 360.0 * (a / 360.0).rounded() }

  static func formatHijri(year: Int, month: Int, day: Int) -> (String, String) {
    let ar = ["محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى", "جمادى الآخرة", "رجب", "شعبان", "رمضان", "شوال", "ذو القعدة", "ذو الحجة"]
    let en = ["Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Thani", "Jumada al-Ula", "Jumada al-Akhirah", "Rajab", "Sha'ban", "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"]
    var m = month, y = year
    if m < 3 { y -= 1; m += 12 }
    let a = Int(floor(Double(y) / 100.0)), b = 2 - a + Int(floor(Double(a) / 4.0))
    let jd = Int(floor(365.25 * Double(y + 4716))) + Int(floor(30.6001 * Double(m + 1))) + day + b - 1524
    var l = jd - 1948440 + 10632
    let n = Int(floor(Double(l - 1) / 10631.0))
    l = l - 10631 * n + 354
    let j = Int(floor(Double(10985 - l) / 5316.0)) * Int(floor(Double(50 * l) / 17719.0)) + Int(floor(Double(l) / 5670.0)) * Int(floor(Double(43 * l) / 15238.0))
    l = l - Int(floor(Double(30 - j) / 15.0)) * Int(floor(Double(17719 * j) / 50.0)) - Int(floor(Double(j) / 16.0)) * Int(floor(Double(15238 * j) / 43.0)) + 29
    let hm = Int(floor(Double(24 * l) / 709.0)), hd = l - Int(floor(Double(709 * hm) / 24.0)), hy = 30 * n + j - 30
    let idx = min(max(hm - 1, 0), 11)
    return ("\(hd) \(ar[idx]) \(hy) هـ", "\(hd) \(en[idx]) \(hy) AH")
  }
}
