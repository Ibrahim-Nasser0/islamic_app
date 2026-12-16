#include "noorak_island_renderer.h"

#include <algorithm>
#include <string>
#include <utility>

namespace noorak {

void NoorakIslandRenderer::RenderExpandedDeck(
    float pad, float card_w, float card_h, float inner_l, float inner_r,
    float anim_phase, const IslandModel& model,
    std::vector<IslandButtonHitbox>* out_buttons, bool* out_has_pager,
    D2D1_RECT_F* out_pager_rc) {
  *out_has_pager = false;
  if (inner_r - inner_l < 200.0f || card_h < 120.0f) return;

  const uint32_t gold_hex = model.is_dark ? 0xD8B467 : 0xB8913E;
  const uint32_t primary_hex = model.is_dark ? 0xF7F1E3 : 0x0E2620;
  const uint32_t muted_hex = model.is_dark ? 0xB5C6BE : 0x4C625B;

  const float btn_sz = 22.0f, crown_cy = pad + 18.0f;
  const float mini_x = model.is_rtl ? inner_l : (inner_r - btn_sz);
  const float fold_x = model.is_rtl ? (mini_x + btn_sz + 4.0f) : (mini_x - btn_sz - 4.0f);
  out_buttons->push_back({D2D1::RectF(mini_x, crown_cy - 11.0f, mini_x + btn_sz, crown_cy + 11.0f),
                          "toggle_mini_island", L"", false, false, true, kIconRub});
  out_buttons->push_back({D2D1::RectF(fold_x, crown_cy - 11.0f, fold_x + btn_sz, crown_cy + 11.0f),
                          "toggle_expand_island", L"", false, false, true, kIconChevronUp});
  const float chrono_w = 84.0f;
  const float chrono_x = model.is_rtl ? (fold_x + btn_sz + 6.0f) : (fold_x - chrono_w - 6.0f);
  DrawChronoPill(D2D1::RectF(chrono_x, crown_cy - 11.0f, chrono_x + chrono_w, crown_cy + 11.0f),
                 model.countdown, model.is_dark, model.pre_adhan_active);

  const float emblem_x = model.is_rtl ? (inner_r - 7.0f) : (inner_l + 7.0f);
  if (model.audio_playing) {
    DrawEqualizer(model.is_rtl ? (inner_r - 19.0f) : inner_l, crown_cy, 0.9f, anim_phase, gold_hex);
  } else {
    DrawRubElHizb(emblem_x, crown_cy, 5.6f, model.pre_adhan_active ? 0xF59E0B : gold_hex);
  }

  std::wstring crown_title = model.prayer_name;
  if (!model.time_text.empty()) crown_title += L" \u2022 " + model.time_text;
  if (model.pre_adhan_active) {
    crown_title += model.is_rtl ? L" \u2022 \u0627\u0642\u062a\u0631\u0628 \u0627\u0644\u0623\u0630\u0627\u0646" : L" \u2022 Soon";
  } else if (!model.seasonal_banner.empty()) {
    crown_title += L" \u2022 " + model.seasonal_banner;
  }
  D2D1_RECT_F crown_rc = model.is_rtl
                             ? D2D1::RectF(chrono_x + chrono_w + 8.0f, pad + 5.0f, inner_r - 21.0f, pad + 31.0f)
                             : D2D1::RectF(inner_l + 21.0f, pad + 5.0f, chrono_x - 8.0f, pad + 31.0f);
  if (crown_rc.right > crown_rc.left + 12.0f) {
    dc_target_->DrawTextW(crown_title.c_str(), static_cast<UINT32>(crown_title.size()),
                          title_format_.Get(), crown_rc,
                          Brush(model.pre_adhan_active ? 0xF59E0B : primary_hex));
  }
  DrawProgressTrack(inner_l, inner_r, pad + 34.0f, model.progress,
                    model.is_rtl, model.pre_adhan_active ? 0xF59E0B : gold_hex);

  float cursor_y = pad + 40.5f;

  // 2. Optional Inline Live Action Strip (Audio / Post-Prayer Grace / Focus)
  const bool has_live = model.audio_playing || model.prayer_grace_active || model.focus_active;
  if (has_live && card_h >= 168.0f) {
    D2D1_RECT_F strip = D2D1::RectF(inner_l, cursor_y, inner_r, cursor_y + 24.0f);
    dc_target_->FillRoundedRectangle(D2D1::RoundedRect(strip, 9.0f, 9.0f),
                                     Brush(model.is_dark ? 0x103028 : 0xEAE1CC, 0.78f));
    dc_target_->DrawRoundedRectangle(D2D1::RoundedRect(strip, 9.0f, 9.0f),
                                     Brush(0xD8B467, 0.32f), 0.8f);
    const float act_w = 86.0f;
    D2D1_RECT_F act_rc = model.is_rtl
                             ? D2D1::RectF(strip.left + 3.0f, strip.top + 2.0f, strip.left + 3.0f + act_w, strip.bottom - 2.0f)
                             : D2D1::RectF(strip.right - 3.0f - act_w, strip.top + 2.0f, strip.right - 3.0f, strip.bottom - 2.0f);
    D2D1_RECT_F msg_rc = model.is_rtl
                             ? D2D1::RectF(act_rc.right + 8.0f, strip.top, strip.right - 10.0f, strip.bottom)
                             : D2D1::RectF(strip.left + 10.0f, strip.top, act_rc.left - 8.0f, strip.bottom);
    if (model.audio_playing) {
      dc_target_->DrawTextW(model.audio_title.c_str(), static_cast<UINT32>(model.audio_title.size()),
                            subtitle_format_.Get(), msg_rc, Brush(gold_hex));
      out_buttons->push_back({act_rc, "audio_toggle", model.is_rtl ? L"\u23f9 \u0625\u064a\u0642\u0627\u0641" : L"\u23f9 Stop", true, true});
    } else if (model.prayer_grace_active) {
      dc_target_->DrawTextW(model.prayer_grace_title.c_str(), static_cast<UINT32>(model.prayer_grace_title.size()),
                            subtitle_format_.Get(), msg_rc, Brush(gold_hex));
      out_buttons->push_back({act_rc, "prayer_grace_done", model.prayer_grace_action_label, true, false});
    } else {
      dc_target_->DrawTextW(model.focus_label.c_str(), static_cast<UINT32>(model.focus_label.size()),
                            subtitle_format_.Get(), msg_rc, Brush(primary_hex));
      out_buttons->push_back({act_rc, "focus_toggle", model.focus_btn_label, false, true});
    }
    cursor_y += 28.0f;
  }

  // 3. Tabless Stream Header + Whisper-Quiet Stream Switcher [ ‹ • • • • › ]
  const int card = model.EffectiveStreamCard();
  const float sw_y = cursor_y + 10.0f, nav_sz = 19.0f, dots_w = 34.0f;
  const float sw_total = nav_sz * 2.0f + dots_w + 8.0f;
  const float sw_l = model.is_rtl ? inner_l : (inner_r - sw_total);
  const float sw_r = sw_l + sw_total;
  out_buttons->push_back({D2D1::RectF(sw_l, sw_y - nav_sz * 0.5f, sw_l + nav_sz, sw_y + nav_sz * 0.5f),
                          model.is_rtl ? "stream_next" : "stream_prev", L"", false, false, true, kIconChevronLeft});
  out_buttons->push_back({D2D1::RectF(sw_r - nav_sz, sw_y - nav_sz * 0.5f, sw_r, sw_y + nav_sz * 0.5f),
                          model.is_rtl ? "stream_prev" : "stream_next", L"", false, false, true, kIconChevronRight});

  float dot_x = sw_l + nav_sz + 5.0f;
  for (int i = 0; i < 4; ++i) {
    const int idx = model.is_rtl ? (3 - i) : i;
    const bool active = (idx == card);
    const float dw = active ? 9.5f : 3.6f;
    dc_target_->FillRoundedRectangle(
        D2D1::RoundedRect(D2D1::RectF(dot_x, sw_y - 1.8f, dot_x + dw, sw_y + 1.8f), 1.8f, 1.8f),
        Brush(active ? gold_hex : muted_hex, active ? 0.95f : 0.42f));
    dot_x += dw + 3.8f;
  }

  std::wstring stream_hdr;
  if (card == 0) {
    stream_hdr = model.azkar_active ? model.azkar_header
                                    : (model.is_rtl ? L"\u0623\u062a\u0645\u0645\u062a \u0623\u0630\u0643\u0627\u0631 \u0627\u0644\u0641\u062a\u0631\u0629 \u2713" : L"Period Azkar Completed \u2713");
  } else if (card == 1) {
    stream_hdr = model.wird_title.empty() ? (model.is_rtl ? L"\u0627\u0644\u0648\u0650\u0631\u062f \u0627\u0644\u0642\u0631\u0622\u0646\u064a" : L"Daily Wird") : model.wird_title;
  } else if (card == 2) {
    stream_hdr = model.hadith_title.empty() ? (model.is_rtl ? L"\u062d\u062f\u064a\u062b \u0627\u0644\u064a\u0648\u0645" : L"Daily Hadith") : model.hadith_title;
  } else {
    stream_hdr = model.is_rtl ? L"\u0627\u0644\u0645\u0633\u0628\u062d\u0629 \u0627\u0644\u0633\u0631\u064a\u0639\u0629" : L"Quick Tasbeeh";
  }
  D2D1_RECT_F shdr_rc = model.is_rtl ? D2D1::RectF(sw_r + 8.0f, cursor_y, inner_r, cursor_y + 20.0f)
                                     : D2D1::RectF(inner_l, cursor_y, sw_l - 8.0f, cursor_y + 20.0f);
  dc_target_->DrawTextW(stream_hdr.c_str(), static_cast<UINT32>(stream_hdr.size()),
                        subtitle_format_.Get(), shdr_rc, Brush(gold_hex));
  const float btn_y = pad + card_h - 31.0f;
  D2D1_RECT_F well = D2D1::RectF(inner_l, cursor_y + 22.0f, inner_r, btn_y - 6.0f);
  DrawReadingWell(well, model.is_dark);
  D2D1_RECT_F body_rc = D2D1::RectF(well.left + 12.0f, well.top + 6.0f, well.right - 12.0f, well.bottom - 5.0f);

  bool want_pager = false;
  if (card == 0) {
    if (model.azkar_active && !model.azkar_text.empty()) {
      DrawPagedBody(model.azkar_text, body_rc, model.body_page, model.is_rtl, primary_hex);
      want_pager = true;
    } else {
      std::wstring done = model.is_rtl ? L"\u062a\u0642\u0628\u0651\u0644 \u0627\u0644\u0644\u0647 \u0630\u0643\u0631\u0643 \u2022 \u0642\u0644\u0651\u0628 \u0628\u0627\u0644\u0633\u0647\u0645 \u0644\u0644\u0648\u0650\u0631\u062f \u0623\u0648 \u0627\u0644\u062d\u062f\u064a\u062b" : L"May Allah accept your Dhikr.";
      dc_target_->DrawTextW(done.c_str(), static_cast<UINT32>(done.size()), subtitle_format_.Get(), body_rc, Brush(muted_hex));
    }
  } else if (card == 1) {
    DrawPagedBody(model.wird_text, body_rc, model.body_page, model.is_rtl, primary_hex);
    want_pager = !model.wird_text.empty();
  } else if (card == 2) {
    std::wstring htxt = model.hadith_text.empty()
                            ? (model.is_rtl ? L"\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u062d\u062f\u064a\u062b \u0627\u0644\u064a\u0648\u0645..." : L"Loading daily Hadith...")
                            : model.hadith_text;
    DrawPagedBody(htxt, body_rc, model.body_page, model.is_rtl, primary_hex);
    want_pager = !model.hadith_text.empty();
  } else {
    dc_target_->DrawTextW(model.tasbeeh_formula.c_str(), static_cast<UINT32>(model.tasbeeh_formula.size()),
                          sacred_body_format_.Get(),
                          D2D1::RectF(body_rc.left, body_rc.top + 2.0f, body_rc.right, body_rc.top + 32.0f),
                          Brush(primary_hex));
    dc_target_->DrawTextW(model.tasbeeh_count_text.c_str(), static_cast<UINT32>(model.tasbeeh_count_text.size()),
                          title_format_.Get(),
                          D2D1::RectF(body_rc.left, body_rc.top + 32.0f, body_rc.right, body_rc.bottom - 6.0f),
                          Brush(gold_hex));
    DrawProgressTrack(body_rc.left, body_rc.right, well.bottom - 6.0f, model.tasbeeh_progress, model.is_rtl, gold_hex);
  }

  // 5. Contextual Footer + Multi-page [ ‹ 1 / N › ] Stepper
  float act_l = inner_l, act_r = inner_r;
  if (want_pager && last_page_count_ > 1) {
    const float pw = 100.0f;
    *out_pager_rc = model.is_rtl ? D2D1::RectF(inner_l, btn_y, inner_l + pw, btn_y + 24.0f)
                                 : D2D1::RectF(inner_r - pw, btn_y, inner_r, btn_y + 24.0f);
    *out_has_pager = true;
    DrawPagerTrack(*out_pager_rc, model.is_dark);
    AddPagerButtons(*out_pager_rc, model.is_rtl, model.body_page, out_buttons);
    if (model.is_rtl) act_l += pw + 8.0f; else act_r -= pw + 8.0f;
  }

  const float half = (act_r - act_l - 8.0f) * 0.5f;
  if (card == 0 && model.azkar_active) {
    out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 24.0f), "azkar_skip", model.azkar_skip_label});
    out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 24.0f), "dhikr_count_step", model.azkar_action_label, true});
  } else if (card == 1) {
    out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 24.0f), "open_app", model.open_app_label});
    out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 24.0f),
                            model.wird_done ? "open_app" : "wird_mark_done", model.wird_action_label, !model.wird_done});
  } else if (card == 2) {
    out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 24.0f), "open_app", model.open_app_label});
    out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 24.0f),
                            "hadith_stream_next", model.hadith_action_label.empty() ? (model.is_rtl ? L"\u062d\u062f\u064a\u062b \u0622\u062e\u0631" : L"Another") : model.hadith_action_label, true});
  } else if (card == 3) {
    out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 24.0f),
                            "tasbeeh_switch_formula", model.is_rtl ? L"\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0635\u064a\u063a\u0629 \u21c4" : L"Switch \u21c4"});
    out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 24.0f), "tasbeeh_step", model.tasbeeh_action_label, true});
  } else {
    out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 24.0f), "dnd_toggle", model.dnd_label, false, model.dnd_active});
    out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 24.0f), "open_app", model.open_app_label});
  }
}

}  // namespace noorak
