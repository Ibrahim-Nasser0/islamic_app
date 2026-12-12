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

enum IslandIconKind { kIconRub = 0, kIconChevronLeft = 1, kIconChevronRight = 2 };

struct IslandButtonHitbox {
  D2D1_RECT_F rect;
  std::string action_id;
  std::wstring label;
  bool is_primary = false;
  bool is_danger = false;
  bool is_icon_only = false;
  int icon_kind = 0;
  bool is_disabled = false;
  bool is_tab_pill = false;
  bool is_active_tab = false;
};

struct IslandModel {
  IslandMode mode = IslandMode::kAlwaysCompact;
  IslandPosition position = IslandPosition::kTopCenter;
  float custom_x_ratio = -1.0f;
  bool hide_in_fullscreen = true;
  bool idle_dim_enabled = true;
  bool hotkeys_enabled = true;
  bool is_dark = true;
  bool is_rtl = true;
  bool is_minimized = false;

  // Hover Peek switcher state (0=Prayer/Focus, 1=Tasbeeh, 2=Azkar, 3=Wird)
  int active_peek_tab = 0;
  bool user_picked_tab = false;

  // Compact & Tab 0 (Prayer / Live Activity / Focus / Grace / Seasonal)
  std::wstring prayer_name = L"\u0646\u064f\u0648\u0631\u064e\u0643";
  std::wstring countdown = L"--:--";
  std::wstring time_text = L"";
  float progress = 0.0f;
  std::wstring open_app_label = L"\u0641\u062a\u062d \u0646\u064f\u0648\u0631\u064e\u0643";
  std::wstring salawat_label = L"+1 \ufdfa";

  bool pre_adhan_active = false;
  std::wstring pre_adhan_label;
  bool prayer_grace_active = false;
  std::wstring prayer_grace_title;
  std::wstring prayer_grace_action_label;
  std::string grace_date_key;
  std::string grace_prayer_key;

  bool focus_active = false;
  std::wstring focus_label;
  float focus_progress = 0.0f;
  std::wstring focus_btn_label;
  bool dnd_active = false;
  std::wstring dnd_label;
  std::wstring seasonal_banner;

  // Tab 1 (Mini Tasbeeh Clicker)
  std::wstring tasbeeh_formula;
  std::wstring tasbeeh_count_text = L"0 / 33";
  float tasbeeh_progress = 0.0f;
  std::wstring tasbeeh_action_label = L"+1";

  // Tab 2 (Continuous Incomplete Timed Azkar)
  bool azkar_active = false;
  std::wstring azkar_header;
  std::wstring azkar_text;
  std::wstring compact_azkar_snippet;
  std::wstring azkar_action_label;
  std::wstring azkar_skip_label;
  float azkar_progress = 0.0f;

  // Tab 3 (Daily Quran Wird Reader)
  std::wstring wird_title;
  std::wstring wird_text;
  bool wird_done = false;
  std::wstring wird_action_label;

  // Companion Audio Equalizer
  bool audio_playing = false;
  std::wstring audio_title;

  int body_page = 0;

  // Active Alert / Spotlight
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
