#include "noorak_island_renderer.h"

#include <algorithm>
#include <cmath>
#include <vector>

namespace noorak {

namespace {
constexpr float kPagerBtn = 24.0f;
}  // namespace

void NoorakIslandRenderer::DrawPagedBody(const std::wstring& text,
                                         const D2D1_RECT_F& rc, int page,
                                         bool is_rtl, uint32_t color_hex) {
  last_page_count_ = 1;
  if (text.empty() || !dwrite_factory_ || !sacred_body_format_ || !dc_target_) return;
  const float width = (std::max)(16.0f, rc.right - rc.left);
  const float height = (std::max)(16.0f, rc.bottom - rc.top);

  const bool cache_hit =
      cached_body_layout_ && text == cached_body_text_ &&
      std::fabs(width - cached_body_w_) < 0.5f &&
      std::fabs(height - cached_body_h_) < 0.5f && is_rtl == cached_body_rtl_;

  if (!cache_hit) {
    cached_body_layout_.Reset();
    cached_page_starts_.clear();
    cached_page_heights_.clear();

    if (FAILED(dwrite_factory_->CreateTextLayout(
            text.c_str(), static_cast<UINT32>(text.size()),
            sacred_body_format_.Get(), width, 4096.0f, &cached_body_layout_))) {
      return;
    }
    UINT32 line_count = 0;
    cached_body_layout_->GetLineMetrics(nullptr, 0, &line_count);
    std::vector<DWRITE_LINE_METRICS> lines(line_count);
    if (line_count == 0 ||
        FAILED(cached_body_layout_->GetLineMetrics(lines.data(), line_count,
                                                   &line_count))) {
      dc_target_->DrawTextW(text.c_str(), static_cast<UINT32>(text.size()),
                            sacred_body_format_.Get(), rc, Brush(color_hex));
      return;
    }

    cached_page_starts_.push_back(0.0f);
    float y = 0.0f, page_h = 0.0f;
    for (const auto& lm : lines) {
      if (page_h > 0.0f && page_h + lm.height > height + 1.5f) {
        cached_page_heights_.push_back(page_h);
        cached_page_starts_.push_back(y);
        page_h = 0.0f;
      }
      page_h += lm.height;
      y += lm.height;
    }
    cached_page_heights_.push_back(page_h);
    cached_body_text_ = text;
    cached_body_w_ = width;
    cached_body_h_ = height;
    cached_body_rtl_ = is_rtl;
  }

  if (cached_page_starts_.empty()) return;
  last_page_count_ = static_cast<int>(cached_page_starts_.size());
  const int p = (std::max)(0, (std::min)(page, last_page_count_ - 1));
  D2D1_RECT_F clip = D2D1::RectF(
      rc.left - 2.0f, rc.top - 3.0f, rc.right + 2.0f,
      rc.top + (std::min)(height, cached_page_heights_[p]) + 3.5f);
  if (clip.right <= clip.left || clip.bottom <= clip.top) return;

  dc_target_->PushAxisAlignedClip(clip, D2D1_ANTIALIAS_MODE_ALIASED);
  dc_target_->DrawTextLayout(
      D2D1::Point2F(rc.left, rc.top - cached_page_starts_[p]),
      cached_body_layout_.Get(), Brush(color_hex));
  dc_target_->PopAxisAlignedClip();
}

void NoorakIslandRenderer::AddPagerButtons(
    const D2D1_RECT_F& rc, bool is_rtl, int page,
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

void NoorakIslandRenderer::DrawPagerIndicator(const D2D1_RECT_F& rc, bool,
                                              int page, uint32_t color_hex) {
  if (last_page_count_ <= 1 || !dc_target_ || !button_format_) return;
  const float left = rc.left + kPagerBtn + 2.0f;
  const float right = rc.right - kPagerBtn - 2.0f;
  const int p = (std::max)(0, (std::min)(page, last_page_count_ - 1));
  std::wstring label =
      std::to_wstring(p + 1) + L" / " + std::to_wstring(last_page_count_);
  dc_target_->DrawTextW(label.c_str(), static_cast<UINT32>(label.size()),
                        button_format_.Get(),
                        D2D1::RectF(left, rc.top, right, rc.bottom),
                        Brush(color_hex));
}

void NoorakIslandRenderer::DrawChevron(float cx, float cy, int icon_kind,
                                       uint32_t hex, float alpha) {
  const float s = 4.2f;
  auto* b = Brush(hex, alpha);
  if (icon_kind == kIconChevronUp || icon_kind == kIconChevronDown) {
    const float dy = (icon_kind == kIconChevronUp) ? -1.0f : 1.0f;
    D2D1_POINT_2F tip = D2D1::Point2F(cx, cy + dy * s * 0.5f);
    D2D1_POINT_2F a = D2D1::Point2F(cx - s * 0.92f, cy - dy * s * 0.45f);
    D2D1_POINT_2F c = D2D1::Point2F(cx + s * 0.92f, cy - dy * s * 0.45f);
    dc_target_->DrawLine(a, tip, b, 1.75f, round_stroke_.Get());
    dc_target_->DrawLine(c, tip, b, 1.75f, round_stroke_.Get());
    return;
  }
  const float dir = (icon_kind == kIconChevronLeft) ? -1.0f : 1.0f;
  D2D1_POINT_2F tip = D2D1::Point2F(cx + dir * s * 0.5f, cy);
  D2D1_POINT_2F a = D2D1::Point2F(cx - dir * s * 0.5f, cy - s * 0.92f);
  D2D1_POINT_2F c = D2D1::Point2F(cx - dir * s * 0.5f, cy + s * 0.92f);
  dc_target_->DrawLine(a, tip, b, 1.75f, round_stroke_.Get());
  dc_target_->DrawLine(c, tip, b, 1.75f, round_stroke_.Get());
}

void NoorakIslandRenderer::DrawHeaderDivider(float left, float right, float y) {
  if (!dc_target_ || right <= left) return;
  dc_target_->DrawLine(D2D1::Point2F(left, y), D2D1::Point2F(right, y),
                       Brush(0xD8B467, 0.22f), 0.85f);
}

void NoorakIslandRenderer::DrawTopSheen(float left, float right, float y) {
  if (!dc_target_ || right <= left) return;
  const float mid_l = left + (right - left) * 0.15f;
  const float mid_r = right - (right - left) * 0.15f;
  dc_target_->DrawLine(D2D1::Point2F(mid_l, y), D2D1::Point2F(mid_r, y),
                       Brush(0xFFF6DE, 0.26f), 0.9f);
}

void NoorakIslandRenderer::DrawReadingWell(const D2D1_RECT_F& rc, bool is_dark) {
  if (!dc_target_ || rc.right <= rc.left || rc.bottom <= rc.top) return;
  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(rc, 13.0f, 13.0f);
  dc_target_->FillRoundedRectangle(
      rr, Brush(is_dark ? 0x020806 : 0x0E2620, is_dark ? 0.38f : 0.05f));
  dc_target_->DrawRoundedRectangle(
      rr, Brush(0xD8B467, is_dark ? 0.22f : 0.28f), 0.85f);
  DrawCornerBrackets(rc, 0xD8B467, is_dark ? 0.22f : 0.28f);
}

void NoorakIslandRenderer::DrawPagerTrack(const D2D1_RECT_F& rc, bool is_dark) {
  if (!dc_target_ || rc.right <= rc.left) return;
  const float r = (rc.bottom - rc.top) * 0.5f;
  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(rc, r, r);
  dc_target_->FillRoundedRectangle(
      rr, Brush(is_dark ? 0x0D2720 : 0xE6DFCD, is_dark ? 0.85f : 0.82f));
  dc_target_->DrawRoundedRectangle(rr, Brush(0xD8B467, 0.35f), 0.85f);
}

}  // namespace noorak
