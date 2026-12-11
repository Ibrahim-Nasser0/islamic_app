#include <algorithm>
#include <vector>

#include "noorak_island_renderer.h"

namespace noorak {

namespace {
D2D1_COLOR_F PagingArgb(uint32_t hex, float alpha) {
  return D2D1::ColorF(static_cast<float>((hex >> 16) & 0xFF) / 255.0f,
                      static_cast<float>((hex >> 8) & 0xFF) / 255.0f,
                      static_cast<float>(hex & 0xFF) / 255.0f, alpha);
}
constexpr float kPagerBtn = 26.0f;
}  // namespace

// Lays out |text| with DirectWrite, splits it into pages made of WHOLE lines that fit
// inside |rc|, and draws only |page| (clipped with tashkeel slack) so no line clips.
void NoorakIslandRenderer::DrawPagedBody(const std::wstring& text,
                                         const D2D1_RECT_F& rc, int page,
                                         ID2D1Brush* brush) {
  last_page_count_ = 1;
  if (text.empty() || !dwrite_factory_ || !body_wrap_format_ || !dc_target_) return;
  const float width = (std::max)(10.0f, rc.right - rc.left);
  const float height = (std::max)(10.0f, rc.bottom - rc.top);

  Microsoft::WRL::ComPtr<IDWriteTextLayout> layout;
  if (FAILED(dwrite_factory_->CreateTextLayout(
          text.c_str(), static_cast<UINT32>(text.size()), body_wrap_format_.Get(),
          width, 4096.0f, layout.GetAddressOf()))) {
    return;
  }
  UINT32 line_count = 0;
  layout->GetLineMetrics(nullptr, 0, &line_count);
  std::vector<DWRITE_LINE_METRICS> lines(line_count);
  if (line_count == 0 ||
      FAILED(layout->GetLineMetrics(lines.data(), line_count, &line_count))) {
    dc_target_->DrawTextW(text.c_str(), static_cast<UINT32>(text.size()),
                          body_wrap_format_.Get(), rc, brush);
    return;
  }

  std::vector<float> starts = {0.0f};
  std::vector<float> heights;
  float y = 0.0f;
  float page_h = 0.0f;
  for (const auto& lm : lines) {
    if (page_h > 0.0f && page_h + lm.height > height + 1.0f) {
      heights.push_back(page_h);
      starts.push_back(y);
      page_h = 0.0f;
    }
    page_h += lm.height;
    y += lm.height;
  }
  heights.push_back(page_h);
  last_page_count_ = static_cast<int>(starts.size());

  const int p = (std::max)(0, (std::min)(page, last_page_count_ - 1));
  D2D1_RECT_F clip = D2D1::RectF(
      rc.left - 2.0f, rc.top - 2.0f, rc.right + 2.0f,
      rc.top + (std::min)(height, heights[p]) + 3.0f);
  dc_target_->PushAxisAlignedClip(clip, D2D1_ANTIALIAS_MODE_ALIASED);
  dc_target_->DrawTextLayout(D2D1::Point2F(rc.left, rc.top - starts[p]),
                             layout.Get(), brush);
  dc_target_->PopAxisAlignedClip();
}

// Adds Previous / Next chevron arrow buttons at the two ends of |rc|.
void NoorakIslandRenderer::AddPagerButtons(const D2D1_RECT_F& rc, bool is_rtl,
                                           int page,
                                           std::vector<IslandButtonHitbox>* out) {
  if (!out || last_page_count_ <= 1) return;
  const float cy = (rc.top + rc.bottom) * 0.5f;
  const float top = cy - kPagerBtn * 0.5f;
  const float prev_x = is_rtl ? (rc.right - kPagerBtn) : rc.left;
  const float next_x = is_rtl ? rc.left : (rc.right - kPagerBtn);
  out->push_back({D2D1::RectF(prev_x, top, prev_x + kPagerBtn, top + kPagerBtn),
                  "page_prev", L"", false, false, true,
                  is_rtl ? kIconChevronRight : kIconChevronLeft, page <= 0});
  out->push_back({D2D1::RectF(next_x, top, next_x + kPagerBtn, top + kPagerBtn),
                  "page_next", L"", false, false, true,
                  is_rtl ? kIconChevronLeft : kIconChevronRight,
                  page >= last_page_count_ - 1});
}

// Draws a crisp "1 / 3" counter between the two pager arrows.
void NoorakIslandRenderer::DrawPagerIndicator(const D2D1_RECT_F& rc, bool,
                                              int page, ID2D1Brush* active_brush) {
  if (last_page_count_ <= 1 || !dc_target_ || !button_format_) return;
  const float left = rc.left + kPagerBtn + 2.0f;
  const float right = rc.right - kPagerBtn - 2.0f;
  const int p = (std::max)(0, (std::min)(page, last_page_count_ - 1));
  std::wstring label = std::to_wstring(p + 1) + L" / " + std::to_wstring(last_page_count_);
  dc_target_->DrawTextW(label.c_str(), static_cast<UINT32>(label.size()),
                        button_format_.Get(), D2D1::RectF(left, rc.top, right, rc.bottom),
                        active_brush);
}

void NoorakIslandRenderer::DrawChevron(ID2D1RenderTarget* rt, float cx, float cy,
                                       bool points_left, ID2D1Brush* brush) {
  const float s = 4.6f;
  const float dir = points_left ? -1.0f : 1.0f;
  D2D1_POINT_2F tip = D2D1::Point2F(cx + dir * s * 0.5f, cy);
  D2D1_POINT_2F a = D2D1::Point2F(cx - dir * s * 0.5f, cy - s * 0.92f);
  D2D1_POINT_2F b = D2D1::Point2F(cx - dir * s * 0.5f, cy + s * 0.92f);
  rt->DrawLine(a, tip, brush, 1.9f, round_stroke_.Get());
  rt->DrawLine(b, tip, brush, 1.9f, round_stroke_.Get());
}

void NoorakIslandRenderer::DrawHeaderDivider(float left, float right, float y) {
  if (!dc_target_) return;
  D2D1_GRADIENT_STOP stops[3] = {{0.0f, PagingArgb(0xD8B467, 0.0f)},
                                 {0.5f, PagingArgb(0xD8B467, 0.34f)},
                                 {1.0f, PagingArgb(0xD8B467, 0.0f)}};
  Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> col;
  dc_target_->CreateGradientStopCollection(stops, 3, &col);
  Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> brush;
  dc_target_->CreateLinearGradientBrush(
      D2D1::LinearGradientBrushProperties(D2D1::Point2F(left, y), D2D1::Point2F(right, y)),
      col.Get(), &brush);
  dc_target_->DrawLine(D2D1::Point2F(left, y), D2D1::Point2F(right, y), brush.Get(), 0.85f);
}

void NoorakIslandRenderer::DrawTopSheen(float left, float right, float y) {
  if (!dc_target_ || right <= left) return;
  D2D1_GRADIENT_STOP stops[3] = {{0.0f, PagingArgb(0xFFF6DE, 0.0f)},
                                 {0.5f, PagingArgb(0xFFF6DE, 0.42f)},
                                 {1.0f, PagingArgb(0xFFF6DE, 0.0f)}};
  Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> col;
  dc_target_->CreateGradientStopCollection(stops, 3, &col);
  Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> brush;
  dc_target_->CreateLinearGradientBrush(
      D2D1::LinearGradientBrushProperties(D2D1::Point2F(left, y), D2D1::Point2F(right, y)),
      col.Get(), &brush);
  dc_target_->DrawLine(D2D1::Point2F(left, y), D2D1::Point2F(right, y), brush.Get(), 1.0f);
}

// Recessed inner card giving long Arabic reading text layered depth.
void NoorakIslandRenderer::DrawReadingWell(const D2D1_RECT_F& rc, bool is_dark) {
  if (!dc_target_) return;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> fill;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> border;
  dc_target_->CreateSolidColorBrush(
      PagingArgb(is_dark ? 0x020806 : 0x0E2620, is_dark ? 0.34f : 0.05f), &fill);
  dc_target_->CreateSolidColorBrush(
      PagingArgb(0xD8B467, is_dark ? 0.20f : 0.26f), &border);
  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(rc, 13.0f, 13.0f);
  dc_target_->FillRoundedRectangle(rr, fill.Get());
  dc_target_->DrawRoundedRectangle(rr, border.Get(), 0.85f);
}

// Pill backdrop uniting the two pager arrows and the "1 / N" counter.
void NoorakIslandRenderer::DrawPagerTrack(const D2D1_RECT_F& rc, bool is_dark) {
  if (!dc_target_) return;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> fill;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> border;
  dc_target_->CreateSolidColorBrush(
      PagingArgb(is_dark ? 0x0D2720 : 0xE6DFCD, is_dark ? 0.85f : 0.80f), &fill);
  dc_target_->CreateSolidColorBrush(PagingArgb(0xD8B467, 0.36f), &border);
  const float r = (rc.bottom - rc.top) * 0.5f;
  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(rc, r, r);
  dc_target_->FillRoundedRectangle(rr, fill.Get());
  dc_target_->DrawRoundedRectangle(rr, border.Get(), 0.85f);
}

}  // namespace noorak
