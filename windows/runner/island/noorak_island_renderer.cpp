#include "noorak_island_renderer.h"

#include <algorithm>
#include <cmath>

namespace noorak {

namespace {
D2D1_COLOR_F Argb(uint32_t hex, float alpha = 1.0f) {
  float r = static_cast<float>((hex >> 16) & 0xFF) / 255.0f;
  float g = static_cast<float>((hex >> 8) & 0xFF) / 255.0f;
  float b = static_cast<float>(hex & 0xFF) / 255.0f;
  return D2D1::ColorF(r, g, b, alpha);
}
}  // namespace

NoorakIslandRenderer::NoorakIslandRenderer() = default;

NoorakIslandRenderer::~NoorakIslandRenderer() {
  for (const auto& path : loaded_font_paths_) {
    ::RemoveFontResourceExW(path.c_str(), FR_PRIVATE, nullptr);
  }
}

bool NoorakIslandRenderer::Initialize() {
  if (FAILED(::D2D1CreateFactory(D2D1_FACTORY_TYPE_SINGLE_THREADED,
                                 d2d_factory_.GetAddressOf()))) {
    return false;
  }
  if (FAILED(::DWriteCreateFactory(
          DWRITE_FACTORY_TYPE_SHARED, __uuidof(IDWriteFactory),
          reinterpret_cast<IUnknown**>(dwrite_factory_.GetAddressOf())))) {
    return false;
  }

  D2D1_RENDER_TARGET_PROPERTIES props = D2D1::RenderTargetProperties(
      D2D1_RENDER_TARGET_TYPE_DEFAULT,
      D2D1::PixelFormat(DXGI_FORMAT_B8G8R8A8_UNORM,
                        D2D1_ALPHA_MODE_PREMULTIPLIED),
      96.0f, 96.0f);
  if (FAILED(d2d_factory_->CreateDCRenderTarget(&props,
                                                dc_target_.GetAddressOf()))) {
    return false;
  }

  LoadBundledCairoFont();

  dwrite_factory_->CreateTextFormat(
      font_family_.c_str(), nullptr, DWRITE_FONT_WEIGHT_BOLD,
      DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL, 13.0f, L"ar-EG",
      title_format_.GetAddressOf());
  dwrite_factory_->CreateTextFormat(
      font_family_.c_str(), nullptr, DWRITE_FONT_WEIGHT_SEMI_BOLD,
      DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL, 11.2f, L"ar-EG",
      subtitle_format_.GetAddressOf());
  dwrite_factory_->CreateTextFormat(
      font_family_.c_str(), nullptr, DWRITE_FONT_WEIGHT_SEMI_BOLD,
      DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL, 13.0f, L"ar-EG",
      body_wrap_format_.GetAddressOf());
  dwrite_factory_->CreateTextFormat(
      font_family_.c_str(), nullptr, DWRITE_FONT_WEIGHT_BOLD,
      DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL, 11.2f, L"ar-EG",
      button_format_.GetAddressOf());

  for (auto* fmt : {title_format_.Get(), subtitle_format_.Get(),
                    button_format_.Get()}) {
    if (fmt) {
      fmt->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_CENTER);
      fmt->SetWordWrapping(DWRITE_WORD_WRAPPING_NO_WRAP);
      ConfigureWrappingEllipsis(fmt);
    }
  }
  if (body_wrap_format_) {
    body_wrap_format_->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_NEAR);
    body_wrap_format_->SetWordWrapping(DWRITE_WORD_WRAPPING_WRAP);
    // Generous uniform leading for comfortable Arabic reading (diacritics never clip).
    body_wrap_format_->SetLineSpacing(DWRITE_LINE_SPACING_METHOD_UNIFORM, 23.0f, 17.0f);
  }
  D2D1_STROKE_STYLE_PROPERTIES stroke_props = D2D1::StrokeStyleProperties(
      D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND,
      D2D1_LINE_JOIN_ROUND);
  d2d_factory_->CreateStrokeStyle(stroke_props, nullptr, 0,
                                  round_stroke_.GetAddressOf());
  if (button_format_) {
    button_format_->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_CENTER);
  }
  return true;
}

