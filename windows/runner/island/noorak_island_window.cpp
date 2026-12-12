#include "noorak_island_window.h"

#include <shellapi.h>
#include <windowsx.h>

#include <algorithm>
#include <cmath>

namespace noorak {

namespace {
constexpr wchar_t kIslandWindowClass[] = L"NoorakDynamicIslandClass";
constexpr UINT_PTR kTimerAnim = 1;
constexpr UINT_PTR kTimerAutoDismiss = 2;
constexpr UINT_PTR kTimerFullscreen = 3;
constexpr int kHotkeyToggleMini = 9001;
constexpr int kHotkeyQuickTasbeeh = 9002;
}  // namespace

NoorakIslandWindow::NoorakIslandWindow(IslandActionHandler on_action)
    : on_action_(std::move(on_action)) {}

NoorakIslandWindow::~NoorakIslandWindow() { Destroy(); }

bool NoorakIslandWindow::Create(HINSTANCE instance) {
  instance_ = instance;
  if (!renderer_.Initialize()) return false;

  WNDCLASSEXW wc = {};
  wc.cbSize = sizeof(WNDCLASSEXW);
  wc.lpfnWndProc = WndProc;
  wc.hInstance = instance_;
  wc.hCursor = ::LoadCursor(nullptr, IDC_HAND);
  wc.lpszClassName = kIslandWindowClass;
  ::RegisterClassExW(&wc);

  hwnd_ = ::CreateWindowExW(
      WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE,
      kIslandWindowClass, L"Noorak Island", WS_POPUP, 0, 0, 280, 58, nullptr,
      nullptr, instance_, this);
  if (!hwnd_) return false;

  last_active_tick_ = ::GetTickCount64();
  ::SetTimer(hwnd_, kTimerFullscreen, 1500, nullptr);
  SyncHotkeys();
  RefreshTargetState();
  PaintLayered();
  return true;
}

void NoorakIslandWindow::EnsureAnimTimer() {
  if (!hwnd_ || anim_timer_running_) return;
  ::SetTimer(hwnd_, kTimerAnim, 16, nullptr);
  anim_timer_running_ = true;
}

void NoorakIslandWindow::StopAnimTimer() {
  if (!hwnd_ || !anim_timer_running_) return;
  ::KillTimer(hwnd_, kTimerAnim);
  anim_timer_running_ = false;
}

void NoorakIslandWindow::Destroy() {
  if (hwnd_) {
    if (hotkeys_registered_) {
      ::UnregisterHotKey(hwnd_, kHotkeyToggleMini);
      ::UnregisterHotKey(hwnd_, kHotkeyQuickTasbeeh);
      hotkeys_registered_ = false;
    }
    ::KillTimer(hwnd_, kTimerAnim);
    anim_timer_running_ = false;
    ::KillTimer(hwnd_, kTimerAutoDismiss);
    ::KillTimer(hwnd_, kTimerFullscreen);
    ::DestroyWindow(hwnd_);
    hwnd_ = nullptr;
  }
  ReleasePixelBuffer();
}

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
                                   float custom_x_ratio,
                                   bool hide_in_fullscreen,
                                   bool idle_dim_enabled, bool hotkeys_enabled,
                                   bool is_dark, bool is_rtl,
                                   bool is_minimized) {
  model_.mode = mode;
  model_.position = position;
  model_.custom_x_ratio = custom_x_ratio;
  model_.hide_in_fullscreen = hide_in_fullscreen;
  model_.idle_dim_enabled = idle_dim_enabled;
  model_.hotkeys_enabled = hotkeys_enabled;
  model_.is_dark = is_dark;
  model_.is_rtl = is_rtl;
  model_.is_minimized = is_minimized;
  last_active_tick_ = ::GetTickCount64();
  SyncHotkeys();
  RefreshTargetState();
  PaintLayered();
}

