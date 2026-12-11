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

  void Configure(IslandMode mode, IslandPosition position,
                 bool hide_in_fullscreen, bool is_dark, bool is_rtl,
                 bool is_minimized);
  void UpdateCompact(const std::wstring& prayer_name,
                     const std::wstring& countdown,
                     const std::wstring& time_text, float progress,
                     const std::wstring& open_app_label,
                     const std::wstring& salawat_label, bool azkar_active,
                     const std::wstring& azkar_header,
                     const std::wstring& azkar_text,
                     const std::wstring& compact_azkar_snippet,
                     const std::wstring& azkar_action_label,
                     float azkar_progress);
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
  void TickAnimation();
  void CheckFullscreenOcclusion();
  void PaintLayered();
  void EnsurePixelBuffer(int width, int height);
  void ReleasePixelBuffer();
  float GetDpiScale() const;
  int HitTestButton(int x, int y) const;

  HWND hwnd_ = nullptr;
  HINSTANCE instance_ = nullptr;
  IslandActionHandler on_action_;
  NoorakIslandRenderer renderer_;
  IslandModel model_;

  IslandVisualState target_state_ = IslandVisualState::kCompact;
  bool mouse_inside_ = false;
  bool mouse_tracked_ = false;
  bool occluded_by_fullscreen_ = false;
  int hovered_button_ = -1;
  int auto_dismiss_ms_ = 0;

  // Animated dimensions (DIPs)
  float cur_w_ = 268.0f;
  float cur_h_ = 58.0f;
  float tgt_w_ = 268.0f;
  float tgt_h_ = 58.0f;
  float anim_phase_ = 0.0f;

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
