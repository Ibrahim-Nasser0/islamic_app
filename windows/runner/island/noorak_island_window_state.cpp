#include "noorak_island_window.h"

#include <shellapi.h>
#include <windowsx.h>
#include <wtsapi32.h>

#include <algorithm>
#include <cmath>

namespace noorak {

void NoorakIslandWindow::SyncHotkeys() {
  if (!hwnd_) return;
  if (model_.hotkeys_enabled && !hotkeys_registered_) {
    ::RegisterHotKey(hwnd_, kHotkeyToggleMini, MOD_CONTROL | MOD_ALT, 'N');
    ::RegisterHotKey(hwnd_, kHotkeyQuickTasbeeh, MOD_CONTROL | MOD_ALT, 'S');
    hotkeys_registered_ = true;
  } else if (!model_.hotkeys_enabled && hotkeys_registered_) {
    ::UnregisterHotKey(hwnd_, kHotkeyToggleMini);
    ::UnregisterHotKey(hwnd_, kHotkeyQuickTasbeeh);
    hotkeys_registered_ = false;
  }
}

void NoorakIslandWindow::Configure(IslandMode mode, IslandPosition position,
                                   float custom_x_ratio, bool hide_in_fullscreen,
                                   bool idle_dim_enabled, bool hotkeys_enabled,
                                   bool is_dark, bool is_rtl, bool is_minimized,
                                   bool is_expanded, bool auto_open_azkar) {
  if (model_.mode != mode) model_.user_folded_session = false;
  model_.mode = mode;
  model_.position = position;
  model_.custom_x_ratio = custom_x_ratio;
  model_.hide_in_fullscreen = hide_in_fullscreen;
  model_.idle_dim_enabled = idle_dim_enabled;
  model_.hotkeys_enabled = hotkeys_enabled;
  model_.is_dark = is_dark;
  model_.is_rtl = is_rtl;
  model_.is_minimized = is_minimized;
  model_.is_expanded = is_expanded;
  model_.auto_open_azkar = auto_open_azkar;
  last_active_tick_ = ::GetTickCount64();
  SyncHotkeys();
  RefreshTargetState();
  PaintLayered();
}

void NoorakIslandWindow::ApplyCompactState(const IslandModel& patch) {
  if (!model_.azkar_active && patch.azkar_active) model_.user_folded_session = false;
  const bool text_changed = (model_.azkar_text != patch.azkar_text ||
                             model_.wird_text != patch.wird_text ||
                             model_.hadith_text != patch.hadith_text);
  model_.prayer_name = patch.prayer_name;
  model_.time_text = patch.time_text;
  model_.progress = patch.progress;
  model_.prev_prayer_epoch_ms = patch.prev_prayer_epoch_ms;
  model_.next_prayer_epoch_ms = patch.next_prayer_epoch_ms;
  if (patch.next_prayer_epoch_ms <= 0) model_.countdown = patch.countdown;
  model_.open_app_label = patch.open_app_label;
  model_.salawat_label = patch.salawat_label;
  model_.pre_adhan_active = patch.pre_adhan_active;
  model_.pre_adhan_label = patch.pre_adhan_label;
  model_.prayer_grace_active = patch.prayer_grace_active;
  model_.prayer_grace_title = patch.prayer_grace_title;
  model_.prayer_grace_action_label = patch.prayer_grace_action_label;
  model_.grace_date_key = patch.grace_date_key;
  model_.grace_prayer_key = patch.grace_prayer_key;
  model_.focus_active = patch.focus_active;
  model_.focus_label = patch.focus_label;
  model_.focus_progress = patch.focus_progress;
  model_.focus_btn_label = patch.focus_btn_label;
  model_.dnd_active = patch.dnd_active;
  model_.dnd_label = patch.dnd_label;
  model_.seasonal_banner = patch.seasonal_banner;
  model_.tasbeeh_formula = patch.tasbeeh_formula;
  model_.tasbeeh_count_text = patch.tasbeeh_count_text;
  model_.tasbeeh_progress = patch.tasbeeh_progress;
  model_.tasbeeh_action_label = patch.tasbeeh_action_label;
  model_.azkar_active = patch.azkar_active;
  model_.azkar_header = patch.azkar_header;
  model_.azkar_text = patch.azkar_text;
  model_.compact_azkar_snippet = patch.compact_azkar_snippet;
  model_.azkar_action_label = patch.azkar_action_label;
  model_.azkar_skip_label = patch.azkar_skip_label;
  model_.azkar_progress = patch.azkar_progress;
  model_.wird_title = patch.wird_title;
  model_.wird_text = patch.wird_text;
  model_.wird_done = patch.wird_done;
  model_.wird_action_label = patch.wird_action_label;
  model_.hadith_title = patch.hadith_title;
  model_.hadith_text = patch.hadith_text;
  model_.hadith_action_label = patch.hadith_action_label;
  model_.prefer_hadith_in_stream = patch.prefer_hadith_in_stream;
  model_.audio_playing = patch.audio_playing;
  model_.audio_title = patch.audio_title;
  if (text_changed && !model_.alert_active) model_.body_page = 0;
  RefreshTargetState();
  PaintLayered();
}

void NoorakIslandWindow::ShowAlert(
    const std::string& alert_type, const std::wstring& title,
    const std::wstring& subtitle, const std::string& primary_action,
    const std::wstring& primary_label, const std::string& secondary_action,
    const std::wstring& secondary_label, int auto_dismiss_ms,
    const std::map<std::string, std::string>& meta) {
  if (model_.mode == IslandMode::kOff) return;
  model_.alert_active = true;
  model_.alert_type = alert_type;
  model_.alert_title = title;
  model_.alert_subtitle = subtitle;
  model_.primary_action = primary_action;
  model_.primary_label = primary_label;
  model_.secondary_action = secondary_action;
  model_.secondary_label = secondary_label;
  model_.meta = meta;
  model_.body_page = 0;
  auto_dismiss_ms_ = auto_dismiss_ms;
  last_active_tick_ = ::GetTickCount64();
  if (hwnd_) {
    ::KillTimer(hwnd_, kTimerAutoDismiss);
    if (auto_dismiss_ms > 0) {
      ::SetTimer(hwnd_, kTimerAutoDismiss, static_cast<UINT>(auto_dismiss_ms), nullptr);
    }
  }
  RefreshTargetState();
  PaintLayered();
}

void NoorakIslandWindow::DismissAlert() {
  model_.alert_active = false;
  model_.body_page = 0;
  if (hwnd_) ::KillTimer(hwnd_, kTimerAutoDismiss);
  RefreshTargetState();
  PaintLayered();
}

void NoorakIslandWindow::Hide() {
  model_.alert_active = false;
  StopClockTimer();
  StopAnimTimer();
  if (hwnd_) ::ShowWindow(hwnd_, SW_HIDE);
}

void NoorakIslandWindow::TickAnimation() {
  if (!hwnd_ || target_state_ == IslandVisualState::kHidden || IsPowerOrSessionFrozen()) {
    StopAnimTimer();
    return;
  }
  bool dirty = model_.UpdateLiveClock(IslandModel::NowEpochMs());
  const float dw = tgt_w_ - cur_w_, dh = tgt_h_ - cur_h_;
  if (std::fabs(dw) > 0.35f || std::fabs(dh) > 0.35f) {
    cur_w_ += dw * 0.25f;
    cur_h_ += dh * 0.25f;
    dirty = true;
  } else if (cur_w_ != tgt_w_ || cur_h_ != tgt_h_) {
    cur_w_ = tgt_w_;
    cur_h_ = tgt_h_;
    dirty = true;
  }
  const bool eq_active =
      model_.audio_playing || (target_state_ == IslandVisualState::kAlert && model_.alert_type == "adhan");
  if (eq_active) {
    anim_phase_ += 0.06f;
    dirty = true;
  }
  const bool can_dim = model_.idle_dim_enabled && !mouse_inside_ &&
                       !model_.alert_active && !model_.audio_playing &&
                       (target_state_ == IslandVisualState::kCompact ||
                        target_state_ == IslandVisualState::kMiniOrb);
  const float target_alpha =
      (can_dim && ((::GetTickCount64() - last_active_tick_) > 45000ULL)) ? 168.0f : 255.0f;
  if (std::fabs(target_alpha - cur_alpha_) > 0.6f) {
    cur_alpha_ += (target_alpha - cur_alpha_) * 0.14f;
    dirty = true;
  } else if (cur_alpha_ != target_alpha) {
    cur_alpha_ = target_alpha;
    dirty = true;
  }
  if (dirty) PaintLayered();
  if (!eq_active && std::fabs(tgt_w_ - cur_w_) <= 0.35f &&
      std::fabs(tgt_h_ - cur_h_) <= 0.35f && std::fabs(target_alpha - cur_alpha_) <= 0.6f) {
    StopAnimTimer();
  }
}

}  // namespace noorak
