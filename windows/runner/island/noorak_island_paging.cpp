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
constexpr float kPagerBtn = 24.0f;
constexpr int kMaxDots = 7;
}  // namespace

// Lays out |text| with DirectWrite, splits it into pages made of WHOLE lines that fit
// inside |rc|, and draws only |page| (clipped) so no line is ever cut in half.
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
    if (page_h > 0.0f && page_h + lm.height > height + 0.5f) {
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
  D2D1_RECT_F clip = D2D1::RectF(rc.left, rc.top, rc.right,
                                 rc.top + (std::min)(height, heights[p]) + 1.0f);
  dc_target_->PushAxisAlignedClip(clip, D2D1_ANTIALIAS_MODE_ALIASED);
  dc_target_->DrawTextLayout(D2D1::Point2F(rc.left, rc.top - starts[p]),
                             layout.Get(), brush);
  dc_target_->PopAxisAlignedClip();
}

// Adds Previous / Next chevron buttons at the two ends of |rc| following reading order.
void NoorakIslandRenderer::AddPagerButtons(const D2D1_RECT_F& rc, bool is_rtl,
                                           int page,
                                           std::vector<IslandButtonHitbox>* out) {
  if (!out || last_page_count_ <= 1) return;
  const float cy = (rc.top + rc.bottom) * 0.5f;
  const float top = cy - kPagerBtn * 0.5f;
  const float prev_x = is_rtl ? (rc.right - kPagerBtn) : rc.left;
  const float next_x = is_rtl ? rc.left : (rc.right - kPagerBtn);
  IslandButtonHitbox prev{D2D1::RectF(prev_x, top, prev_x + kPagerBtn, top + kPagerBtn),
                          "page_prev", L"", false, false, true,
                          is_rtl ? kIconChevronRight : kIconChevronLeft, page <= 0};
  IslandButtonHitbox next{D2D1::RectF(next_x, top, next_x + kPagerBtn, top + kPagerBtn),
                          "page_next", L"", false, false, true,
                          is_rtl ? kIconChevronLeft : kIconChevronRight,
                          page >= last_page_count_ - 1};
  out->push_back(prev);
  out->push_back(next);
}

// Draws elegant page dots (active page = gold capsule) or a compact "2/9" label.
void NoorakIslandRenderer::DrawPagerIndicator(const D2D1_RECT_F& rc, bool is_rtl,
                                              int page, ID2D1Brush* active_brush) {
  if (last_page_count_ <= 1 || !dc_target_) return;
  const float left = rc.left + kPagerBtn + 4.0f;
  const float right = rc.right - kPagerBtn - 4.0f;
  const float cy = (rc.top + rc.bottom) * 0.5f;
  const int count = last_page_count_;

  if (count > kMaxDots) {
    std::wstring label = std::to_wstring(page + 1) + L"/" + std::to_wstring(count);
    if (button_format_) {
      dc_target_->DrawTextW(label.c_str(), static_cast<UINT32>(label.size()),
                            button_format_.Get(), D2D1::RectF(left, rc.top, right, rc.bottom),
                            active_brush);
    }
    return;
  }

  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> idle;
  dc_target_->CreateSolidColorBrush(PagingArgb(0xD8B467, 0.32f), &idle);
  const float dot = 5.0f, active_w = 13.0f, gap = 4.0f;
  const float total = active_w + (count - 1) * (dot + gap);
  float x = (left + right) * 0.5f - total * 0.5f;
  for (int i = 0; i < count; ++i) {
    const int logical = is_rtl ? (count - 1 - i) : i;
    const bool active = logical == page;
    const float w = active ? active_w : dot;
    dc_target_->FillRoundedRectangle(
        D2D1::RoundedRect(D2D1::RectF(x, cy - dot * 0.5f, x + w, cy + dot * 0.5f),
                          dot * 0.5f, dot * 0.5f),
        active ? active_brush : idle.Get());
    x += w + gap;
  }
}

void NoorakIslandRenderer::DrawChevron(ID2D1RenderTarget* rt, float cx, float cy,
                                       bool points_left, ID2D1Brush* brush) {
  const float s = 3.8f;
  const float dir = points_left ? -1.0f : 1.0f;
  D2D1_POINT_2F tip = D2D1::Point2F(cx + dir * s * 0.55f, cy);
  D2D1_POINT_2F a = D2D1::Point2F(cx - dir * s * 0.55f, cy - s);
  D2D1_POINT_2F b = D2D1::Point2F(cx - dir * s * 0.55f, cy + s);
  rt->DrawLine(a, tip, brush, 1.7f, round_stroke_.Get());
  rt->DrawLine(b, tip, brush, 1.7f, round_stroke_.Get());
}

// Hairline gold divider that fades out at both ends.
void NoorakIslandRenderer::DrawHeaderDivider(float left, float right, float y) {
  if (!dc_target_) return;
  D2D1_GRADIENT_STOP stops[3] = {{0.0f, PagingArgb(0xD8B467, 0.0f)},
                                 {0.5f, PagingArgb(0xD8B467, 0.30f)},
                                 {1.0f, PagingArgb(0xD8B467, 0.0f)}};
  Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> col;
  dc_target_->CreateGradientStopCollection(stops, 3, &col);
  Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> brush;
  dc_target_->CreateLinearGradientBrush(
      D2D1::LinearGradientBrushProperties(D2D1::Point2F(left, y), D2D1::Point2F(right, y)),
      col.Get(), &brush);
  dc_target_->DrawLine(D2D1::Point2F(left, y), D2D1::Point2F(right, y), brush.Get(), 0.8f);
}

// Very subtle top-edge sheen giving the capsule crisp structural depth (no glow).
void NoorakIslandRenderer::DrawTopSheen(float left, float right, float y) {
  if (!dc_target_ || right <= left) return;
  D2D1_GRADIENT_STOP stops[3] = {{0.0f, PagingArgb(0xF3DFA8, 0.0f)},
                                 {0.5f, PagingArgb(0xF3DFA8, 0.38f)},
                                 {1.0f, PagingArgb(0xF3DFA8, 0.0f)}};
  Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> col;
  dc_target_->CreateGradientStopCollection(stops, 3, &col);
  Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> brush;
  dc_target_->CreateLinearGradientBrush(
      D2D1::LinearGradientBrushProperties(D2D1::Point2F(left, y), D2D1::Point2F(right, y)),
      col.Get(), &brush);
  dc_target_->DrawLine(D2D1::Point2F(left, y), D2D1::Point2F(right, y), brush.Get(), 1.0f);
}

}  // namespace noorak
