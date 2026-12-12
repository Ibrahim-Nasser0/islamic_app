#ifndef RUNNER_ISLAND_NOORAK_ISLAND_WINDOW_H_
#define RUNNER_ISLAND_NOORAK_ISLAND_WINDOW_H_

#include <windows.h>

#include <functional>
#include <map>
#include <string>
#include <vector>

#include "noorak_island_renderer.h"
#include "noorak_island_state.h"

namespace noorak {

using IslandActionHandler =
    std::function<void(const std::string& action,
                       const std::map<std::string, std::string>& meta)>;

/// Always-on-top, non-focus-stealing Win32 layered Dynamic Island window.
class NoorakIslandWindow {
 public:
  explicit NoorakIslandWindow(IslandActionHandler on_action);
  ~NoorakIslandWindow();

  bool Create(HINSTANCE instance);
  void Destroy();

  void Configure(IslandMode mode, IslandPosition position, float custom_x_ratio,
                 bool hide_in_fullscreen, bool idle_dim_enabled,
                 bool hotkeys_enabled, bool is_dark, bool is_rtl,
                 bool is_minimized);
  void ApplyCompactState(const IslandModel& patch);
  void ShowAlert(const std::string& alert_type, const std::wstring& title,
                 const std::wstring& subtitle, const std::string& primary_action,
                 const std::wstring& primary_label,
                 const std::string& secondary_action,
                 const std::wstring& secondary_label, int auto_dismiss_ms,
                 const std::map<std::string, std::string>& meta);
  void DismissAlert();
  void Hide();

 private:
  static LRESULT CALLBACK WndProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp);
  LRESULT HandleMessage(UINT msg, WPARAM wp, LPARAM lp);

  void RefreshTargetState();
  void SyncHotkeys();
  void EnsureAnimTimer();
  void StopAnimTimer();
  void TickAnimation();
  void CheckFullscreenOcclusion();
  void PaintLayered();
  void EnsurePixelBuffer(int width, int height);
  void ReleasePixelBuffer();
  float GetDpiScale() const;
  float EffectiveXRatio(const RECT& work, int px_w, int margin) const;
  int HitTestButton(int x, int y) const;
  void HandleButtonAction(const std::string& action, bool is_disabled);

  HWND hwnd_ = nullptr;
  HINSTANCE instance_ = nullptr;
  IslandActionHandler on_action_;
  NoorakIslandRenderer renderer_;
  IslandModel model_;

  IslandVisualState target_state_ = IslandVisualState::kCompact;
  bool mouse_inside_ = false;
  bool mouse_tracked_ = false;
  bool occluded_by_fullscreen_ = false;
  bool hotkeys_registered_ = false;
  bool anim_timer_running_ = false;
  int hovered_button_ = -1;
  int auto_dismiss_ms_ = 0;

  // Horizontal drag state
  bool mouse_down_ = false;
  bool dragging_ = false;
  int drag_start_cursor_x_ = 0;
  float drag_start_x_ratio_ = 0.5f;

  // Idle dimming & morph animations (DIPs + 0..255 alpha)
  float cur_w_ = 280.0f;
  float cur_h_ = 58.0f;
  float tgt_w_ = 280.0f;
  float tgt_h_ = 58.0f;
  float cur_alpha_ = 255.0f;
  float anim_phase_ = 0.0f;
  ULONGLONG last_active_tick_ = 0;

  // Offscreen 32-bit BGRA surface
  HDC mem_dc_ = nullptr;
  HBITMAP dib_bitmap_ = nullptr;
  HBITMAP old_bitmap_ = nullptr;
  int buf_w_ = 0;
  int buf_h_ = 0;

  std::vector<IslandButtonHitbox> buttons_;
};

}  // namespace noorak

#endif  // RUNNER_ISLAND_NOORAK_ISLAND_WINDOW_H_
