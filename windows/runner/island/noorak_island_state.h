#ifndef RUNNER_ISLAND_NOORAK_ISLAND_STATE_H_
#define RUNNER_ISLAND_NOORAK_ISLAND_STATE_H_

#include <d2d1.h>

#include <map>
#include <string>
#include <vector>

namespace noorak {

enum class IslandMode { kAlwaysCompact, kAlertsOnly, kOff };
enum class IslandPosition { kTopCenter, kTopRight, kTopLeft };
enum class IslandVisualState {
  kHidden,
  kMiniOrb,
  kCompact,
  kHoverPeek,
  kAlert,
};

struct IslandButtonHitbox {
  D2D1_RECT_F rect;
  std::string action_id;
  std::wstring label;
  bool is_primary = false;
  bool is_danger = false;
  bool is_icon_only = false;
  // Icon glyph for icon-only buttons: 0 = Rub el-Hizb, 1 = chevron left, 2 = chevron right.
  int icon_kind = 0;
  bool is_disabled = false;
};

enum IslandIconKind { kIconRub = 0, kIconChevronLeft = 1, kIconChevronRight = 2 };

struct IslandModel {
  IslandMode mode = IslandMode::kAlwaysCompact;
  IslandPosition position = IslandPosition::kTopCenter;
  bool hide_in_fullscreen = true;
  bool is_dark = true;
  bool is_rtl = true;
  bool is_minimized = false;

  // Compact & Hover Peek content (Prayer fallback + continuous Azkar HUD)
  std::wstring prayer_name = L"\u0646\u064f\u0648\u0631\u064e\u0643";
  std::wstring countdown = L"--:--";
  std::wstring time_text = L"";
  float progress = 0.0f;
  std::wstring open_app_label = L"\u0641\u062a\u062d \u0646\u064f\u0648\u0631\u064e\u0643";
  std::wstring salawat_label = L"+1 \ufdfa";

  // Continuous incomplete Azkar HUD
  bool azkar_active = false;
  std::wstring azkar_header;
  std::wstring azkar_text;
  std::wstring compact_azkar_snippet;
  std::wstring azkar_action_label;
  float azkar_progress = 0.0f;

  // Current page of long wrapped body text (Azkar / Hadith / Daily Wird).
  int body_page = 0;

  // Active Alert / Spotlight (Adhan, Pre-Adhan, Salawat, Hadith, Daily Wird)
  bool alert_active = false;
  std::string alert_type;
  std::wstring alert_title;
  std::wstring alert_subtitle;
  std::string primary_action;
  std::wstring primary_label;
  std::string secondary_action;
  std::wstring secondary_label;
  std::map<std::string, std::string> meta;
};

inline std::wstring Utf8ToWide(const std::string& utf8) {
  if (utf8.empty()) return L"";
  int len = ::MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(),
                                  static_cast<int>(utf8.size()), nullptr, 0);
  if (len <= 0) return L"";
  std::wstring out(static_cast<size_t>(len), L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, utf8.c_str(),
                        static_cast<int>(utf8.size()), &out[0], len);
  return out;
}

}  // namespace noorak

#endif  // RUNNER_ISLAND_NOORAK_ISLAND_STATE_H_