void NoorakIslandWindow::ApplyCompactState(const IslandModel& patch) {
  model_.prayer_name = patch.prayer_name;
  model_.countdown = patch.countdown;
  model_.time_text = patch.time_text;
  model_.progress = patch.progress;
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
  if (model_.azkar_text != patch.azkar_text && model_.active_peek_tab == 2 && !model_.alert_active) {
    model_.body_page = 0;
  }
  model_.azkar_text = patch.azkar_text;
  model_.compact_azkar_snippet = patch.compact_azkar_snippet;
  model_.azkar_action_label = patch.azkar_action_label;
  model_.azkar_skip_label = patch.azkar_skip_label;
  model_.azkar_progress = patch.azkar_progress;
  model_.wird_title = patch.wird_title;
  model_.wird_text = patch.wird_text;
  model_.wird_done = patch.wird_done;
  model_.wird_action_label = patch.wird_action_label;
  model_.audio_playing = patch.audio_playing;
  model_.audio_title = patch.audio_title;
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
  if (hwnd_) ::ShowWindow(hwnd_, SW_HIDE);
}

void NoorakIslandWindow::RefreshTargetState() {
  if (!hwnd_) return;
  if (model_.mode == IslandMode::kOff || occluded_by_fullscreen_) {
    target_state_ = IslandVisualState::kHidden;
    ::ShowWindow(hwnd_, SW_HIDE);
    return;
  }

  if (model_.alert_active && (model_.alert_type == "adhan" || !model_.is_minimized)) {
    target_state_ = IslandVisualState::kAlert;
    bool has_buttons = !model_.primary_action.empty();
    bool is_spiritual = (model_.alert_type == "hadith" || model_.alert_type == "wird");
    tgt_w_ = is_spiritual ? 484.0f : (model_.alert_type == "adhan" ? 436.0f : 420.0f);
    tgt_h_ = is_spiritual ? (has_buttons ? 204.0f : 168.0f) : (has_buttons ? 132.0f : 98.0f);
  } else if (model_.is_minimized) {
    if (model_.mode == IslandMode::kAlertsOnly && !model_.alert_active) {
      target_state_ = IslandVisualState::kHidden;
      ::ShowWindow(hwnd_, SW_HIDE);
      return;
    }
    target_state_ = IslandVisualState::kMiniOrb;
    tgt_w_ = 60.0f;
    tgt_h_ = 60.0f;
  } else if (model_.mode == IslandMode::kAlertsOnly) {
    target_state_ = IslandVisualState::kHidden;
    ::ShowWindow(hwnd_, SW_HIDE);
    return;
  } else if (mouse_inside_) {
    target_state_ = IslandVisualState::kHoverPeek;
    if (!model_.user_picked_tab) {
      if (model_.prayer_grace_active || model_.pre_adhan_active ||
          model_.focus_active || model_.audio_playing) {
        model_.active_peek_tab = 0;
      } else if (model_.azkar_active) {
        model_.active_peek_tab = 2;
      } else {
        model_.active_peek_tab = 0;
      }
    }
    const bool wide_tab = (model_.active_peek_tab == 2 || model_.active_peek_tab == 3);
    tgt_w_ = wide_tab ? 476.0f : 446.0f;
    tgt_h_ = wide_tab ? 208.0f : 178.0f;
  } else {
    target_state_ = IslandVisualState::kCompact;
    const bool rich_compact =
        model_.audio_playing || model_.pre_adhan_active || model_.focus_active ||
        model_.prayer_grace_active || model_.azkar_active ||
        !model_.seasonal_banner.empty() || model_.dnd_active;
    tgt_w_ = rich_compact ? 364.0f : 280.0f;
    tgt_h_ = 58.0f;
  }

  ::ShowWindow(hwnd_, SW_SHOWNOACTIVATE);
  EnsureAnimTimer();
}

