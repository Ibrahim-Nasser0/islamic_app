#include <algorithm>
#include <string>
#include <vector>

#include "noorak_island_renderer.h"

namespace noorak {

namespace {
D2D1_COLOR_F TabArgb(uint32_t hex, float alpha = 1.0f) {
  return D2D1::ColorF(static_cast<float>((hex >> 16) & 0xFF) / 255.0f,
                      static_cast<float>((hex >> 8) & 0xFF) / 255.0f,
                      static_cast<float>(hex & 0xFF) / 255.0f, alpha);
}
}  // namespace

void NoorakIslandRenderer::DrawProgressTrack(float left, float right, float y,
                                             float ratio, bool is_rtl,
                                             ID2D1Brush* fill_brush) {
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> track;
  dc_target_->CreateSolidColorBrush(TabArgb(0xD8B467, 0.20f), &track);
  dc_target_->FillRoundedRectangle(
      D2D1::RoundedRect(D2D1::RectF(left, y, right, y + 4.0f), 2.0f, 2.0f),
      track.Get());
  const float fill_w = (right - left) * (std::max)(0.04f, (std::min)(1.0f, ratio));
  D2D1_RECT_F fill = is_rtl ? D2D1::RectF(right - fill_w, y, right, y + 4.0f)
                            : D2D1::RectF(left, y, left + fill_w, y + 4.0f);
  dc_target_->FillRoundedRectangle(D2D1::RoundedRect(fill, 2.0f, 2.0f), fill_brush);
}

void NoorakIslandRenderer::RenderHoverPeekTabs(
    float pad, float card_w, float card_h, float inner_l, float inner_r,
    float anim_phase, const IslandModel& model, ID2D1Brush* gold_brush,
    ID2D1Brush* text_primary, ID2D1Brush* text_muted, ID2D1Brush* amber_brush,
    std::vector<IslandButtonHitbox>* out_buttons, bool* out_has_pager,
    D2D1_RECT_F* out_pager_rc) {
  const float hdr_cy = pad + 19.0f;
  const float emblem_x = model.is_rtl ? (inner_r - 7.0f) : (inner_l + 7.0f);
  DrawRubElHizb(dc_target_.Get(), emblem_x, hdr_cy, 5.8f, gold_brush);

  // Far-edge mini orb toggle + DND toggle button
  const float sz = 23.0f;
  const float mini_x = model.is_rtl ? inner_l : (inner_r - sz);
  out_buttons->push_back({D2D1::RectF(mini_x, hdr_cy - sz * 0.5f, mini_x + sz, hdr_cy + sz * 0.5f),
                          "toggle_mini_island", L"", false, false, true, kIconRub, false});

  // 4 top switcher tabs cleanly centered between emblem and collapse button
  const std::wstring labels_ar[4] = {L"\u0627\u0644\u0635\u0644\u0627\u0629",
                                     L"\u062a\u0633\u0628\u064a\u062d",
                                     L"\u0627\u0644\u0623\u0630\u0643\u0627\u0631",
                                     L"\u0627\u0644\u0648\u0650\u0631\u062f"};
  const std::wstring labels_en[4] = {L"Prayer", L"Tasbeeh", L"Azkar", L"Wird"};
  const float tabs_l = model.is_rtl ? (inner_l + 30.0f) : (inner_l + 20.0f);
  const float tabs_r = model.is_rtl ? (inner_r - 20.0f) : (inner_r - 30.0f);
  const float tab_gap = 5.0f;
  const float tab_w = (tabs_r - tabs_l - tab_gap * 3.0f) * 0.25f;
  if (tabs_r - tabs_l < 160.0f || tab_w <= 4.0f) {
    return;
  }
  for (int t = 0; t < 4; ++t) {
    const int idx = model.is_rtl ? (3 - t) : t;
    const float tx = tabs_l + t * (tab_w + tab_gap);
    out_buttons->push_back({D2D1::RectF(tx, pad + 8.0f, tx + tab_w, pad + 30.0f),
                            "peek_tab_" + std::to_string(idx),
                            model.is_rtl ? labels_ar[idx] : labels_en[idx],
                            false, false, false, 0, false, true,
                            model.active_peek_tab == idx});
  }
  DrawHeaderDivider(inner_l, inner_r, pad + 36.0f);

  const float btn_y = pad + card_h - 33.0f;
  auto layout_footer = [&](bool want_pager) {
    *out_has_pager = false;
    if (!want_pager || last_page_count_ <= 1) return std::make_pair(inner_l, inner_r);
    const float pw = 104.0f;
    *out_pager_rc = model.is_rtl ? D2D1::RectF(inner_l, btn_y, inner_l + pw, btn_y + 25.0f)
                                 : D2D1::RectF(inner_r - pw, btn_y, inner_r, btn_y + 25.0f);
    *out_has_pager = true;
    DrawPagerTrack(*out_pager_rc, model.is_dark);
    AddPagerButtons(*out_pager_rc, model.is_rtl, model.body_page, out_buttons);
    return model.is_rtl ? std::make_pair(inner_l + pw + 8.0f, inner_r)
                        : std::make_pair(inner_l, inner_r - pw - 8.0f);
  };

  if (model.active_peek_tab == 0) {
    // Tab 0: Prayer / Pre-Adhan / Grace Window / Audio / Focus Until Next Prayer
    std::wstring head = model.pre_adhan_active
                            ? model.pre_adhan_label
                            : (model.prayer_name + L"  \u2022  " + model.countdown +
                               (model.time_text.empty() ? L"" : L" (" + model.time_text + L")"));
    dc_target_->DrawTextW(head.c_str(), static_cast<UINT32>(head.size()), title_format_.Get(),
                          D2D1::RectF(inner_l, pad + 40.0f, inner_r, pad + 64.0f),
                          model.pre_adhan_active ? amber_brush : text_primary);

    D2D1_RECT_F well = D2D1::RectF(inner_l, pad + 67.0f, inner_r, pad + card_h - 48.0f);
    DrawReadingWell(well, model.is_dark);
    if (model.audio_playing) {
      DrawEqualizer(dc_target_.Get(), model.is_rtl ? (well.right - 30.0f) : (well.left + 12.0f),
                    (well.top + well.bottom) * 0.5f, 1.0f, anim_phase, gold_brush);
      dc_target_->DrawTextW(model.audio_title.c_str(), static_cast<UINT32>(model.audio_title.size()),
                            subtitle_format_.Get(),
                            D2D1::RectF(well.left + 34.0f, well.top, well.right - 34.0f, well.bottom),
                            gold_brush);
    } else if (model.prayer_grace_active) {
      dc_target_->DrawTextW(model.prayer_grace_title.c_str(),
                            static_cast<UINT32>(model.prayer_grace_title.size()),
                            title_format_.Get(),
                            D2D1::RectF(well.left + 12.0f, well.top, well.right - 12.0f, well.bottom),
                            gold_brush);
    } else {
      std::wstring info = model.focus_active ? model.focus_label
                                             : (!model.seasonal_banner.empty()
                                                    ? model.seasonal_banner
                                                    : (model.dnd_active ? model.dnd_label : model.open_app_label));
      dc_target_->DrawTextW(info.c_str(), static_cast<UINT32>(info.size()), subtitle_format_.Get(),
                            D2D1::RectF(well.left + 12.0f, well.top, well.right - 12.0f, well.bottom),
                            text_muted);
    }

    float bar_y = pad + card_h - 42.0f;
    DrawProgressTrack(inner_l, inner_r, bar_y,
                      model.focus_active ? model.focus_progress : model.progress, model.is_rtl,
                      model.pre_adhan_active ? amber_brush : gold_brush);

    float w3 = (inner_r - inner_l - 12.0f) / 3.0f;
    if (model.prayer_grace_active) {
      out_buttons->push_back({D2D1::RectF(inner_l, btn_y, inner_l + w3, btn_y + 25.0f),
                              "dnd_toggle", model.dnd_label, false, false, false});
      out_buttons->push_back({D2D1::RectF(inner_l + w3 + 6.0f, btn_y, inner_l + w3 * 2.0f + 6.0f, btn_y + 25.0f),
                              "focus_toggle", model.focus_btn_label, false, false, false});
      out_buttons->push_back({D2D1::RectF(inner_l + w3 * 2.0f + 12.0f, btn_y, inner_r, btn_y + 25.0f),
                              "prayer_grace_done", model.prayer_grace_action_label, true, false, false});
    } else if (model.audio_playing) {
      float half = (inner_r - inner_l - 8.0f) * 0.5f;
      out_buttons->push_back({D2D1::RectF(inner_l, btn_y, inner_l + half, btn_y + 25.0f),
                              "open_app", model.open_app_label, false, false, false});
      out_buttons->push_back({D2D1::RectF(inner_l + half + 8.0f, btn_y, inner_r, btn_y + 25.0f),
                              "audio_toggle", model.is_rtl ? L"\u23f9 \u0625\u064a\u0642\u0627\u0641 \u0627\u0644\u0635\u0648\u062a" : L"\u23f9 Stop Audio",
                              true, true, false});
    } else {
      out_buttons->push_back({D2D1::RectF(inner_l, btn_y, inner_l + w3, btn_y + 25.0f),
                              "dnd_toggle", model.dnd_label, false, model.dnd_active, false});
      out_buttons->push_back({D2D1::RectF(inner_l + w3 + 6.0f, btn_y, inner_l + w3 * 2.0f + 6.0f, btn_y + 25.0f),
                              "open_app", model.open_app_label, false, false, false});
      out_buttons->push_back({D2D1::RectF(inner_l + w3 * 2.0f + 12.0f, btn_y, inner_r, btn_y + 25.0f),
                              "focus_toggle", model.focus_btn_label, !model.focus_active, model.focus_active, false});
    }
  } else if (model.active_peek_tab == 1) {
    // Tab 1: Mini Live Tasbeeh Clicker
    D2D1_RECT_F well = D2D1::RectF(inner_l, pad + 44.0f, inner_r, pad + card_h - 48.0f);
    DrawReadingWell(well, model.is_dark);
    dc_target_->DrawTextW(model.tasbeeh_formula.c_str(),
                          static_cast<UINT32>(model.tasbeeh_formula.size()),
                          title_format_.Get(),
                          D2D1::RectF(well.left + 12.0f, well.top + 8.0f, well.right - 12.0f, well.top + 42.0f),
                          text_primary);
    dc_target_->DrawTextW(model.tasbeeh_count_text.c_str(),
                          static_cast<UINT32>(model.tasbeeh_count_text.size()),
                          title_format_.Get(),
                          D2D1::RectF(well.left + 12.0f, well.top + 44.0f, well.right - 12.0f, well.bottom - 8.0f),
                          gold_brush);
    DrawProgressTrack(inner_l, inner_r, pad + card_h - 42.0f, model.tasbeeh_progress, model.is_rtl, gold_brush);

    float half = (inner_r - inner_l - 8.0f) * 0.5f;
    out_buttons->push_back({D2D1::RectF(inner_l, btn_y, inner_l + half, btn_y + 25.0f),
                            "tasbeeh_switch_formula", model.is_rtl ? L"\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0635\u064a\u063a\u0629 \u21c4" : L"Switch \u21c4",
                            false, false, false});
    out_buttons->push_back({D2D1::RectF(inner_l + half + 8.0f, btn_y, inner_r, btn_y + 25.0f),
                            "tasbeeh_step", model.tasbeeh_action_label, true, false, false});
  } else if (model.active_peek_tab == 2) {
    // Tab 2: Timed Azkar with Paging + Count Step + Skip Dhikr
    std::wstring hdr = model.azkar_active
                           ? (model.azkar_header + L"  \u2022  " + model.prayer_name + L" " + model.countdown)
                           : (model.is_rtl ? L"\u0623\u062a\u0645\u0645\u062a \u0623\u0630\u0643\u0627\u0631 \u0627\u0644\u0641\u062a\u0631\u0629 \u2713" : L"Current Azkar Completed \u2713");
    dc_target_->DrawTextW(hdr.c_str(), static_cast<UINT32>(hdr.size()), title_format_.Get(),
                          D2D1::RectF(inner_l, pad + 39.0f, inner_r, pad + 61.0f), gold_brush);

    float bar_y = pad + card_h - 42.0f;
    D2D1_RECT_F well = D2D1::RectF(inner_l, pad + 63.0f, inner_r, bar_y - 6.0f);
    DrawReadingWell(well, model.is_dark);
    if (model.azkar_active && !model.azkar_text.empty()) {
      DrawPagedBody(model.azkar_text,
                    D2D1::RectF(well.left + 12.0f, well.top + 7.0f, well.right - 12.0f, well.bottom - 6.0f),
                    model.body_page, text_primary);
    } else {
      std::wstring done_msg = model.is_rtl ? L"\u062a\u0642\u0628\u0651\u0644 \u0627\u0644\u0644\u0647 \u0630\u0643\u0631\u0643 \u2022 \u064a\u0645\u0643\u0646\u0643 \u0627\u0644\u0627\u0646\u062a\u0642\u0627\u0644 \u0644\u0644\u062a\u0633\u0628\u064a\u062d \u0623\u0648 \u0627\u0644\u0648\u0650\u0631\u062f"
                                           : L"May Allah accept your Dhikr. Switch to Tasbeeh or Wird.";
      dc_target_->DrawTextW(done_msg.c_str(), static_cast<UINT32>(done_msg.size()), subtitle_format_.Get(),
                            D2D1::RectF(well.left + 12.0f, well.top, well.right - 12.0f, well.bottom), text_muted);
    }
    DrawProgressTrack(inner_l, inner_r, bar_y, model.azkar_active ? model.azkar_progress : 1.0f,
                      model.is_rtl, gold_brush);

    auto [act_l, act_r] = layout_footer(model.azkar_active && !model.azkar_text.empty());
    if (model.azkar_active) {
      float half = (act_r - act_l - 8.0f) * 0.5f;
      out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 25.0f),
                              "azkar_skip", model.azkar_skip_label, false, false, false});
      out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 25.0f),
                              "dhikr_count_step", model.azkar_action_label, true, false, false});
    } else {
      out_buttons->push_back({D2D1::RectF(inner_l, btn_y, inner_r, btn_y + 25.0f),
                              "open_app", model.open_app_label, false, false, false});
    }
  } else {
    // Tab 3: Daily Quran Wird Reader with Paging + Mark Completed
    dc_target_->DrawTextW(model.wird_title.c_str(), static_cast<UINT32>(model.wird_title.size()),
                          title_format_.Get(), D2D1::RectF(inner_l, pad + 39.0f, inner_r, pad + 61.0f),
                          gold_brush);
    D2D1_RECT_F well = D2D1::RectF(inner_l, pad + 63.0f, inner_r, pad + card_h - 42.0f);
    DrawReadingWell(well, model.is_dark);
    DrawPagedBody(model.wird_text,
                  D2D1::RectF(well.left + 12.0f, well.top + 7.0f, well.right - 12.0f, well.bottom - 6.0f),
                  model.body_page, text_primary);

    auto [act_l, act_r] = layout_footer(!model.wird_text.empty());
    float half = (act_r - act_l - 8.0f) * 0.5f;
    out_buttons->push_back({D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 25.0f),
                            "open_app", model.open_app_label, false, false, false});
    out_buttons->push_back({D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 25.0f),
                            model.wird_done ? "open_app" : "wird_mark_done",
                            model.wird_action_label, !model.wird_done, false, false});
  }
}

}  // namespace noorak