void NoorakIslandRenderer::ConfigureWrappingEllipsis(IDWriteTextFormat* fmt) {
  if (!dwrite_factory_ || !fmt) return;
  Microsoft::WRL::ComPtr<IDWriteInlineObject> ellipsis;
  if (SUCCEEDED(dwrite_factory_->CreateEllipsisTrimmingSign(
          fmt, ellipsis.GetAddressOf()))) {
    DWRITE_TRIMMING trimming = {DWRITE_TRIMMING_GRANULARITY_CHARACTER, 0, 0};
    fmt->SetTrimming(&trimming, ellipsis.Get());
  }
}

void NoorakIslandRenderer::LoadBundledCairoFont() {
  wchar_t exe_path[MAX_PATH] = {};
  if (::GetModuleFileNameW(nullptr, exe_path, MAX_PATH) == 0) return;
  std::wstring dir(exe_path);
  size_t slash = dir.find_last_of(L"\\/");
  if (slash == std::wstring::npos) return;
  dir = dir.substr(0, slash + 1) + L"data\\flutter_assets\\assets\\fonts\\";

  bool loaded_any = false;
  for (const wchar_t* name : {L"Cairo-Bold.ttf", L"Cairo-SemiBold.ttf"}) {
    std::wstring full = dir + name;
    if (::AddFontResourceExW(full.c_str(), FR_PRIVATE, nullptr) > 0) {
      loaded_font_paths_.push_back(full);
      loaded_any = true;
    }
  }
  if (loaded_any) {
    font_family_ = L"Cairo";
  }
}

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
  const float pad = 10.0f;
  const float card_w = (std::max)(36.0f, w - pad * 2.0f);
  const float card_h = (std::max)(24.0f, h - pad * 2.0f);
  const float radius = (visual_state == IslandVisualState::kCompact ||
                        visual_state == IslandVisualState::kMiniOrb)
                           ? (card_h * 0.5f)
                           : 22.0f;

  // Restrained 4-layer feathered ambient shadow
  for (int i = 0; i < 4; ++i) {
    float expand = static_cast<float>(4 - i) * 1.4f;
    float alpha = model.is_dark ? (0.09f - i * 0.018f) : (0.05f - i * 0.010f);
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> sh_brush;
    dc_target_->CreateSolidColorBrush(Argb(0x000000, alpha), &sh_brush);
    D2D1_ROUNDED_RECT sh_rr = D2D1::RoundedRect(
        D2D1::RectF(pad - expand * 0.45f, pad + 1.5f, pad + card_w + expand * 0.45f,
                    pad + card_h + expand + 1.5f),
        radius + 2.0f, radius + 2.0f);
    dc_target_->FillRoundedRectangle(sh_rr, sh_brush.Get());
  }

  D2D1_GRADIENT_STOP stops[3];
  if (model.is_dark) {
    stops[0] = {0.0f, Argb(0x030B09, 0.98f)};
    stops[1] = {0.52f, Argb(0x091F19, 0.98f)};
    stops[2] = {1.0f, Argb(0x11332A, 0.98f)};
  } else {
    stops[0] = {0.0f, Argb(0xFFFDF8, 0.98f)};
    stops[1] = {0.55f, Argb(0xF6F1E4, 0.98f)};
    stops[2] = {1.0f, Argb(0xEAE2CE, 0.98f)};
  }
  Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> stop_col;
  dc_target_->CreateGradientStopCollection(stops, 3, &stop_col);
  Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> bg_brush;
  dc_target_->CreateLinearGradientBrush(
      D2D1::LinearGradientBrushProperties(D2D1::Point2F(pad, pad),
                                          D2D1::Point2F(pad + card_w, pad + card_h)),
      stop_col.Get(), &bg_brush);

  D2D1_ROUNDED_RECT card_rr = D2D1::RoundedRect(
      D2D1::RectF(pad, pad, pad + card_w, pad + card_h), radius, radius);
  dc_target_->FillRoundedRectangle(card_rr, bg_brush.Get());

  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> gold_brush;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> border_brush;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> text_primary;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> text_muted;
  dc_target_->CreateSolidColorBrush(
      Argb(model.is_dark ? 0xD8B467 : 0xB8913E, 1.0f), &gold_brush);
  dc_target_->CreateSolidColorBrush(
      Argb(0xD8B467,
           (visual_state == IslandVisualState::kMiniOrb && hovered_button_index == 0)
               ? 0.90f
               : (model.is_dark ? 0.58f : 0.48f)),
      &border_brush);
  dc_target_->CreateSolidColorBrush(
      Argb(model.is_dark ? 0xF7F1E3 : 0x0E2620, 1.0f), &text_primary);
  dc_target_->CreateSolidColorBrush(
      Argb(model.is_dark ? 0xB8C7C0 : 0x4C625B, 1.0f), &text_muted);

  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> inner_rim;
  dc_target_->CreateSolidColorBrush(
      Argb(0xFFFFFF, model.is_dark ? 0.08f : 0.55f), &inner_rim);
  dc_target_->DrawRoundedRectangle(
      D2D1::RoundedRect(D2D1::RectF(pad + 1.1f, pad + 1.1f, pad + card_w - 1.1f,
                                    pad + card_h - 1.1f),
                        (std::max)(4.0f, radius - 1.1f),
                        (std::max)(4.0f, radius - 1.1f)),
      inner_rim.Get(), 0.8f);
  dc_target_->DrawRoundedRectangle(card_rr, border_brush.Get(), 1.05f);
  if (visual_state != IslandVisualState::kMiniOrb) {
    DrawTopSheen(pad + radius, pad + card_w - radius, pad + 1.1f);
  }

  const auto align = model.is_rtl ? DWRITE_TEXT_ALIGNMENT_TRAILING
                                  : DWRITE_TEXT_ALIGNMENT_LEADING;
  const auto dir = model.is_rtl ? DWRITE_READING_DIRECTION_RIGHT_TO_LEFT
                                : DWRITE_READING_DIRECTION_LEFT_TO_RIGHT;
  for (auto* fmt : {title_format_.Get(), subtitle_format_.Get(),
                    body_wrap_format_.Get()}) {
    if (fmt) {
      fmt->SetTextAlignment(align);
      fmt->SetReadingDirection(dir);
    }
  }

  const float inner_l = pad + 14.0f;
  const float inner_r = pad + card_w - 14.0f;
  bool has_pager = false;
  D2D1_RECT_F pager_rc = D2D1::RectF(0, 0, 0, 0);

  // Footer: optional pager pill [ ‹ 1 / N › ] on the far side + action buttons.
  auto layout_footer = [&](float btn_y, float btn_h, float* act_l, float* act_r) {
    *act_l = inner_l;
    *act_r = inner_r;
    if (last_page_count_ <= 1) return;
    const float pager_w = 108.0f;
    pager_rc = model.is_rtl ? D2D1::RectF(inner_l, btn_y, inner_l + pager_w, btn_y + btn_h)
                            : D2D1::RectF(inner_r - pager_w, btn_y, inner_r, btn_y + btn_h);
    has_pager = true;
    DrawPagerTrack(pager_rc, model.is_dark);
    AddPagerButtons(pager_rc, model.is_rtl, model.body_page, out_buttons);
    if (model.is_rtl) {
      *act_l = inner_l + pager_w + 10.0f;
    } else {
      *act_r = inner_r - pager_w - 10.0f;
    }
  };
  last_page_count_ = 1;

  // Compact Rub el-Hizb mini star badge state with concentric jewel ring
  if (visual_state == IslandVisualState::kMiniOrb) {
    float cx = pad + card_w * 0.5f, cy = pad + card_h * 0.5f;
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> ring_brush;
    dc_target_->CreateSolidColorBrush(Argb(0xD8B467, 0.25f), &ring_brush);
    dc_target_->DrawEllipse(
        D2D1::Ellipse(D2D1::Point2F(cx, cy), card_w * 0.36f, card_h * 0.36f),
        ring_brush.Get(), 0.8f);
    DrawRubElHizb(dc_target_.Get(), cx, cy, 8.2f, gold_brush.Get());
    out_buttons->push_back({D2D1::RectF(pad, pad, pad + card_w, pad + card_h),
                            "toggle_mini_island", L"", false, false, true});
    dc_target_->EndDraw();
    return;
  }

  // Mini-toggle Rub el-Hizb button placed on the far edge (Left in RTL / Right in LTR)
  auto add_mini_toggle = [&](float center_y) {
    const float sz = 24.0f;
    float bx = model.is_rtl ? inner_l : (inner_r - sz);
    float by = center_y - sz * 0.5f;
    out_buttons->push_back({D2D1::RectF(bx, by, bx + sz, by + sz),
                            "toggle_mini_island", L"", false, false, true});
  };

  if (visual_state == IslandVisualState::kCompact) {
    float cy = pad + card_h * 0.5f;
    float emblem_x = model.is_rtl ? (inner_r - 8.0f) : (inner_l + 8.0f);
    DrawRubElHizb(dc_target_.Get(), emblem_x, cy, 6.0f, gold_brush.Get());
    add_mini_toggle(cy);

    std::wstring line = model.azkar_active && !model.compact_azkar_snippet.empty()
                            ? model.compact_azkar_snippet
                            : (model.prayer_name + L"  \u2022  " + model.countdown);
    D2D1_RECT_F text_rc =
        model.is_rtl
            ? D2D1::RectF(inner_l + 30.0f, pad, inner_r - 22.0f, pad + card_h - 3.0f)
            : D2D1::RectF(inner_l + 22.0f, pad, inner_r - 30.0f, pad + card_h - 3.0f);
    dc_target_->DrawTextW(line.c_str(), static_cast<UINT32>(line.size()),
                          title_format_.Get(), text_rc, text_primary.Get());

    float pct = model.azkar_active ? model.azkar_progress : model.progress;
    float bar_l = pad + radius * 0.85f, bar_r = pad + card_w - radius * 0.85f;
    float bar_y = pad + card_h - 5.2f;
    if (bar_r > bar_l + 20.0f) {
      Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> trk;
      dc_target_->CreateSolidColorBrush(Argb(0xD8B467, 0.16f), &trk);
      dc_target_->FillRoundedRectangle(
          D2D1::RoundedRect(D2D1::RectF(bar_l, bar_y, bar_r, bar_y + 2.2f), 1.1f, 1.1f),
          trk.Get());
      float fw = (bar_r - bar_l) * (std::max)(0.04f, (std::min)(1.0f, pct));
      D2D1_RECT_F frc = model.is_rtl ? D2D1::RectF(bar_r - fw, bar_y, bar_r, bar_y + 2.2f)
                                     : D2D1::RectF(bar_l, bar_y, bar_l + fw, bar_y + 2.2f);
      dc_target_->FillRoundedRectangle(D2D1::RoundedRect(frc, 1.1f, 1.1f), gold_brush.Get());
    }
  } else if (visual_state == IslandVisualState::kHoverPeek) {
    float header_cy = pad + 20.0f;
    float emblem_x = model.is_rtl ? (inner_r - 8.0f) : (inner_l + 8.0f);
    DrawRubElHizb(dc_target_.Get(), emblem_x, header_cy, 6.4f, gold_brush.Get());
    add_mini_toggle(header_cy);

    if (model.azkar_active && !model.azkar_text.empty()) {
      std::wstring head = model.azkar_header + L"  \u2022  " +
                          model.prayer_name + L" " + model.countdown;
      D2D1_RECT_F head_rc =
          model.is_rtl
              ? D2D1::RectF(inner_l + 30.0f, pad + 7.0f, inner_r - 22.0f, pad + 33.0f)
              : D2D1::RectF(inner_l + 22.0f, pad + 7.0f, inner_r - 30.0f, pad + 33.0f);
      dc_target_->DrawTextW(head.c_str(), static_cast<UINT32>(head.size()),
                            title_format_.Get(), head_rc, gold_brush.Get());
      DrawHeaderDivider(inner_l, inner_r, pad + 38.0f);

      float bar_y = pad + card_h - 44.0f;
      D2D1_RECT_F well_rc = D2D1::RectF(inner_l, pad + 44.0f, inner_r, bar_y - 7.0f);
      DrawReadingWell(well_rc, model.is_dark);
      D2D1_RECT_F body_rc = D2D1::RectF(well_rc.left + 12.0f, well_rc.top + 8.0f,
                                        well_rc.right - 12.0f, well_rc.bottom - 7.0f);
      DrawPagedBody(model.azkar_text, body_rc, model.body_page, text_primary.Get());

      Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> track_brush;
      dc_target_->CreateSolidColorBrush(Argb(0xD8B467, 0.22f), &track_brush);
      dc_target_->FillRoundedRectangle(
          D2D1::RoundedRect(D2D1::RectF(inner_l, bar_y, inner_r, bar_y + 4.0f), 2, 2),
          track_brush.Get());
      float fill_w =
          (inner_r - inner_l) * (std::max)(0.05f, (std::min)(1.0f, model.azkar_progress));
      D2D1_RECT_F fill_rc =
          model.is_rtl ? D2D1::RectF(inner_r - fill_w, bar_y, inner_r, bar_y + 4.0f)
                       : D2D1::RectF(inner_l, bar_y, inner_l + fill_w, bar_y + 4.0f);
      dc_target_->FillRoundedRectangle(D2D1::RoundedRect(fill_rc, 2, 2),
                                       gold_brush.Get());

      float btn_y = pad + card_h - 33.0f;
      float act_l = inner_l, act_r = inner_r;
      layout_footer(btn_y, 25.0f, &act_l, &act_r);
      float half = (act_r - act_l - 8.0f) * 0.5f;
      out_buttons->push_back(
          {D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 25.0f),
           "open_app", model.open_app_label, false, false, false});
      out_buttons->push_back(
          {D2D1::RectF(act_l + half + 8.0f, btn_y, act_r, btn_y + 25.0f),
           "dhikr_count_step", model.azkar_action_label, true, false, false});
    } else {
      std::wstring head = model.prayer_name + L"  \u2022  " + model.countdown;
      if (!model.time_text.empty()) head += L"  (" + model.time_text + L")";
      D2D1_RECT_F head_rc =
          model.is_rtl
              ? D2D1::RectF(inner_l + 30.0f, pad + 6.0f, inner_r - 22.0f, pad + 34.0f)
              : D2D1::RectF(inner_l + 22.0f, pad + 6.0f, inner_r - 30.0f, pad + 34.0f);
      dc_target_->DrawTextW(head.c_str(), static_cast<UINT32>(head.size()),
                            title_format_.Get(), head_rc, text_primary.Get());

      float bar_y = pad + 40.0f;
      Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> track_brush;
      dc_target_->CreateSolidColorBrush(Argb(0xD8B467, 0.22f), &track_brush);
      dc_target_->FillRoundedRectangle(
          D2D1::RoundedRect(D2D1::RectF(inner_l, bar_y, inner_r, bar_y + 4.0f), 2, 2),
          track_brush.Get());
      float fill_w =
          (inner_r - inner_l) * (std::max)(0.05f, (std::min)(1.0f, model.progress));
      D2D1_RECT_F fill_rc =
          model.is_rtl ? D2D1::RectF(inner_r - fill_w, bar_y, inner_r, bar_y + 4.0f)
                       : D2D1::RectF(inner_l, bar_y, inner_l + fill_w, bar_y + 4.0f);
      dc_target_->FillRoundedRectangle(D2D1::RoundedRect(fill_rc, 2, 2),
                                       gold_brush.Get());

      float btn_y = pad + card_h - 33.0f;
      float half = (inner_r - inner_l - 8.0f) * 0.5f;
      out_buttons->push_back(
          {D2D1::RectF(inner_l, btn_y, inner_l + half, btn_y + 25.0f),
           "open_app", model.open_app_label, false, false, false});
      out_buttons->push_back(
          {D2D1::RectF(inner_l + half + 8.0f, btn_y, inner_r, btn_y + 25.0f),
           "salawat_plus_one", model.salawat_label, true, false, false});
    }
  } else if (visual_state == IslandVisualState::kAlert) {
    float icon_x = model.is_rtl ? (inner_r - 12.0f) : (inner_l + 4.0f);
    if (model.alert_type == "adhan") {
      DrawEqualizer(dc_target_.Get(), model.is_rtl ? (inner_r - 22.0f) : inner_l,
                    pad + 26.0f, 1.0f, anim_phase, gold_brush.Get());
    } else {
      DrawRubElHizb(dc_target_.Get(), icon_x + 4.0f, pad + 22.0f, 6.8f,
                    gold_brush.Get());
      add_mini_toggle(pad + 22.0f);
    }

    bool is_spiritual = (model.alert_type == "hadith" || model.alert_type == "wird");
    float title_end_pad = (model.alert_type == "adhan") ? 0.0f : 30.0f;
    D2D1_RECT_F title_rc =
        model.is_rtl
            ? D2D1::RectF(inner_l + title_end_pad, pad + 8.0f, inner_r - 28.0f, pad + 32.0f)
            : D2D1::RectF(inner_l + 28.0f, pad + 8.0f, inner_r - title_end_pad, pad + 32.0f);
    dc_target_->DrawTextW(model.alert_title.c_str(),
                          static_cast<UINT32>(model.alert_title.size()),
                          title_format_.Get(), title_rc,
                          is_spiritual ? gold_brush.Get() : text_primary.Get());

    float btn_y = pad + card_h - 36.0f;
    if (is_spiritual) {
      DrawHeaderDivider(inner_l, inner_r, pad + 39.0f);
      D2D1_RECT_F well_rc = D2D1::RectF(inner_l, pad + 45.0f, inner_r, btn_y - 9.0f);
      DrawReadingWell(well_rc, model.is_dark);
      D2D1_RECT_F body_rc = D2D1::RectF(well_rc.left + 12.0f, well_rc.top + 8.0f,
                                        well_rc.right - 12.0f, well_rc.bottom - 7.0f);
      DrawPagedBody(model.alert_subtitle, body_rc, model.body_page, text_primary.Get());
    } else {
      D2D1_RECT_F sub_rc =
          model.is_rtl ? D2D1::RectF(inner_l, pad + 32.0f, inner_r - 28.0f, pad + 56.0f)
                       : D2D1::RectF(inner_l + 28.0f, pad + 32.0f, inner_r, pad + 56.0f);
      dc_target_->DrawTextW(model.alert_subtitle.c_str(),
                            static_cast<UINT32>(model.alert_subtitle.size()),
                            subtitle_format_.Get(), sub_rc, text_muted.Get());
    }

    float act_l = inner_l, act_r = inner_r;
    layout_footer(btn_y, 26.0f, &act_l, &act_r);
    bool has_primary = !model.primary_action.empty() && !model.primary_label.empty();
    bool has_secondary = !model.secondary_action.empty() && !model.secondary_label.empty();
    if (has_primary && has_secondary) {
      float half = (act_r - act_l - 10.0f) * 0.5f;
      bool primary_danger = (model.primary_action == "stop_adhan");
      out_buttons->push_back(
          {D2D1::RectF(act_l, btn_y, act_l + half, btn_y + 26.0f),
           model.secondary_action, model.secondary_label, false, false, false});
      out_buttons->push_back(
          {D2D1::RectF(act_l + half + 10.0f, btn_y, act_r, btn_y + 26.0f),
           model.primary_action, model.primary_label, true, primary_danger, false});
    } else if (has_primary) {
      out_buttons->push_back(
          {D2D1::RectF(act_l, btn_y, act_r, btn_y + 26.0f),
           model.primary_action, model.primary_label, true,
           model.primary_action == "stop_adhan", false});
    }
  }

  for (size_t i = 0; i < out_buttons->size(); ++i) {
    DrawButton(dc_target_.Get(), (*out_buttons)[i],
               static_cast<int>(i) == hovered_button_index, model.is_dark,
               dpi_scale, button_format_.Get(), gold_brush.Get());
  }
  if (has_pager) {
    DrawPagerIndicator(pager_rc, model.is_rtl, model.body_page, gold_brush.Get());
  }

  dc_target_->EndDraw();
}

