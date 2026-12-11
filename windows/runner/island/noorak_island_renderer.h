#ifndef RUNNER_ISLAND_NOORAK_ISLAND_RENDERER_H_
#define RUNNER_ISLAND_NOORAK_ISLAND_RENDERER_H_

#include <d2d1.h>
#include <dwrite.h>
#include <windows.h>
#include <wrl/client.h>

#include <string>
#include <vector>

#include "noorak_island_state.h"

namespace noorak {

/// Renders the Noorak Dynamic Island using Direct2D & DirectWrite onto a
/// 32-bit premultiplied BGRA surface for crystal-clear per-pixel alpha.
class NoorakIslandRenderer {
 public:
  NoorakIslandRenderer();
  ~NoorakIslandRenderer();

  bool Initialize();

  /// Renders the current morphed capsule into |hdc| and outputs clickable button hitboxes.
  void Render(HDC hdc, int pixel_width, int pixel_height, float dpi_scale,
              float anim_phase, IslandVisualState visual_state,
              const IslandModel& model, int hovered_button_index,
              std::vector<IslandButtonHitbox>* out_buttons);

 private:
  void LoadBundledCairoFont();
  void DrawRubElHizb(ID2D1RenderTarget* rt, float cx, float cy, float radius,
                     ID2D1Brush* brush);
  void DrawEqualizer(ID2D1RenderTarget* rt, float left, float cy, float scale,
                     float phase, ID2D1Brush* brush);
  void DrawButton(ID2D1RenderTarget* rt, const IslandButtonHitbox& btn,
                  bool hovered, bool is_dark, float scale,
                  IDWriteTextFormat* fmt, ID2D1Brush* gold_brush);
  void ConfigureWrappingEllipsis(IDWriteTextFormat* fmt);

  Microsoft::WRL::ComPtr<ID2D1Factory> d2d_factory_;
  Microsoft::WRL::ComPtr<ID2D1DCRenderTarget> dc_target_;
  Microsoft::WRL::ComPtr<IDWriteFactory> dwrite_factory_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> title_format_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> subtitle_format_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> body_wrap_format_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> button_format_;
  std::wstring font_family_ = L"Segoe UI";
  std::vector<std::wstring> loaded_font_paths_;
};

}  // namespace noorak

#endif  // RUNNER_ISLAND_NOORAK_ISLAND_RENDERER_H_
