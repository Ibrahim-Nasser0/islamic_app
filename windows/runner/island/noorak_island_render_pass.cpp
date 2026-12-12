#include "noorak_island_renderer.h"

#include <algorithm>

namespace noorak {

void NoorakIslandRenderer::Render(
    HDC hdc, int pixel_width, int pixel_height, float dpi_scale,
    float anim_phase, IslandVisualState visual_state, const IslandModel& model,
    int hovered_button_index, std::vector<IslandButtonHitbox>* out_buttons) {
  if (!dc_target_ || !out_buttons) return;
  out_buttons->clear();

  RECT bind_rc = {0, 0, pixel_width, pixel_height};
  if (FAILED(dc_target_->BindDC(hdc, &bind_rc))) return;

  dc_target_->BeginDraw();
  dc_target_->SetTransform(D2D1::Matrix3x2F::Scale(dpi_scale, dpi_scale));
  dc_target_->Clear(D2D1::ColorF(0, 0, 0, 0));

  const float w = static_cast<float>(pixel_width) / dpi_scale;
  const float h = static_cast<float>(pixel_height) / dpi_scale;
  const float pad = 9.0f, card_w = (std::max)(36.0f, w - 18.0f), card_h = (std::max)(24.0f, h - 18.0f);
  const float radius = (visual_state == IslandVisualState::kCompact ||
                        visual_state == IslandVisualState::kMiniOrb) ? (card_h * 0.5f) : 21.0f;

  for (int i = 0; i < 4; ++i) {
    float expand = static_cast<float>(4 - i) * 1.35f;
    float alpha = model.is_dark ? (0.085f - i * 0.017f) : (0.048f - i * 0.010f);
    dc_target_->FillRoundedRectangle(
        D2D1::RoundedRect(D2D1::RectF(pad - expand * 0.45f, pad + 1.4f,
                                      pad + card_w + expand * 0.45f, pad + card_h + expand + 1.4f),
                          radius + 2.0f, radius + 2.0f),
        Brush(0x000000, alpha));
  }

  D2D1_ROUNDED_RECT card_rr = D2D1::RoundedRect(
      D2D1::RectF(pad, pad, pad + card_w, pad + card_h), radius, radius);
  if (auto* bg = EnsureCardBgBrush(pad, card_w, card_h, model.is_dark)) {
    dc_target_->FillRoundedRectangle(card_rr, bg);
  }

  const uint32_t gold_hex = model.is_dark ? 0xD8B467 : 0xB8913E;
  const uint32_t primary_hex = model.is_dark ? 0xF7F1E3 : 0x0E2620;
  const uint32_t muted_hex = model.is_dark ? 0xB5C6BE : 0x4C625B;
  const uint32_t border_hex = model.pre_adhan_active ? 0xF59E0B : 0xD8B467;
  const float border_alpha =
      (visual_state == IslandVisualState::kMiniOrb && hovered_button_index == 0)
          ? 0.88f
          : (model.pre_adhan_active ? 0.72f : (model.is_dark ? 0.48f : 0.42f));

  dc_target_->DrawRoundedRectangle(
      D2D1::RoundedRect(D2D1::RectF(pad + 1.0f, pad + 1.0f, pad + card_w - 1.0f, pad + card_h - 1.0f),
                        (std::max)(4.0f, radius - 1.0f), (std::max)(4.0f, radius - 1.0f)),
      Brush(0xFFFFFF, model.is_dark ? 0.07f : 0.50f), 0.8f);
  dc_target_->DrawRoundedRectangle(card_rr, Brush(border_hex, border_alpha), 0.95f);
  if (visual_state != IslandVisualState::kMiniOrb) {
    DrawTopSheen(pad + radius, pad + card_w - radius, pad + 1.0f);
  }

  const auto align = model.is_rtl ? DWRITE_TEXT_ALIGNMENT_TRAILING : DWRITE_TEXT_ALIGNMENT_LEADING;
  const auto dir = model.is_rtl ? DWRITE_READING_DIRECTION_RIGHT_TO_LEFT
                                : DWRITE_READING_DIRECTION_LEFT_TO_RIGHT;
  for (auto* fmt : {title_format_.Get(), subtitle_format_.Get(), sacred_body_format_.Get()}) {
    if (fmt) {
      fmt->SetTextAlignment(align);
      fmt->SetReadingDirection(dir);
    }
  }

  const float inner_l = pad + 13.0f;
  const float inner_r = pad + card_w - 13.0f;
  bool has_pager = false;
  D2D1_RECT_F pager_rc = D2D1::RectF(0, 0, 0, 0);
  last_page_count_ = 1;

  if (visual_state == IslandVisualState::kMiniOrb) {
    float cx = pad + card_w * 0.5f, cy = pad + card_h * 0.5f;
    dc_target_->DrawEllipse(
        D2D1::Ellipse(D2D1::Point2F(cx, cy), card_w * 0.36f, card_h * 0.36f),
        Brush(0xD8B467, 0.25f), 0.8f);
    if (model.audio_playing) {
      DrawEqualizer(cx - 9.0f, cy, 1.0f, anim_phase, gold_hex);
    } else {
      DrawRubElHizb(cx, cy, 7.8f, gold_hex);
    }
    out_buttons->push_back({D2D1::RectF(pad, pad, pad + card_w, pad + card_h),
                            "toggle_mini_island", L"", false, false, true, kIconRub});
    dc_target_->EndDraw();
    return;
  }

  if (visual_state == IslandVisualState::kCompact) {
    const float cy = pad + card_h * 0.5f - 0.8f;
    const float btn_sz = 22.0f;
    const float mini_x = model.is_rtl ? inner_l : (inner_r - btn_sz);
    const float exp_x = model.is_rtl ? (mini_x + btn_sz + 4.0f) : (mini_x - btn_sz - 4.0f);
    out_buttons->push_back({D2D1::RectF(mini_x, cy - btn_sz * 0.5f, mini_x + btn_sz, cy + btn_sz * 0.5f),
                            "toggle_mini_island", L"", false, false, true, kIconRub});
    out_buttons->push_back({D2D1::RectF(exp_x, cy - btn_sz * 0.5f, exp_x + btn_sz, cy + btn_sz * 0.5f),
                            "toggle_expand_island", L"", false, false, true, kIconChevronDown});

    const float chrono_w = 82.0f, chrono_h = 22.0f;
    const float chrono_x = model.is_rtl ? (exp_x + btn_sz + 6.0f) : (exp_x - chrono_w - 6.0f);
    DrawChronoPill(D2D1::RectF(chrono_x, cy - chrono_h * 0.5f, chrono_x + chrono_w, cy + chrono_h * 0.5f),
                   model.countdown, model.is_dark, model.pre_adhan_active);

    const float emblem_x = model.is_rtl ? (inner_r - 7.0f) : (inner_l + 7.0f);
    if (model.audio_playing) {
      DrawEqualizer(model.is_rtl ? (inner_r - 19.0f) : inner_l, cy, 0.88f, anim_phase, gold_hex);
    } else {
      DrawRubElHizb(emblem_x, cy, 5.6f, model.pre_adhan_active ? 0xF59E0B : gold_hex);
    }

    std::wstring label = (model.audio_playing && !model.audio_title.empty())
                             ? model.audio_title
                             : model.prayer_name;
    if (!model.audio_playing && !model.time_text.empty()) {
      label += L" \u2022 " + model.time_text;
    }
    D2D1_RECT_F text_rc = model.is_rtl
                              ? D2D1::RectF(chrono_x + chrono_w + 8.0f, pad, inner_r - 21.0f, pad + card_h - 3.0f)
                              : D2D1::RectF(inner_l + 21.0f, pad, chrono_x - 8.0f, pad + card_h - 3.0f);
    if (text_rc.right > text_rc.left + 12.0f) {
      dc_target_->DrawTextW(label.c_str(), static_cast<UINT32>(label.size()),
                            title_format_.Get(), text_rc,
                            Brush(model.pre_adhan_active ? 0xF59E0B : primary_hex));
    }
    float bar_l = pad + radius * 0.85f, bar_r = pad + card_w - radius * 0.85f;
    if (bar_r > bar_l + 20.0f) {
      DrawProgressTrack(bar_l, bar_r, pad + card_h - 4.4f, model.progress,
                        model.is_rtl, model.pre_adhan_active ? 0xF59E0B : gold_hex);
    }
  } else if (visual_state == IslandVisualState::kExpandedDeck) {
    RenderExpandedDeck(pad, card_w, card_h, inner_l, inner_r, anim_phase, model,
                       out_buttons, &has_pager, &pager_rc);
  } else if (visual_state == IslandVisualState::kAlert) {
    const float icon_x = model.is_rtl ? (inner_r - 8.0f) : (inner_l + 8.0f);
    if (model.alert_type == "adhan") {
      DrawEqualizer(model.is_rtl ? (inner_r - 22.0f) : inner_l, pad + 24.0f, 1.0f, anim_phase, gold_hex);
    } else {
      DrawRubElHizb(icon_x, pad + 21.0f, 6.4f, gold_hex);
    }
    const bool is_spiritual = (model.alert_type == "hadith" || model.alert_type == "wird");
    D2D1_RECT_F title_rc = model.is_rtl
                               ? D2D1::RectF(inner_l, pad + 8.0f, inner_r - 26.0f, pad + 32.0f)
                               : D2D1::RectF(inner_l + 26.0f, pad + 8.0f, inner_r, pad + 32.0f);
    dc_target_->DrawTextW(model.alert_title.c_str(), static_cast<UINT32>(model.alert_title.size()),
                          title_format_.Get(), title_rc,
                          Brush(is_spiritual ? gold_hex : primary_hex));
    const float btn_y = pad + card_h - 35.0f;
    if (is_spiritual) {
      DrawHeaderDivider(inner_l, inner_r, pad + 38.0f);
      D2D1_RECT_F well = D2D1::RectF(inner_l, pad + 44.0f, inner_r, btn_y - 8.0f);
      DrawReadingWell(well, model.is_dark);
      DrawPagedBody(model.alert_subtitle,
                    D2D1::RectF(well.left + 12.0f, well.top + 7.0f, well.right - 12.0f, well.bottom - 6.0f),
                    model.body_page, model.is_rtl, primary_hex);
    } else {
      D2D1_RECT_F sub = model.is_rtl ? D2D1::RectF(inner_l, pad + 32.0f, inner_r - 26.0f, pad + 56.0f)
                                     : D2D1::RectF(inner_l + 26.0f, pad + 32.0f, inner_r, pad + 56.0f);
      dc_target_->DrawTextW(model.alert_subtitle.c_str(), static_cast<UINT32>(model.alert_subtitle.size()),
                            subtitle_format_.Get(), sub, Brush(muted_hex));
    }
    float act_l = inner_l, act_r = inner_r;
    if (last_page_count_ > 1) {
      const float pw = 104.0f;
      pager_rc = model.is_rtl ? D2D1::RectF(inner_l, btn_y, inner_l + pw, btn_y + 25.0f)
                              : D2D1::RectF(inner_r - pw, btn_y, inner_r, btn_y + 25.0f);
      has_pager = true;
      DrawPagerTrack(pager_rc, model.is_dark);
      AddPagerButtons(pager_rc, model.is_rtl, model.body_page, out_buttons);
      if (model.is_rtl) act_l += pw + 8.0f; else act_r -= pw + 8.0f;
    }
    const bool has_p = !model.primary_action.empty() && !model.primary_label.empty();
    const bool has_s = !model.secondary_action.empty() && !model.secondary_label.empty();
    if (has_p && has_s) {
      float half = (act_r - act_l - 8.0f) * 0.5f;
      out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 25.0f),
                              model.secondary_action, model.secondary_label});
      out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 25.0f),
                              model.primary_action, model.primary_label, true, model.primary_action == "stop_adhan"});
    } else if (has_p) {
      out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_r, btn_y + 25.0f),
                              model.primary_action, model.primary_label, true, model.primary_action == "stop_adhan"});
    }
  }

  for (size_t i = 0; i < out_buttons->size(); ++i) {
    DrawButton((*out_buttons)[i], static_cast<int>(i) == hovered_button_index, model.is_dark);
  }
  if (has_pager) {
    DrawPagerIndicator(pager_rc, model.is_rtl, model.body_page, gold_hex);
  }
  dc_target_->EndDraw();
}

}  // namespace noorak