void NoorakIslandWindow::TickAnimation() {
  if (!hwnd_ || target_state_ == IslandVisualState::kHidden) {
    StopAnimTimer();
    return;
  }
  bool dirty = false;
  float dw = tgt_w_ - cur_w_;
  float dh = tgt_h_ - cur_h_;
  if (std::fabs(dw) > 0.35f || std::fabs(dh) > 0.35f) {
    cur_w_ += dw * 0.24f;
    cur_h_ += dh * 0.24f;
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
  const bool idle = can_dim && ((::GetTickCount64() - last_active_tick_) > 45000ULL);
  const float target_alpha = idle ? 165.0f : 255.0f;
  if (std::fabs(target_alpha - cur_alpha_) > 0.6f) {
    cur_alpha_ += (target_alpha - cur_alpha_) * 0.14f;
    dirty = true;
  } else if (cur_alpha_ != target_alpha) {
    cur_alpha_ = target_alpha;
    dirty = true;
  }

  if (dirty) PaintLayered();
  const bool still_moving =
      eq_active || std::fabs(tgt_w_ - cur_w_) > 0.35f ||
      std::fabs(tgt_h_ - cur_h_) > 0.35f ||
      std::fabs(target_alpha - cur_alpha_) > 0.6f;
  if (!still_moving) StopAnimTimer();
}

void NoorakIslandWindow::CheckFullscreenOcclusion() {
  if (model_.idle_dim_enabled && !mouse_inside_ && !model_.alert_active &&
      !model_.audio_playing && cur_alpha_ > 166.0f &&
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

float NoorakIslandWindow::EffectiveXRatio(const RECT& work, int px_w, int margin) const {
  if (model_.custom_x_ratio >= 0.0f && model_.custom_x_ratio <= 1.0f) {
    return model_.custom_x_ratio;
  }
  if (model_.position == IslandPosition::kTopRight) return 1.0f;
  if (model_.position == IslandPosition::kTopLeft) return 0.0f;
  return 0.5f;
}

void NoorakIslandWindow::PaintLayered() {
  if (!hwnd_ || target_state_ == IslandVisualState::kHidden) return;
  float dpi = GetDpiScale();
  int px_w = (std::max)(48, static_cast<int>(std::round(cur_w_ * dpi)));
  int px_h = (std::max)(40, static_cast<int>(std::round(cur_h_ * dpi)));
  EnsurePixelBuffer(px_w, px_h);
  if (!mem_dc_) return;

  renderer_.Render(mem_dc_, px_w, px_h, dpi, anim_phase_, target_state_, model_,
                   hovered_button_, &buttons_);

  RECT work = {};
  ::SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
  int margin = static_cast<int>(std::round(8.0f * dpi));
  int span = (std::max)(0, static_cast<int>(work.right - work.left) - px_w - margin * 2);
  float ratio = EffectiveXRatio(work, px_w, margin);
  int pos_x = work.left + margin + static_cast<int>(std::round(span * ratio));
  int pos_y = work.top + static_cast<int>(std::round(4.0f * dpi));

  POINT dst_pt = {pos_x, pos_y};
  SIZE wnd_sz = {px_w, px_h};
  POINT src_pt = {0, 0};
  BLENDFUNCTION bf = {};
  bf.BlendOp = AC_SRC_OVER;
  bf.SourceConstantAlpha = static_cast<BYTE>((std::max)(80, (std::min)(255, static_cast<int>(std::round(cur_alpha_)))));
  bf.AlphaFormat = AC_SRC_ALPHA;

  ::UpdateLayeredWindow(hwnd_, nullptr, &dst_pt, &wnd_sz, mem_dc_, &src_pt, 0,
                        &bf, ULW_ALPHA);
}

void NoorakIslandWindow::EnsurePixelBuffer(int width, int height) {
  if (mem_dc_ && buf_w_ == width && buf_h_ == height) return;
  ReleasePixelBuffer();
  HDC screen_dc = ::GetDC(nullptr);
  mem_dc_ = ::CreateCompatibleDC(screen_dc);
  BITMAPINFO bmi = {};
  bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
  bmi.bmiHeader.biWidth = width;
  bmi.bmiHeader.biHeight = -height;
  bmi.bmiHeader.biPlanes = 1;
  bmi.bmiHeader.biBitCount = 32;
  bmi.bmiHeader.biCompression = BI_RGB;
  void* bits = nullptr;
  dib_bitmap_ = ::CreateDIBSection(screen_dc, &bmi, DIB_RGB_COLORS, &bits, nullptr, 0);
  ::ReleaseDC(nullptr, screen_dc);
  if (dib_bitmap_) {
    old_bitmap_ = static_cast<HBITMAP>(::SelectObject(mem_dc_, dib_bitmap_));
    buf_w_ = width;
    buf_h_ = height;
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
  buf_w_ = 0;
  buf_h_ = 0;
}

float NoorakIslandWindow::GetDpiScale() const {
  if (!hwnd_) return 1.0f;
  HDC dc = ::GetDC(hwnd_);
  int dpi = dc ? ::GetDeviceCaps(dc, LOGPIXELSX) : 96;
  if (dc) ::ReleaseDC(hwnd_, dc);
  return (std::max)(1.0f, static_cast<float>(dpi) / 96.0f);
}

int NoorakIslandWindow::HitTestButton(int x, int y) const {
  float dpi = GetDpiScale();
  float dx = static_cast<float>(x) / dpi;
  float dy = static_cast<float>(y) / dpi;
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
  if (action.rfind("peek_tab_", 0) == 0 && action.size() == 10) {
    int idx = action[9] - '0';
    if (idx >= 0 && idx <= 3) {
      model_.active_peek_tab = idx;
      model_.user_picked_tab = true;
      model_.body_page = 0;
      RefreshTargetState();
      PaintLayered();
    }
    return;
  }
  if (action == "page_prev" || action == "page_next") {
    const int count = renderer_.last_page_count();
    int page = model_.body_page + (action == "page_next" ? 1 : -1);
    model_.body_page = (std::max)(0, (std::min)(page, count - 1));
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
    if (on_action_) {
      on_action_(action, {{"minimized", model_.is_minimized ? "true" : "false"}});
    }
    return;
  }
  if (action == "prayer_grace_done" && on_action_) {
    on_action_(action, {{"dateKey", model_.grace_date_key}, {"prayerKey", model_.grace_prayer_key}});
    return;
  }
  if (on_action_) on_action_(action, model_.meta);
}

LRESULT CALLBACK NoorakIslandWindow::WndProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
  NoorakIslandWindow* self = nullptr;
  if (msg == WM_NCCREATE) {
    auto* cs = reinterpret_cast<CREATESTRUCTW*>(lp);
    self = static_cast<NoorakIslandWindow*>(cs->lpCreateParams);
    ::SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(self));
    self->hwnd_ = hwnd;
  } else {
    self = reinterpret_cast<NoorakIslandWindow*>(::GetWindowLongPtrW(hwnd, GWLP_USERDATA));
  }
  return self ? self->HandleMessage(msg, wp, lp) : ::DefWindowProcW(hwnd, msg, wp, lp);
}

LRESULT NoorakIslandWindow::HandleMessage(UINT msg, WPARAM wp, LPARAM lp) {
  switch (msg) {
    case WM_MOUSEACTIVATE:
      return MA_NOACTIVATE;
    case WM_CAPTURECHANGED:
      mouse_down_ = false;
      dragging_ = false;
      return 0;
    case WM_TIMER:
      if (wp == kTimerAnim) TickAnimation();
      if (wp == kTimerAutoDismiss && !mouse_inside_) DismissAlert();
      if (wp == kTimerFullscreen) CheckFullscreenOcclusion();
      return 0;
    case WM_HOTKEY:
      last_active_tick_ = ::GetTickCount64();
      cur_alpha_ = 255.0f;
      if (wp == kHotkeyToggleMini) {
        HandleButtonAction("toggle_mini_island", false);
      } else if (wp == kHotkeyQuickTasbeeh && on_action_) {
        PaintLayered();
        on_action_("hotkey_quick_tasbeeh", {});
      }
      return 0;
    case WM_MOUSEMOVE: {
      last_active_tick_ = ::GetTickCount64();
      if (cur_alpha_ < 254.0f) EnsureAnimTimer();
      if (mouse_down_) {
        POINT pt = {};
        ::GetCursorPos(&pt);
        int dx = pt.x - drag_start_cursor_x_;
        if (std::abs(dx) > 5) dragging_ = true;
        if (dragging_) {
          RECT work = {};
          ::SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
          float dpi = GetDpiScale();
          int margin = static_cast<int>(std::round(8.0f * dpi));
          int px_w = (std::max)(48, static_cast<int>(std::round(cur_w_ * dpi)));
          int span = (std::max)(1, static_cast<int>(work.right - work.left) - px_w - margin * 2);
          float r = drag_start_x_ratio_ + static_cast<float>(dx) / static_cast<float>(span);
          r = (std::max)(0.0f, (std::min)(1.0f, r));
          if (std::fabs(r - 0.5f) < 0.025f) r = 0.5f;
          if (r < 0.02f) r = 0.0f;
          if (r > 0.98f) r = 1.0f;
          model_.custom_x_ratio = r;
          PaintLayered();
          return 0;
        }
      }
      if (!mouse_tracked_) {
        TRACKMOUSEEVENT tme = {sizeof(TRACKMOUSEEVENT), TME_LEAVE, hwnd_, 0};
        ::TrackMouseEvent(&tme);
        mouse_tracked_ = true;
      }
      if (!mouse_inside_) {
        mouse_inside_ = true;
        RefreshTargetState();
      }
      int hit = HitTestButton(GET_X_LPARAM(lp), GET_Y_LPARAM(lp));
      if (hit != hovered_button_) {
        hovered_button_ = hit;
        PaintLayered();
      }
      return 0;
    }
    case WM_MOUSELEAVE:
      mouse_tracked_ = false;
      mouse_inside_ = false;
      model_.user_picked_tab = false;
      hovered_button_ = -1;
      RefreshTargetState();
      return 0;
    case WM_LBUTTONDOWN: {
      last_active_tick_ = ::GetTickCount64();
      mouse_down_ = true;
      dragging_ = false;
      POINT pt = {};
      ::GetCursorPos(&pt);
      drag_start_cursor_x_ = pt.x;
      RECT work = {};
      ::SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
      float dpi = GetDpiScale();
      int margin = static_cast<int>(std::round(8.0f * dpi));
      int px_w = (std::max)(48, static_cast<int>(std::round(cur_w_ * dpi)));
      drag_start_x_ratio_ = EffectiveXRatio(work, px_w, margin);
      ::SetCapture(hwnd_);
      return 0;
    }
    case WM_LBUTTONUP: {
      if (::GetCapture() == hwnd_) ::ReleaseCapture();
      bool was_dragging = dragging_;
      mouse_down_ = false;
      dragging_ = false;
      if (was_dragging) {
        if (on_action_) {
          on_action_("save_island_x", {{"xRatio", std::to_string(model_.custom_x_ratio)}});
        }
        return 0;
      }
      int hit = HitTestButton(GET_X_LPARAM(lp), GET_Y_LPARAM(lp));
      if (hit >= 0 && hit < static_cast<int>(buttons_.size())) {
        HandleButtonAction(buttons_[hit].action_id, buttons_[hit].is_disabled);
      } else if (!model_.alert_active && on_action_) {
        on_action_("open_app", {});
      }
      return 0;
    }
    case WM_MOUSEWHEEL: {
      last_active_tick_ = ::GetTickCount64();
      const int count = renderer_.last_page_count();
      if (count > 1) {
        short delta = GET_WHEEL_DELTA_WPARAM(wp);
        int step = (delta < 0) ? 1 : -1;
        model_.body_page = (std::max)(0, (std::min)(model_.body_page + step, count - 1));
        if (model_.alert_active && auto_dismiss_ms_ > 0) {
          ::SetTimer(hwnd_, kTimerAutoDismiss, static_cast<UINT>(auto_dismiss_ms_), nullptr);
        }
        PaintLayered();
      }
      return 0;
    }
    case WM_DISPLAYCHANGE:
    case WM_DPICHANGED:
      PaintLayered();
      return 0;
  }
  return ::DefWindowProcW(hwnd_, msg, wp, lp);
}

}  // namespace noorak
