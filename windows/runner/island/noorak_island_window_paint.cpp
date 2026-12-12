#include "noorak_island_window.h"

#include <shellapi.h>
#include <windowsx.h>
#include <wtsapi32.h>

#include <algorithm>
#include <cmath>

namespace noorak {

void NoorakIslandWindow::CheckFullscreenOcclusion() {
  if (session_locked_ || system_suspended_) return;
  if (model_.idle_dim_enabled && !mouse_inside_ && !model_.alert_active &&
      !model_.audio_playing && cur_alpha_ > 169.0f &&
      (target_state_ == IslandVisualState::kCompact ||
       target_state_ == IslandVisualState::kMiniOrb) &&
      (::GetTickCount64() - last_active_tick_) > 45000ULL) {
    EnsureAnimTimer();
  }
  if (!model_.hide_in_fullscreen) {
    if (occluded_by_fullscreen_) {
      occluded_by_fullscreen_ = false;
      RefreshTargetState();
    }
    return;
  }
  QUERY_USER_NOTIFICATION_STATE state = QUNS_ACCEPTS_NOTIFICATIONS;
  bool hidden = false;
  if (SUCCEEDED(::SHQueryUserNotificationState(&state))) {
    hidden = (state == QUNS_BUSY || state == QUNS_RUNNING_D3D_FULL_SCREEN ||
              state == QUNS_PRESENTATION_MODE);
  }
  if (hidden != occluded_by_fullscreen_) {
    occluded_by_fullscreen_ = hidden;
    RefreshTargetState();
  }
}

float NoorakIslandWindow::EffectiveXRatio() const {
  if (model_.custom_x_ratio >= 0.0f && model_.custom_x_ratio <= 1.0f) {
    return model_.custom_x_ratio;
  }
  if (model_.position == IslandPosition::kTopRight) return 1.0f;
  if (model_.position == IslandPosition::kTopLeft) return 0.0f;
  return 0.5f;
}

void NoorakIslandWindow::PaintLayered() {
  if (!hwnd_ || target_state_ == IslandVisualState::kHidden || IsPowerOrSessionFrozen()) return;
  if (!metrics_valid_) RefreshSystemMetrics();
  const float dpi = cached_dpi_scale_;
  const int px_w = (std::max)(48, static_cast<int>(std::round(cur_w_ * dpi)));
  const int px_h = (std::max)(40, static_cast<int>(std::round(cur_h_ * dpi)));
  EnsurePixelBuffer(px_w, px_h);
  if (!mem_dc_) return;

  renderer_.Render(mem_dc_, px_w, px_h, dpi, anim_phase_, target_state_, model_,
                   hovered_button_, &buttons_);

  const RECT& work = cached_work_area_;
  const int margin = static_cast<int>(std::round(8.0f * dpi));
  const int span = (std::max)(0, static_cast<int>(work.right - work.left) - px_w - margin * 2);
  const int pos_x = work.left + margin + static_cast<int>(std::round(span * EffectiveXRatio()));
  const int pos_y = work.top + static_cast<int>(std::round(4.0f * dpi));

  POINT dst_pt = {pos_x, pos_y}, src_pt = {0, 0};
  SIZE wnd_sz = {px_w, px_h};
  BLENDFUNCTION bf = {AC_SRC_OVER, 0,
                      static_cast<BYTE>((std::max)(80, (std::min)(255, static_cast<int>(std::round(cur_alpha_))))),
                      AC_SRC_ALPHA};
  ::UpdateLayeredWindow(hwnd_, nullptr, &dst_pt, &wnd_sz, mem_dc_, &src_pt, 0, &bf, ULW_ALPHA);
}

void NoorakIslandWindow::EnsurePixelBuffer(int width, int height) {
  if (mem_dc_ && width <= buf_cap_w_ && height <= buf_cap_h_) return;
  ReleasePixelBuffer();
  const int cap_w = (std::max)(width, static_cast<int>(std::ceil(504.0f * cached_dpi_scale_)));
  const int cap_h = (std::max)(height, static_cast<int>(std::ceil(240.0f * cached_dpi_scale_)));
  HDC screen_dc = ::GetDC(nullptr);
  mem_dc_ = ::CreateCompatibleDC(screen_dc);
  BITMAPINFO bmi = {};
  bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
  bmi.bmiHeader.biWidth = cap_w;
  bmi.bmiHeader.biHeight = -cap_h;
  bmi.bmiHeader.biPlanes = 1;
  bmi.bmiHeader.biBitCount = 32;
  bmi.bmiHeader.biCompression = BI_RGB;
  void* bits = nullptr;
  dib_bitmap_ = ::CreateDIBSection(screen_dc, &bmi, DIB_RGB_COLORS, &bits, nullptr, 0);
  ::ReleaseDC(nullptr, screen_dc);
  if (dib_bitmap_) {
    old_bitmap_ = static_cast<HBITMAP>(::SelectObject(mem_dc_, dib_bitmap_));
    buf_cap_w_ = cap_w;
    buf_cap_h_ = cap_h;
  }
}

void NoorakIslandWindow::ReleasePixelBuffer() {
  if (mem_dc_) {
    if (old_bitmap_) ::SelectObject(mem_dc_, old_bitmap_);
    ::DeleteDC(mem_dc_);
    mem_dc_ = nullptr;
  }
  if (dib_bitmap_) {
    ::DeleteObject(dib_bitmap_);
    dib_bitmap_ = nullptr;
  }
  old_bitmap_ = nullptr;
  buf_cap_w_ = 0;
  buf_cap_h_ = 0;
}

int NoorakIslandWindow::HitTestButton(int x, int y) const {
  const float dx = static_cast<float>(x) / cached_dpi_scale_;
  const float dy = static_cast<float>(y) / cached_dpi_scale_;
  for (size_t i = 0; i < buttons_.size(); ++i) {
    const auto& r = buttons_[i].rect;
    if (dx >= r.left && dx <= r.right && dy >= r.top && dy <= r.bottom) {
      return static_cast<int>(i);
    }
  }
  return -1;
}

void NoorakIslandWindow::HandleButtonAction(const std::string& action, bool is_disabled) {
  if (is_disabled) return;
  if (action == "stream_prev" || action == "stream_next") {
    const int cur = model_.EffectiveStreamCard();
    model_.active_stream_card = (cur + (action == "stream_next" ? 1 : 3)) % 4;
    model_.user_picked_stream = true;
    model_.body_page = 0;
    PaintLayered();
    return;
  }
  if (action == "toggle_expand_island") {
    const bool open_now = ShouldShowExpandedDeck();
    model_.is_expanded = !open_now;
    model_.user_folded_session = open_now;
    hovered_button_ = -1;
    RefreshTargetState();
    PaintLayered();
    if (on_action_) {
      on_action_(action, {{"expanded", model_.is_expanded ? "true" : "false"}});
    }
    return;
  }
  if (action == "page_prev" || action == "page_next") {
    const int count = renderer_.last_page_count();
    model_.body_page = (std::max)(0, (std::min)(model_.body_page + (action == "page_next" ? 1 : -1), count - 1));
    if (model_.alert_active && auto_dismiss_ms_ > 0) {
      ::SetTimer(hwnd_, kTimerAutoDismiss, static_cast<UINT>(auto_dismiss_ms_), nullptr);
    }
    PaintLayered();
    return;
  }
  if (action == "toggle_mini_island") {
    model_.is_minimized = !model_.is_minimized;
    hovered_button_ = -1;
    RefreshTargetState();
    PaintLayered();
    if (on_action_) on_action_(action, {{"minimized", model_.is_minimized ? "true" : "false"}});
    return;
  }
  if (action == "prayer_grace_done" && on_action_) {
    on_action_(action, {{"dateKey", model_.grace_date_key}, {"prayerKey", model_.grace_prayer_key}});
    return;
  }
  if (on_action_) on_action_(action, model_.meta);
}

}  // namespace noorak
