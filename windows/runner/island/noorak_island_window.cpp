#include "noorak_island_window.h"

#include <wtsapi32.h>

#include <algorithm>
#include <cmath>

namespace noorak {

namespace {
constexpr wchar_t kIslandWindowClass[] = L"NoorakDynamicIslandClass";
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
      kIslandWindowClass, L"Noorak Island", WS_POPUP, 0, 0, 484, 192, nullptr,
      nullptr, instance_, this);
  if (!hwnd_) return false;

  wts_registered_ =
      (::WTSRegisterSessionNotification(hwnd_, NOTIFY_FOR_THIS_SESSION) != FALSE);
  last_active_tick_ = ::GetTickCount64();
  RefreshSystemMetrics();
  ::SetTimer(hwnd_, kTimerFullscreen, 3000, nullptr);
  SyncHotkeys();
  RefreshTargetState();
  PaintLayered();
  return true;
}

void NoorakIslandWindow::Destroy() {
  if (hwnd_) {
    if (hotkeys_registered_) {
      ::UnregisterHotKey(hwnd_, kHotkeyToggleMini);
      ::UnregisterHotKey(hwnd_, kHotkeyQuickTasbeeh);
      hotkeys_registered_ = false;
    }
    if (wts_registered_) {
      ::WTSUnRegisterSessionNotification(hwnd_);
      wts_registered_ = false;
    }
    StopAnimTimer();
    StopClockTimer();
    ::KillTimer(hwnd_, kTimerAutoDismiss);
    ::KillTimer(hwnd_, kTimerFullscreen);
    ::DestroyWindow(hwnd_);
    hwnd_ = nullptr;
  }
  ReleasePixelBuffer();
}

void NoorakIslandWindow::RefreshSystemMetrics() {
  if (hwnd_) {
    const UINT dpi = ::GetDpiForWindow(hwnd_);
    cached_dpi_scale_ = (std::max)(1.0f, static_cast<float>(dpi > 0 ? dpi : 96) / 96.0f);
  }
  RECT work = {};
  if (::SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0)) {
    cached_work_area_ = work;
  }
  metrics_valid_ = true;
}

bool NoorakIslandWindow::IsPowerOrSessionFrozen() const {
  return session_locked_ || system_suspended_ || occluded_by_fullscreen_;
}

bool NoorakIslandWindow::ShouldShowExpandedDeck() const {
  if (model_.mode == IslandMode::kAlwaysOpen) return model_.is_expanded;
  if (model_.mode == IslandMode::kAlwaysCompact) {
    if (model_.is_expanded) return true;
    return model_.auto_open_azkar && model_.azkar_active && !model_.user_folded_session;
  }
  return false;
}

void NoorakIslandWindow::SyncClockTimer() {
  const bool want_clock =
      hwnd_ && !IsPowerOrSessionFrozen() && model_.next_prayer_epoch_ms > 0 &&
      (target_state_ == IslandVisualState::kCompact ||
       target_state_ == IslandVisualState::kExpandedDeck);
  if (!want_clock) {
    StopClockTimer();
    return;
  }
  const int64_t now_ms = IslandModel::NowEpochMs();
  const UINT delay = static_cast<UINT>(1012 - (now_ms % 1000));
  ::SetTimer(hwnd_, kTimerClock, (std::max)(50U, delay), nullptr);
  clock_timer_running_ = true;
}

void NoorakIslandWindow::StopClockTimer() {
  if (!hwnd_ || !clock_timer_running_) return;
  ::KillTimer(hwnd_, kTimerClock);
  clock_timer_running_ = false;
}

void NoorakIslandWindow::TickClock() {
  if (!hwnd_ || IsPowerOrSessionFrozen()) {
    StopClockTimer();
    return;
  }
  if (model_.UpdateLiveClock(IslandModel::NowEpochMs()) && !anim_timer_running_) {
    PaintLayered();
  }
  SyncClockTimer();
}

void NoorakIslandWindow::EnsureAnimTimer() {
  if (!hwnd_ || anim_timer_running_ || IsPowerOrSessionFrozen()) return;
  ::SetTimer(hwnd_, kTimerAnim, 16, nullptr);
  anim_timer_running_ = true;
}

void NoorakIslandWindow::StopAnimTimer() {
  if (!hwnd_ || !anim_timer_running_) return;
  ::KillTimer(hwnd_, kTimerAnim);
  anim_timer_running_ = false;
}

void NoorakIslandWindow::RefreshTargetState() {
  if (!hwnd_) return;
  if (model_.mode == IslandMode::kOff || occluded_by_fullscreen_) {
    target_state_ = IslandVisualState::kHidden;
    StopClockTimer();
    StopAnimTimer();
    ::ShowWindow(hwnd_, SW_HIDE);
    return;
  }

  if (model_.alert_active && (model_.alert_type == "adhan" || !model_.is_minimized)) {
    target_state_ = IslandVisualState::kAlert;
    const bool has_buttons = !model_.primary_action.empty();
    const bool is_spiritual = (model_.alert_type == "hadith" || model_.alert_type == "wird");
    tgt_w_ = is_spiritual ? 484.0f : (model_.alert_type == "adhan" ? 436.0f : 420.0f);
    tgt_h_ = is_spiritual ? (has_buttons ? 204.0f : 168.0f) : (has_buttons ? 132.0f : 98.0f);
  } else if (model_.is_minimized) {
    if (model_.mode == IslandMode::kAlertsOnly && !model_.alert_active) {
      target_state_ = IslandVisualState::kHidden;
      StopClockTimer();
      ::ShowWindow(hwnd_, SW_HIDE);
      return;
    }
    target_state_ = IslandVisualState::kMiniOrb;
    tgt_w_ = 58.0f;
    tgt_h_ = 58.0f;
  } else if (model_.mode == IslandMode::kAlertsOnly) {
    target_state_ = IslandVisualState::kHidden;
    StopClockTimer();
    ::ShowWindow(hwnd_, SW_HIDE);
    return;
  } else if (ShouldShowExpandedDeck()) {
    target_state_ = IslandVisualState::kExpandedDeck;
    const bool has_live = model_.audio_playing || model_.prayer_grace_active || model_.focus_active;
    tgt_w_ = 484.0f;
    tgt_h_ = has_live ? 222.0f : 194.0f;
  } else {
    target_state_ = IslandVisualState::kCompact;
    tgt_w_ = 360.0f;
    tgt_h_ = 56.0f;
  }

  model_.UpdateLiveClock(IslandModel::NowEpochMs());
  ::ShowWindow(hwnd_, SW_SHOWNOACTIVATE);
  SyncClockTimer();
  EnsureAnimTimer();
}

}  // namespace noorak