void NoorakIslandRenderer::DrawRubElHizb(ID2D1RenderTarget* rt, float cx,
                                         float cy, float radius,
                                         ID2D1Brush* brush) {
  D2D1_RECT_F sq = D2D1::RectF(cx - radius, cy - radius, cx + radius, cy + radius);
  rt->DrawRectangle(sq, brush, 1.35f);
  D2D1_MATRIX_3X2_F prev;
  rt->GetTransform(&prev);
  rt->SetTransform(D2D1::Matrix3x2F::Rotation(45.0f, D2D1::Point2F(cx, cy)) * prev);
  rt->DrawRectangle(sq, brush, 1.35f);
  rt->SetTransform(prev);
}

void NoorakIslandRenderer::DrawEqualizer(ID2D1RenderTarget* rt, float left,
                                         float cy, float scale, float phase,
                                         ID2D1Brush* brush) {
  for (int i = 0; i < 4; ++i) {
    float h = 5.0f + 9.0f * (0.5f + 0.5f * std::sin(phase * 4.5f + i * 1.1f));
    float x = left + i * 5.0f * scale;
    rt->FillRoundedRectangle(
        D2D1::RoundedRect(D2D1::RectF(x, cy - h * 0.5f, x + 3.0f, cy + h * 0.5f),
                          1.5f, 1.5f),
        brush);
  }
}

