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
      kIslandWindowClass, L"Noorak Island", WS_POPUP, 0, 0, 268, 58, nullptr,
      nullptr, instance_, this);
  if (!hwnd_) return false;

  ::SetTimer(hwnd_, kTimerAnim, 16, nullptr);
  ::SetTimer(hwnd_, kTimerFullscreen, 1500, nullptr);
  RefreshTargetState();
  PaintLayered();
  return true;
}

void NoorakIslandWindow::Destroy() {
  if (hwnd_) {
    ::KillTimer(hwnd_, kTimerAnim);
    ::KillTimer(hwnd_, kTimerAutoDismiss);
    ::KillTimer(hwnd_, kTimerFullscreen);
    ::DestroyWindow(hwnd_);
    hwnd_ = nullptr;
  }
  ReleasePixelBuffer();
}

void NoorakIslandWindow::Configure(IslandMode mode, IslandPosition position,
                                   bool hide_in_fullscreen, bool is_dark,
                                   bool is_rtl, bool is_minimized) {
  model_.mode = mode;
  model_.position = position;
  model_.hide_in_fullscreen = hide_in_fullscreen;
  model_.is_dark = is_dark;
  model_.is_rtl = is_rtl;
  model_.is_minimized = is_minimized;
  RefreshTargetState();
  PaintLayered();
}

