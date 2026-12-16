#ifndef RUNNER_ISLAND_NOORAK_ISLAND_CHANNEL_CODEC_H_
#define RUNNER_ISLAND_NOORAK_ISLAND_CHANNEL_CODEC_H_

#include <flutter/encodable_value.h>

#include <cstdint>
#include <string>
#include <variant>

#include "noorak_island_state.h"

namespace noorak {

inline std::string GetStringArg(const flutter::EncodableMap& map,
                                const char* key,
                                const std::string& fallback = "") {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end() && std::holds_alternative<std::string>(it->second)) {
    return std::get<std::string>(it->second);
  }
  return fallback;
}

inline bool GetBoolArg(const flutter::EncodableMap& map, const char* key,
                       bool fallback = false) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end() && std::holds_alternative<bool>(it->second)) {
    return std::get<bool>(it->second);
  }
  return fallback;
}

inline double GetDoubleArg(const flutter::EncodableMap& map, const char* key,
                           double fallback = 0.0) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it == map.end()) return fallback;
  if (std::holds_alternative<double>(it->second)) {
    return std::get<double>(it->second);
  }
  if (std::holds_alternative<int32_t>(it->second)) {
    return static_cast<double>(std::get<int32_t>(it->second));
  }
  if (std::holds_alternative<int64_t>(it->second)) {
    return static_cast<double>(std::get<int64_t>(it->second));
  }
  return fallback;
}

inline int64_t GetInt64Arg(const flutter::EncodableMap& map, const char* key,
                           int64_t fallback = 0) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it == map.end()) return fallback;
  if (std::holds_alternative<int64_t>(it->second)) {
    return std::get<int64_t>(it->second);
  }
  if (std::holds_alternative<int32_t>(it->second)) {
    return static_cast<int64_t>(std::get<int32_t>(it->second));
  }
  return fallback;
}

inline int GetIntArg(const flutter::EncodableMap& map, const char* key,
                     int fallback = 0) {
  return static_cast<int>(GetInt64Arg(map, key, fallback));
}

inline IslandModel DecodeCompactPatch(const flutter::EncodableMap& args) {
  IslandModel p;
  p.prayer_name = Utf8ToWide(GetStringArg(args, "prayerName"));
  p.countdown = Utf8ToWide(GetStringArg(args, "countdown"));
  p.time_text = Utf8ToWide(GetStringArg(args, "timeText"));
  p.progress = static_cast<float>(GetDoubleArg(args, "progress", 0.0));
  p.prev_prayer_epoch_ms = GetInt64Arg(args, "prevPrayerEpochMs", 0);
  p.next_prayer_epoch_ms = GetInt64Arg(args, "nextPrayerEpochMs", 0);
  p.open_app_label = Utf8ToWide(GetStringArg(args, "openAppLabel"));
  p.salawat_label = Utf8ToWide(GetStringArg(args, "salawatLabel"));
  p.pre_adhan_active = GetBoolArg(args, "preAdhanActive", false);
  p.pre_adhan_label = Utf8ToWide(GetStringArg(args, "preAdhanLabel"));
  p.prayer_grace_active = GetBoolArg(args, "prayerGraceActive", false);
  p.prayer_grace_title = Utf8ToWide(GetStringArg(args, "prayerGraceTitle"));
  p.prayer_grace_action_label =
      Utf8ToWide(GetStringArg(args, "prayerGraceActionLabel"));
  p.grace_date_key = GetStringArg(args, "graceDateKey");
  p.grace_prayer_key = GetStringArg(args, "gracePrayerKey");
  p.focus_active = GetBoolArg(args, "focusActive", false);
  p.focus_label = Utf8ToWide(GetStringArg(args, "focusLabel"));
  p.focus_progress = static_cast<float>(GetDoubleArg(args, "focusProgress", 0.0));
  p.focus_btn_label = Utf8ToWide(GetStringArg(args, "focusBtnLabel"));
  p.dnd_active = GetBoolArg(args, "dndActive", false);
  p.dnd_label = Utf8ToWide(GetStringArg(args, "dndLabel"));
  p.seasonal_banner = Utf8ToWide(GetStringArg(args, "seasonalBanner"));
  p.tasbeeh_formula = Utf8ToWide(GetStringArg(args, "tasbeehFormula"));
  p.tasbeeh_count_text = Utf8ToWide(GetStringArg(args, "tasbeehCountText"));
  p.tasbeeh_progress = static_cast<float>(GetDoubleArg(args, "tasbeehProgress", 0.0));
  p.tasbeeh_action_label = Utf8ToWide(GetStringArg(args, "tasbeehActionLabel"));
  p.azkar_active = GetBoolArg(args, "azkarActive", false);
  p.azkar_header = Utf8ToWide(GetStringArg(args, "azkarHeader"));
  p.azkar_text = Utf8ToWide(GetStringArg(args, "azkarText"));
  p.compact_azkar_snippet = Utf8ToWide(GetStringArg(args, "compactAzkarSnippet"));
  p.azkar_action_label = Utf8ToWide(GetStringArg(args, "azkarActionLabel"));
  p.azkar_skip_label = Utf8ToWide(GetStringArg(args, "azkarSkipLabel"));
  p.azkar_progress = static_cast<float>(GetDoubleArg(args, "azkarProgress", 0.0));
  p.wird_title = Utf8ToWide(GetStringArg(args, "wirdTitle"));
  p.wird_text = Utf8ToWide(GetStringArg(args, "wirdText"));
  p.wird_done = GetBoolArg(args, "wirdDone", false);
  p.wird_action_label = Utf8ToWide(GetStringArg(args, "wirdActionLabel"));
  p.hadith_title = Utf8ToWide(GetStringArg(args, "hadithTitle"));
  p.hadith_text = Utf8ToWide(GetStringArg(args, "hadithText"));
  p.hadith_action_label = Utf8ToWide(GetStringArg(args, "hadithActionLabel"));
  p.prefer_hadith_in_stream = GetBoolArg(args, "preferHadithInStream", false);
  p.audio_playing = GetBoolArg(args, "audioPlaying", false);
  p.audio_title = Utf8ToWide(GetStringArg(args, "audioTitle"));
  return p;
}

}  // namespace noorak

#endif  // RUNNER_ISLAND_NOORAK_ISLAND_CHANNEL_CODEC_H_
