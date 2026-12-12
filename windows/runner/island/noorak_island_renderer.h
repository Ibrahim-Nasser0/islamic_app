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

  void Render(HDC hdc, int pixel_width, int pixel_height, float dpi_scale,
              float anim_phase, IslandVisualState visual_state,
              const IslandModel& model, int hovered_button_index,
              std::vector<IslandButtonHitbox>* out_buttons);

  int last_page_count() const { return last_page_count_; }

 private:
  // Paging & decoration helpers (noorak_island_paging.cpp)
  void DrawPagedBody(const std::wstring& text, const D2D1_RECT_F& rc, int page,
                     ID2D1Brush* brush);
  void AddPagerButtons(const D2D1_RECT_F& rc, bool is_rtl, int page,
                       std::vector<IslandButtonHitbox>* out_buttons);
  void DrawPagerIndicator(const D2D1_RECT_F& rc, bool is_rtl, int page,
                          ID2D1Brush* active_brush);
  void DrawChevron(ID2D1RenderTarget* rt, float cx, float cy, bool points_left,
                   ID2D1Brush* brush);
  void DrawHeaderDivider(float left, float right, float y);
  void DrawTopSheen(float left, float right, float y);
  void DrawReadingWell(const D2D1_RECT_F& rc, bool is_dark);
  void DrawPagerTrack(const D2D1_RECT_F& rc, bool is_dark);

  // Interactive Hover Peek 4-Tab switcher & content (noorak_island_tabs.cpp)
  void RenderHoverPeekTabs(float pad, float card_w, float card_h, float inner_l,
                           float inner_r, float anim_phase,
                           const IslandModel& model, ID2D1Brush* gold_brush,
                           ID2D1Brush* text_primary, ID2D1Brush* text_muted,
                           ID2D1Brush* amber_brush,
                           std::vector<IslandButtonHitbox>* out_buttons,
                           bool* out_has_pager, D2D1_RECT_F* out_pager_rc);
  void DrawProgressTrack(float left, float right, float y, float ratio,
                         bool is_rtl, ID2D1Brush* fill_brush);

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
  Microsoft::WRL::ComPtr<ID2D1StrokeStyle> round_stroke_;
  std::wstring font_family_ = L"Segoe UI";
  std::vector<std::wstring> loaded_font_paths_;
  int last_page_count_ = 1;
};

}  // namespace noorak

#endif  // RUNNER_ISLAND_NOORAK_ISLAND_RENDERER_H_
