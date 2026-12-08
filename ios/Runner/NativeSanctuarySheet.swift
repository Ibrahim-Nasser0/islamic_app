import SwiftUI
import UIKit

struct NativeSanctuarySheet: View {
  let mode: String
  let payload: [String: Any]
  let onStopAudio: () -> Void
  let onRecordDhikrUpdate: (String, String, Int) -> Void
  let onOpenRoute: (String, [String: Any]?) -> Void
  let onDismiss: () -> Void

  @State private var isPlaying = true
  @State private var index = 0
  @State private var remaining = 3

  var body: some View {
    let isArabic = (payload["languageCode"] as? String ?? "ar") == "ar"
    ZStack {
      LinearGradient(
        colors: [Color(red: 0.03, green: 0.08, blue: 0.10), Color(red: 0.08, green: 0.23, blue: 0.29)],
        startPoint: .top,
        endPoint: .bottom
      ).ignoresSafeArea()

      VStack(spacing: 18) {
        if mode == "azkar" {
          azkarContent(isArabic: isArabic)
        } else {
          adhanContent(isArabic: isArabic)
        }
      }
      .padding(22)
    }
  }

  @ViewBuilder
  private func adhanContent(isArabic: Bool) -> some View {
    let titleAr = payload["titleAr"] as? String ?? "الفجر"
    let titleEn = payload["titleEn"] as? String ?? "Fajr"
    let muezzinAr = payload["muezzinNameAr"] as? String ?? "أذان الحرم المكي"
    let muezzinEn = payload["muezzinNameEn"] as? String ?? "Makkah Sanctuary"

    Text(isArabic ? "الآن موعد صلاة \(titleAr)" : "\(titleEn) Prayer Time")
      .font(.headline).foregroundColor(.white)
      .padding(.horizontal, 16).padding(.vertical, 8)
      .background(Color.white.opacity(0.1)).cornerRadius(20)

    Spacer()
    Text(isArabic ? "صلاة \(titleAr)" : "\(titleEn) Prayer")
      .font(.system(size: 34, weight: .bold, design: .serif)).foregroundColor(.white)
    Text(isArabic ? muezzinAr : muezzinEn)
      .font(.subheadline).foregroundColor(Color(red: 0.88, green: 0.72, blue: 0.40))

    Text("اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ القَائِمَةِ، آتِ مُحَمَّدًا الوَسِيلَةَ وَالفَضِيلَةَ، وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ")
      .font(.system(size: 18, design: .serif)).foregroundColor(.white)
      .multilineTextAlignment(.center).padding(18)
      .background(Color.white.opacity(0.08)).cornerRadius(20)
    Spacer()

    Button(action: {
      if isPlaying {
        isPlaying = false
        onStopAudio()
      } else {
        onDismiss()
      }
    }) {
      Text(isPlaying ? (isArabic ? "إيقاف الأذان" : "Stop Adhan") : (isArabic ? "تم • إغلاق" : "Done"))
        .font(.headline).foregroundColor(.white)
        .frame(maxWidth: .infinity).frame(height: 54)
        .background(isPlaying ? Color(red: 0.72, green: 0.11, blue: 0.11) : Color(red: 0.11, green: 0.37, blue: 0.31))
        .cornerRadius(27)
    }

    HStack(spacing: 12) {
      Button(isArabic ? "اتجاه القبلة" : "Qibla") { onOpenRoute("/qibla", nil) }
        .frame(maxWidth: .infinity).frame(height: 46)
        .background(Color.white.opacity(0.12)).foregroundColor(.white).cornerRadius(23)
      Button(isArabic ? "فتح زاد المسلم" : "Open App") { onOpenRoute("/home", nil) }
        .frame(maxWidth: .infinity).frame(height: 46)
        .background(Color.white.opacity(0.12)).foregroundColor(.white).cornerRadius(23)
    }
  }

  @ViewBuilder
  private func azkarContent(isArabic: Bool) -> some View {
    let catId = payload["categoryId"] as? String ?? "morning"
    let items = (payload["items"] as? [[String: Any]]) ?? []
    let safeIndex = min(index, max(items.count - 1, 0))
    let current = items.isEmpty ? nil : items[safeIndex]
    let dhikrId = current?["id"] as? String ?? "m_1"
    let target = current?["targetCount"] as? Int ?? 1
    let text = current?["arabicText"] as? String ?? "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ ، سُبْحَانَ اللَّهِ الْعَظِيمِ"

    Text((isArabic ? "أذكار \(catId == "evening" ? "المساء" : "الصباح")" : "Daily Azkar") + " • \(safeIndex + 1)/\(max(items.count, 1))")
      .font(.headline).foregroundColor(.white)
      .padding(.horizontal, 16).padding(.vertical, 8)
      .background(Color.white.opacity(0.1)).cornerRadius(20)

    Spacer()
    ScrollView {
      Text(text).font(.system(size: 20, design: .serif)).foregroundColor(.white)
        .multilineTextAlignment(.center).padding(20)
    }.background(Color.white.opacity(0.08)).cornerRadius(22)
    Spacer()

    Button(action: {
      let currentRem = remaining > 0 ? remaining - 1 : 0
      remaining = currentRem
      UIImpactFeedbackGenerator(style: .light).impactOccurred()
      onRecordDhikrUpdate(catId, dhikrId, currentRem)
      if currentRem == 0 && safeIndex + 1 < items.count {
        index += 1
        remaining = items[safeIndex + 1]["targetCount"] as? Int ?? 1
      }
    }) {
      VStack {
        Text("\(remaining)").font(.system(size: 30, weight: .bold))
        Text(isArabic ? "تسبيح" : "Tap").font(.caption)
      }
      .foregroundColor(.white)
      .frame(width: 112, height: 112)
      .background(Color(red: 0.11, green: 0.37, blue: 0.31))
      .clipShape(Circle())
      .overlay(Circle().stroke(Color(red: 0.88, green: 0.72, blue: 0.40), lineWidth: 4))
    }
    .onAppear { remaining = target }

    HStack(spacing: 12) {
      Button(isArabic ? "كل الأذكار" : "Full Azkar") { onOpenRoute("/azkar-category", ["categoryId": catId]) }
        .frame(maxWidth: .infinity).frame(height: 46)
        .background(Color(red: 0.11, green: 0.37, blue: 0.31)).foregroundColor(.white).cornerRadius(23)
      Button(isArabic ? "إغلاق" : "Close") { onDismiss() }
        .frame(maxWidth: .infinity).frame(height: 46)
        .background(Color.white.opacity(0.12)).foregroundColor(.white).cornerRadius(23)
    }
  }
}
