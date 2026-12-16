#ifndef RUNNER_ISLAND_NOORAK_ISLAND_STATE_H_
#define RUNNER_ISLAND_NOORAK_ISLAND_STATE_H_

#include <d2d1.h>

#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <map>
#include <string>
#include <vector>

namespace noorak {

enum class IslandMode { kAlwaysOpen, kAlwaysCompact, kAlertsOnly, kOff };
enum class IslandPosition { kTopCenter, kTopRight, kTopLeft };
enum class IslandVisualState {
  kHidden,
  kMiniOrb,
  kCompact,
  kExpandedDeck,
  kAlert,
};

enum IslandIconKind {
  kIconRub = 0,
  kIconChevronLeft = 1,
  kIconChevronRight = 2,
  kIconChevronUp = 3,
  kIconChevronDown = 4,
};

struct IslandButtonHitbox {
  D2D1_RECT_F rect;
  std::string action_id;
  std::wstring label;
  bool is_primary = false;
  bool is_danger = false;
  bool is_icon_only = false;
  int icon_kind = 0;
  bool is_disabled = false;
};

struct IslandModel {
  IslandMode mode = IslandMode::kAlwaysOpen;
  IslandPosition position = IslandPosition::kTopCenter;
  float custom_x_ratio = -1.0f;
  bool hide_in_fullscreen = true;
  bool idle_dim_enabled = true;
  bool hotkeys_enabled = true;
  bool is_dark = true;
  bool is_rtl = true;
  bool is_minimized = false;
  bool is_expanded = true;
  bool auto_open_azkar = true;
  bool user_folded_session = false;

  // Tabless Contextual Stream (0=Azkar, 1=Wird, 2=Hadith, 3=Tasbeeh)
  int active_stream_card = 0;
  bool user_picked_stream = false;

  // Persistent Prayer Crown & Autonomous 1Hz Clock
  std::wstring prayer_name = L"\u0646\u064f\u0648\u0631\u064e\u0643";
  std::wstring countdown = L"--:--:--";
  std::wstring time_text = L"";
  float progress = 0.0f;
  int64_t prev_prayer_epoch_ms = 0;
  int64_t next_prayer_epoch_ms = 0;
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

  // Stream Card 0: Timed Azkar
  bool azkar_active = false;
  std::wstring azkar_header;
  std::wstring azkar_text;
  std::wstring compact_azkar_snippet;
  std::wstring azkar_action_label;
  std::wstring azkar_skip_label;
  float azkar_progress = 0.0f;

  // Stream Card 1: Daily Quran Wird
  std::wstring wird_title;
  std::wstring wird_text;
  bool wird_done = false;
  std::wstring wird_action_label;

  // Stream Card 2: Daily Prophetic Hadith
  std::wstring hadith_title;
  std::wstring hadith_text;
  std::wstring hadith_action_label;
  bool prefer_hadith_in_stream = false;

  // Stream Card 3: Quick Tasbeeh
  std::wstring tasbeeh_formula;
  std::wstring tasbeeh_count_text = L"0 / 33";
  float tasbeeh_progress = 0.0f;
  std::wstring tasbeeh_action_label = L"+1";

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

  static int64_t NowEpochMs() {
    using namespace std::chrono;
    return duration_cast<milliseconds>(system_clock::now().time_since_epoch()).count();
  }

  /// Updates HH:MM:SS countdown, progress, and 10m Pre-Adhan flag in-place without IPC.
  bool UpdateLiveClock(int64_t now_ms) {
    if (next_prayer_epoch_ms <= 0) return false;
    const int64_t rem_ms = (std::max)(int64_t{0}, next_prayer_epoch_ms - now_ms);
    const int64_t rem_sec = rem_ms / 1000;
    wchar_t buf[16] = {};
    std::swprintf(buf, 16, L"%02lld:%02lld:%02lld", rem_sec / 3600,
                  (rem_sec % 3600) / 60, rem_sec % 60);
    const bool changed = (countdown != buf);
    countdown.assign(buf);
    if (next_prayer_epoch_ms > prev_prayer_epoch_ms && prev_prayer_epoch_ms > 0) {
      const double span = static_cast<double>(next_prayer_epoch_ms - prev_prayer_epoch_ms);
      const double done = static_cast<double>(now_ms - prev_prayer_epoch_ms);
      progress = static_cast<float>((std::max)(0.0, (std::min)(1.0, done / span)));
    }
    pre_adhan_active = (rem_ms > 0 && rem_ms <= 10 * 60 * 1000LL);
    return changed;
  }

  int EffectiveStreamCard() const {
    if (user_picked_stream) return (std::max)(0, (std::min)(3, active_stream_card));
    if (azkar_active && !azkar_text.empty()) return 0;
    if (prefer_hadith_in_stream && !hadith_text.empty()) return 2;
    if (!wird_text.empty()) return 1;
    if (!hadith_text.empty()) return 2;
    return 3;
  }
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
