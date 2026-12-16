#ifndef RUNNER_ISLAND_NOORAK_ISLAND_RENDERER_H_
#define RUNNER_ISLAND_NOORAK_ISLAND_RENDERER_H_

#include <d2d1.h>
#include <dwrite.h>
#include <windows.h>
#include <wrl/client.h>

#include <cstdint>
#include <string>
#include <vector>

#include "noorak_island_state.h"

namespace noorak {

/// Renders Noorak Dynamic Island v3 (Sanctuary Deck) using cached Direct2D &
/// DirectWrite resources onto a pooled 32-bit premultiplied BGRA surface.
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
  ID2D1SolidColorBrush* Brush(uint32_t hex, float alpha = 1.0f);
  ID2D1LinearGradientBrush* EnsureCardBgBrush(float pad, float card_w,
                                              float card_h, bool is_dark);

  // Paging & cached sacred text layout (noorak_island_paging.cpp)
  void DrawPagedBody(const std::wstring& text, const D2D1_RECT_F& rc, int page,
                     bool is_rtl, uint32_t color_hex);
  void AddPagerButtons(const D2D1_RECT_F& rc, bool is_rtl, int page,
                       std::vector<IslandButtonHitbox>* out_buttons);
  void DrawPagerIndicator(const D2D1_RECT_F& rc, bool is_rtl, int page,
                          uint32_t color_hex);
  void DrawChevron(float cx, float cy, int icon_kind, uint32_t hex, float alpha);
  void DrawHeaderDivider(float left, float right, float y);
  void DrawTopSheen(float left, float right, float y);
  void DrawReadingWell(const D2D1_RECT_F& rc, bool is_dark);
  void DrawPagerTrack(const D2D1_RECT_F& rc, bool is_dark);

  // Primitives & buttons (noorak_island_primitives.cpp)
  void DrawRubElHizb(float cx, float cy, float radius, uint32_t hex, float alpha = 1.0f);
  void DrawEqualizer(float left, float cy, float scale, float phase, uint32_t hex);
  void DrawCornerBrackets(const D2D1_RECT_F& rc, uint32_t hex, float alpha);
  void DrawProgressTrack(float left, float right, float y, float ratio,
                         bool is_rtl, uint32_t fill_hex);
  void DrawButton(const IslandButtonHitbox& btn, bool hovered, bool is_dark);
  void DrawChronoPill(const D2D1_RECT_F& rc, const std::wstring& countdown,
                      bool is_dark, bool pre_adhan);

  // Tabless Sanctuary Deck & Contextual Stream (noorak_island_deck.cpp)
  void RenderExpandedDeck(float pad, float card_w, float card_h, float inner_l,
                          float inner_r, float anim_phase,
                          const IslandModel& model,
                          std::vector<IslandButtonHitbox>* out_buttons,
                          bool* out_has_pager, D2D1_RECT_F* out_pager_rc);

  void LoadBundledFonts();
  void ConfigureWrappingEllipsis(IDWriteTextFormat* fmt);

  Microsoft::WRL::ComPtr<ID2D1Factory> d2d_factory_;
  Microsoft::WRL::ComPtr<ID2D1DCRenderTarget> dc_target_;
  Microsoft::WRL::ComPtr<IDWriteFactory> dwrite_factory_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> title_format_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> subtitle_format_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> chrono_format_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> sacred_body_format_;
  Microsoft::WRL::ComPtr<IDWriteTextFormat> button_format_;
  Microsoft::WRL::ComPtr<IDWriteTypography> tabular_typography_;
  Microsoft::WRL::ComPtr<ID2D1StrokeStyle> round_stroke_;

  // Reusable D2D brushes (0 COM allocations on steady-state 1Hz clock ticks)
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> scratch_brush_;
  Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> cached_bg_brush_;
  float cached_bg_w_ = 0.0f;
  float cached_bg_h_ = 0.0f;
  bool cached_bg_dark_ = true;

  // Cached IDWriteTextLayout for vocalized Arabic body text
  std::wstring cached_body_text_;
  float cached_body_w_ = 0.0f;
  float cached_body_h_ = 0.0f;
  bool cached_body_rtl_ = true;
  Microsoft::WRL::ComPtr<IDWriteTextLayout> cached_body_layout_;
  std::vector<float> cached_page_starts_;
  std::vector<float> cached_page_heights_;

  std::wstring ui_font_ = L"Segoe UI";
  std::wstring sacred_font_ = L"Segoe UI";
  std::vector<std::wstring> loaded_font_paths_;
  int last_page_count_ = 1;
};

inline D2D1_COLOR_F IslandColor(uint32_t hex, float alpha = 1.0f) {
  return D2D1::ColorF(static_cast<float>((hex >> 16) & 0xFF) / 255.0f,
                      static_cast<float>((hex >> 8) & 0xFF) / 255.0f,
                      static_cast<float>(hex & 0xFF) / 255.0f, alpha);
}

}  // namespace noorak

#endif  // RUNNER_ISLAND_NOORAK_ISLAND_RENDERER_H_
