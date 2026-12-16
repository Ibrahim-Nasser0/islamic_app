#include "noorak_island_renderer.h"

#include <algorithm>
#include <cmath>

namespace noorak {

void NoorakIslandRenderer::DrawRubElHizb(float cx, float cy, float radius,
                                         uint32_t hex, float alpha) {
  D2D1_RECT_F sq = D2D1::RectF(cx - radius, cy - radius, cx + radius, cy + radius);
  dc_target_->DrawRectangle(sq, Brush(hex, alpha), 1.3f);
  D2D1_MATRIX_3X2_F prev;
  dc_target_->GetTransform(&prev);
  dc_target_->SetTransform(D2D1::Matrix3x2F::Rotation(45.0f, D2D1::Point2F(cx, cy)) * prev);
  dc_target_->DrawRectangle(sq, Brush(hex, alpha), 1.3f);
  dc_target_->SetTransform(prev);
}

void NoorakIslandRenderer::DrawEqualizer(float left, float cy, float scale,
                                         float phase, uint32_t hex) {
  auto* b = Brush(hex, 1.0f);
  for (int i = 0; i < 4; ++i) {
    float h = 5.0f + 9.0f * (0.5f + 0.5f * std::sin(phase * 4.5f + i * 1.1f));
    float x = left + i * 5.0f * scale;
    dc_target_->FillRoundedRectangle(
        D2D1::RoundedRect(D2D1::RectF(x, cy - h * 0.5f, x + 3.0f, cy + h * 0.5f),
                          1.5f, 1.5f),
        b);
  }
}

void NoorakIslandRenderer::DrawCornerBrackets(const D2D1_RECT_F& rc,
                                              uint32_t hex, float alpha) {
  const float m = 4.5f, len = 6.0f;
  if (rc.right - rc.left < 36.0f || rc.bottom - rc.top < 24.0f) return;
  auto* b = Brush(hex, alpha);
  auto corner = [&](float x, float y, float dx, float dy) {
    dc_target_->DrawLine(D2D1::Point2F(x, y), D2D1::Point2F(x + dx, y), b, 0.85f, round_stroke_.Get());
    dc_target_->DrawLine(D2D1::Point2F(x, y), D2D1::Point2F(x, y + dy), b, 0.85f, round_stroke_.Get());
  };
  corner(rc.left + m, rc.top + m, len, len);
  corner(rc.right - m, rc.top + m, -len, len);
  corner(rc.left + m, rc.bottom - m, len, -len);
  corner(rc.right - m, rc.bottom - m, -len, -len);
}

void NoorakIslandRenderer::DrawProgressTrack(float left, float right, float y,
                                             float ratio, bool is_rtl,
                                             uint32_t fill_hex) {
  if (right <= left + 8.0f) return;
  dc_target_->FillRoundedRectangle(
      D2D1::RoundedRect(D2D1::RectF(left, y, right, y + 2.2f), 1.1f, 1.1f),
      Brush(0xD8B467, 0.16f));
  const float fill_w = (right - left) * (std::max)(0.03f, (std::min)(1.0f, ratio));
  D2D1_RECT_F fill = is_rtl ? D2D1::RectF(right - fill_w, y, right, y + 2.2f)
                            : D2D1::RectF(left, y, left + fill_w, y + 2.2f);
  dc_target_->FillRoundedRectangle(D2D1::RoundedRect(fill, 1.1f, 1.1f),
                                   Brush(fill_hex, 0.92f));
}

void NoorakIslandRenderer::DrawChronoPill(const D2D1_RECT_F& rc,
                                          const std::wstring& countdown,
                                          bool is_dark, bool pre_adhan) {
  const float r = (rc.bottom - rc.top) * 0.5f;
  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(rc, r, r);
  dc_target_->FillRoundedRectangle(
      rr, Brush(is_dark ? 0x030C09 : 0xEFE7D4, is_dark ? 0.72f : 0.92f));
  dc_target_->DrawRoundedRectangle(
      rr, Brush(pre_adhan ? 0xF59E0B : 0xD8B467, pre_adhan ? 0.78f : 0.36f),
      0.85f);
  if (!dwrite_factory_ || !chrono_format_ || countdown.empty()) return;

  const uint32_t txt_hex = pre_adhan ? 0xF59E0B : (is_dark ? 0xF7E8C6 : 0x11362C);
  Microsoft::WRL::ComPtr<IDWriteTextLayout> layout;
  if (SUCCEEDED(dwrite_factory_->CreateTextLayout(
          countdown.c_str(), static_cast<UINT32>(countdown.size()),
          chrono_format_.Get(), (std::max)(10.0f, rc.right - rc.left),
          (std::max)(10.0f, rc.bottom - rc.top), &layout))) {
    if (tabular_typography_) {
      layout->SetTypography(tabular_typography_.Get(),
                            {0, static_cast<UINT32>(countdown.size())});
    }
    dc_target_->DrawTextLayout(D2D1::Point2F(rc.left, rc.top), layout.Get(),
                               Brush(txt_hex, 1.0f));
  } else {
    dc_target_->DrawTextW(countdown.c_str(), static_cast<UINT32>(countdown.size()),
                          chrono_format_.Get(), rc, Brush(txt_hex, 1.0f));
  }
}

void NoorakIslandRenderer::DrawButton(const IslandButtonHitbox& btn,
                                      bool hovered, bool is_dark) {
  if (btn.is_icon_only) {
    hovered = hovered && !btn.is_disabled;
    const float dim = btn.is_disabled ? 0.35f : 1.0f;
    float cx = (btn.rect.left + btn.rect.right) * 0.5f;
    float cy = (btn.rect.top + btn.rect.bottom) * 0.5f;
    float rx = (btn.rect.right - btn.rect.left) * 0.5f;
    D2D1_ELLIPSE el = D2D1::Ellipse(D2D1::Point2F(cx, cy), rx, rx);
    dc_target_->FillEllipse(
        el, Brush(is_dark ? 0x14332B : 0xE6DFCE, (hovered ? 0.96f : 0.68f) * dim));
    dc_target_->DrawEllipse(el, Brush(0xD8B467, (hovered ? 0.88f : 0.38f) * dim),
                            hovered ? 1.05f : 0.8f);
    const uint32_t glyph_hex = is_dark ? 0xD8B467 : 0x9C782B;
    if (btn.icon_kind == kIconRub) {
      DrawRubElHizb(cx, cy, 4.1f, glyph_hex, dim);
    } else {
      DrawChevron(cx, cy, btn.icon_kind, glyph_hex, dim);
    }
    return;
  }

  uint32_t bg_hex = btn.is_danger
                        ? 0xB91C1C
                        : (btn.is_primary ? 0x1A5243 : (is_dark ? 0x153029 : 0xE3DCCB));
  float bg_alpha = hovered ? 0.96f : (btn.is_primary || btn.is_danger ? 0.88f : 0.72f);
  const float r = (std::min)(11.5f, (btn.rect.bottom - btn.rect.top) * 0.5f);
  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(btn.rect, r, r);
  dc_target_->FillRoundedRectangle(rr, Brush(bg_hex, bg_alpha));
  dc_target_->DrawRoundedRectangle(
      rr, Brush(0xD8B467, hovered ? 0.85f : (btn.is_primary ? 0.52f : 0.34f)), 0.85f);
  if (button_format_ && !btn.label.empty()) {
    uint32_t txt_hex = (btn.is_primary || btn.is_danger || is_dark) ? 0xFAF6EB : 0x0E2620;
    dc_target_->DrawTextW(btn.label.c_str(), static_cast<UINT32>(btn.label.size()),
                          button_format_.Get(), btn.rect, Brush(txt_hex, 1.0f));
  }
}

}  // namespace noorak