void NoorakIslandRenderer::DrawButton(ID2D1RenderTarget* rt,
                                      const IslandButtonHitbox& btn,
                                      bool hovered, bool is_dark, float,
                                      IDWriteTextFormat* fmt,
                                      ID2D1Brush* gold_brush) {
  if (btn.is_icon_only) {
    hovered = hovered && !btn.is_disabled;
    const float dim = btn.is_disabled ? 0.35f : 1.0f;
    float cx = (btn.rect.left + btn.rect.right) * 0.5f;
    float cy = (btn.rect.top + btn.rect.bottom) * 0.5f;
    float rx = (btn.rect.right - btn.rect.left) * 0.5f;
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> circle_bg;
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> circle_border;
    rt->CreateSolidColorBrush(
        Argb(is_dark ? 0x16382F : 0xE6E0CF, (hovered ? 0.95f : 0.72f) * dim), &circle_bg);
    rt->CreateSolidColorBrush(Argb(0xD8B467, (hovered ? 0.90f : 0.42f) * dim),
                              &circle_border);
    D2D1_ELLIPSE el = D2D1::Ellipse(D2D1::Point2F(cx, cy), rx, rx);
    rt->FillEllipse(el, circle_bg.Get());
    rt->DrawEllipse(el, circle_border.Get(), hovered ? 1.1f : 0.8f);
    if (btn.icon_kind == kIconRub) {
      DrawRubElHizb(rt, cx, cy, 4.4f, gold_brush);
    } else {
      Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> glyph;
      rt->CreateSolidColorBrush(Argb(is_dark ? 0xD8B467 : 0xB8913E, dim), &glyph);
      DrawChevron(rt, cx, cy, btn.icon_kind == kIconChevronLeft, glyph.Get());
    }
    return;
  }

  uint32_t bg_hex = btn.is_danger
                        ? 0xB91C1C
                        : (btn.is_primary ? 0x1A5243 : (is_dark ? 0x1A352E : 0xE2DCCB));
  float bg_alpha = hovered ? 0.96f : (btn.is_primary || btn.is_danger ? 0.85f : 0.72f);
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> fill;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> stroke;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> txt;
  rt->CreateSolidColorBrush(Argb(bg_hex, bg_alpha), &fill);
  rt->CreateSolidColorBrush(Argb(0xD8B467, hovered ? 0.85f : 0.45f), &stroke);
  rt->CreateSolidColorBrush(
      Argb((btn.is_primary || btn.is_danger || is_dark) ? 0xFAF6EB : 0x0E2620, 1.0f),
      &txt);

  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(btn.rect, 12.0f, 12.0f);
  if (btn.is_primary && !btn.is_danger) {
    D2D1_GRADIENT_STOP gstops[2] = {
        {0.0f, Argb(0x1E604F, hovered ? 0.98f : 0.90f)},
        {1.0f, Argb(0x123B30, hovered ? 0.98f : 0.90f)}};
    Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> gcol;
    rt->CreateGradientStopCollection(gstops, 2, &gcol);
    Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> gbrush;
    rt->CreateLinearGradientBrush(
        D2D1::LinearGradientBrushProperties(D2D1::Point2F(btn.rect.left, btn.rect.top),
                                            D2D1::Point2F(btn.rect.left, btn.rect.bottom)),
        gcol.Get(), &gbrush);
    rt->FillRoundedRectangle(rr, gbrush.Get());
  } else {
    rt->FillRoundedRectangle(rr, fill.Get());
  }
  rt->DrawRoundedRectangle(rr, stroke.Get(), 0.9f);
  if (fmt) {
    rt->DrawTextW(btn.label.c_str(), static_cast<UINT32>(btn.label.size()), fmt,
                  btn.rect, txt.Get());
  }
}

}  // namespace noorak