void NoorakIslandWindow::UpdateCompact(
    const std::wstring& prayer_name, const std::wstring& countdown,
    const std::wstring& time_text, float progress,
    const std::wstring& open_app_label, const std::wstring& salawat_label,
    bool azkar_active, const std::wstring& azkar_header,
    const std::wstring& azkar_text, const std::wstring& compact_azkar_snippet,
    const std::wstring& azkar_action_label, float azkar_progress) {
  model_.prayer_name = prayer_name;
  model_.countdown = countdown;
  model_.time_text = time_text;
  model_.progress = progress;
  model_.open_app_label = open_app_label;
  model_.salawat_label = salawat_label;
  model_.azkar_active = azkar_active;
  model_.azkar_header = azkar_header;
  model_.compact_azkar_snippet = compact_azkar_snippet;
  model_.azkar_action_label = azkar_action_label;
  model_.azkar_progress = azkar_progress;
  if (model_.azkar_text != azkar_text && !model_.alert_active) model_.body_page = 0;
  model_.azkar_text = azkar_text;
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

  if (hwnd_) {
    ::KillTimer(hwnd_, kTimerAutoDismiss);
    if (auto_dismiss_ms > 0) {
      ::SetTimer(hwnd_, kTimerAutoDismiss,
                 static_cast<UINT>(auto_dismiss_ms), nullptr);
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

  // Adhan call expands even if previously minimized; regular alerts & HUD respect mini orb state.
  if (model_.alert_active && (model_.alert_type == "adhan" || !model_.is_minimized)) {
    target_state_ = IslandVisualState::kAlert;
    bool has_buttons = !model_.primary_action.empty();
    bool is_spiritual = (model_.alert_type == "hadith" || model_.alert_type == "wird");
    if (is_spiritual) {
      tgt_w_ = 484.0f;
      tgt_h_ = has_buttons ? 204.0f : 168.0f;
    } else {
      tgt_w_ = (model_.alert_type == "adhan") ? 436.0f : 420.0f;
      tgt_h_ = has_buttons ? 132.0f : 98.0f;
    }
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
    if (model_.azkar_active && !model_.azkar_text.empty()) {
      tgt_w_ = 466.0f;
      tgt_h_ = 200.0f;
    } else {
      tgt_w_ = 396.0f;
      tgt_h_ = 106.0f;
    }
  } else {
    target_state_ = IslandVisualState::kCompact;
    if (model_.azkar_active && !model_.compact_azkar_snippet.empty()) {
      tgt_w_ = 356.0f;
      tgt_h_ = 58.0f;
    } else {
      tgt_w_ = 276.0f;
      tgt_h_ = 58.0f;
    }
  }

  ::ShowWindow(hwnd_, SW_SHOWNOACTIVATE);
}

void NoorakIslandWindow::TickAnimation() {
  if (!hwnd_ || target_state_ == IslandVisualState::kHidden) return;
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
  if (target_state_ == IslandVisualState::kAlert &&
      model_.alert_type == "adhan") {
    anim_phase_ += 0.05f;
    dirty = true;
  }
  if (dirty) PaintLayered();
}

void NoorakIslandWindow::CheckFullscreenOcclusion() {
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
  int pos_x = work.left + ((work.right - work.left) - px_w) / 2;
  if (model_.position == IslandPosition::kTopRight) {
    pos_x = work.right - px_w - margin;
  } else if (model_.position == IslandPosition::kTopLeft) {
    pos_x = work.left + margin;
  }
  int pos_y = work.top + static_cast<int>(std::round(4.0f * dpi));

  POINT dst_pt = {pos_x, pos_y};
  SIZE wnd_sz = {px_w, px_h};
  POINT src_pt = {0, 0};
  BLENDFUNCTION bf = {};
  bf.BlendOp = AC_SRC_OVER;
  bf.SourceConstantAlpha = 255;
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
  dib_bitmap_ = ::CreateDIBSection(screen_dc, &bmi, DIB_RGB_COLORS, &bits,
                                   nullptr, 0);
  ::ReleaseDC(nullptr, screen_dc);
  if (dib_bitmap_) {
    old_bitmap_ =
        static_cast<HBITMAP>(::SelectObject(mem_dc_, dib_bitmap_));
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

LRESULT CALLBACK NoorakIslandWindow::WndProc(HWND hwnd, UINT msg, WPARAM wp,
                                             LPARAM lp) {
  NoorakIslandWindow* self = nullptr;
  if (msg == WM_NCCREATE) {
    auto* cs = reinterpret_cast<CREATESTRUCTW*>(lp);
    self = static_cast<NoorakIslandWindow*>(cs->lpCreateParams);
    ::SetWindowLongPtrW(hwnd, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(self));
    self->hwnd_ = hwnd;
  } else {
    self = reinterpret_cast<NoorakIslandWindow*>(
        ::GetWindowLongPtrW(hwnd, GWLP_USERDATA));
  }
  return self ? self->HandleMessage(msg, wp, lp)
              : ::DefWindowProcW(hwnd, msg, wp, lp);
}

LRESULT NoorakIslandWindow::HandleMessage(UINT msg, WPARAM wp, LPARAM lp) {
  switch (msg) {
    case WM_MOUSEACTIVATE:
      return MA_NOACTIVATE;
    case WM_TIMER:
      if (wp == kTimerAnim) TickAnimation();
      // Never yank content away while the user is reading / hovering it.
      if (wp == kTimerAutoDismiss && !mouse_inside_) DismissAlert();
      if (wp == kTimerFullscreen) CheckFullscreenOcclusion();
      return 0;
    case WM_MOUSEMOVE: {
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
      hovered_button_ = -1;
      RefreshTargetState();
      return 0;
    case WM_LBUTTONDOWN: {
      int hit = HitTestButton(GET_X_LPARAM(lp), GET_Y_LPARAM(lp));
      if (hit >= 0 && hit < static_cast<int>(buttons_.size())) {
        std::string action = buttons_[hit].action_id;
        if (action == "page_prev" || action == "page_next") {
          if (buttons_[hit].is_disabled) return 0;
          const int count = renderer_.last_page_count();
          int page = model_.body_page + (action == "page_next" ? 1 : -1);
          model_.body_page = (std::max)(0, (std::min)(page, count - 1));
          if (model_.alert_active && auto_dismiss_ms_ > 0) {
            ::SetTimer(hwnd_, kTimerAutoDismiss, static_cast<UINT>(auto_dismiss_ms_), nullptr);
          }
          PaintLayered();
          return 0;
        }
        if (action == "toggle_mini_island") {
          model_.is_minimized = !model_.is_minimized;
          hovered_button_ = -1;
          RefreshTargetState();
          PaintLayered();
          if (on_action_) {
            on_action_(action,
                       {{"minimized", model_.is_minimized ? "true" : "false"}});
          }
          return 0;
        }
        auto meta = model_.meta;
        if (on_action_) on_action_(action, meta);
      } else if (!model_.alert_active && on_action_) {
        on_action_("open_app", {});
      }
      return 0;
    }
    case WM_MOUSEWHEEL: {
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
