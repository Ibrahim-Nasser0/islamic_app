#include "noorak_island_window.h"

#include <windowsx.h>
#include <wtsapi32.h>

#include <algorithm>
#include <cmath>

namespace noorak {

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
    case WM_WTSSESSION_CHANGE:
      if (wp == WTS_SESSION_LOCK) {
        session_locked_ = true;
        StopClockTimer();
        StopAnimTimer();
      } else if (wp == WTS_SESSION_UNLOCK) {
        session_locked_ = false;
        RefreshTargetState();
        PaintLayered();
      }
      return 0;
    case WM_POWERBROADCAST:
      if (wp == PBT_APMSUSPEND) {
        system_suspended_ = true;
        StopClockTimer();
        StopAnimTimer();
      } else if (wp == PBT_APMRESUMEAUTOMATIC || wp == PBT_APMRESUMESUSPEND) {
        system_suspended_ = false;
        RefreshTargetState();
        PaintLayered();
      }
      return 0;
    case WM_TIMER:
      if (wp == kTimerAnim) TickAnimation();
      if (wp == kTimerClock) TickClock();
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
          const RECT& work = cached_work_area_;
          const int margin = static_cast<int>(std::round(8.0f * cached_dpi_scale_));
          const int px_w = (std::max)(48, static_cast<int>(std::round(cur_w_ * cached_dpi_scale_)));
          const int span = (std::max)(1, static_cast<int>(work.right - work.left) - px_w - margin * 2);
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
      mouse_inside_ = true;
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
      if (hovered_button_ != -1) {
        hovered_button_ = -1;
        PaintLayered();
      }
      return 0;
    case WM_LBUTTONDOWN: {
      last_active_tick_ = ::GetTickCount64();
      mouse_down_ = true;
      dragging_ = false;
      POINT pt = {};
      ::GetCursorPos(&pt);
      drag_start_cursor_x_ = pt.x;
      drag_start_x_ratio_ = EffectiveXRatio();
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
        int step = (GET_WHEEL_DELTA_WPARAM(wp) < 0) ? 1 : -1;
        model_.body_page = (std::max)(0, (std::min)(model_.body_page + step, count - 1));
        if (model_.alert_active && auto_dismiss_ms_ > 0) {
          ::SetTimer(hwnd_, kTimerAutoDismiss, static_cast<UINT>(auto_dismiss_ms_), nullptr);
        }
        PaintLayered();
      }
      return 0;
    }
    case WM_SETTINGCHANGE:
    case WM_DISPLAYCHANGE:
    case WM_DPICHANGED:
      RefreshSystemMetrics();
      PaintLayered();
      return 0;
  }
  return ::DefWindowProcW(hwnd_, msg, wp, lp);
}

}  // namespace noorak
