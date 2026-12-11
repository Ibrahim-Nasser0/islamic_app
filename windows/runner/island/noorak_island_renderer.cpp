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
      DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL, 13.5f, L"ar-EG",
      title_format_.GetAddressOf());
  dwrite_factory_->CreateTextFormat(
      font_family_.c_str(), nullptr, DWRITE_FONT_WEIGHT_SEMI_BOLD,
      DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL, 11.5f, L"ar-EG",
      subtitle_format_.GetAddressOf());
  dwrite_factory_->CreateTextFormat(
      font_family_.c_str(), nullptr, DWRITE_FONT_WEIGHT_BOLD,
      DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL, 11.5f, L"ar-EG",
      button_format_.GetAddressOf());

  for (auto* fmt : {title_format_.Get(), subtitle_format_.Get(),
                    button_format_.Get()}) {
    if (fmt) {
      fmt->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_CENTER);
      fmt->SetWordWrapping(DWRITE_WORD_WRAPPING_NO_WRAP);
    }
  }
  if (button_format_) {
    button_format_->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_CENTER);
  }
  return true;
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
  const float card_w = (std::max)(40.0f, w - pad * 2.0f);
  const float card_h = (std::max)(24.0f, h - pad * 2.0f);
  const float radius = (visual_state == IslandVisualState::kCompact)
                           ? (card_h * 0.5f)
                           : 22.0f;

  // Restrained 2-layer ambient shadow (strictly subtle, no harsh glow)
  for (int i = 0; i < 2; ++i) {
    float expand = static_cast<float>(2 - i) * 2.2f;
    float alpha = model.is_dark ? (0.14f - i * 0.04f) : (0.08f - i * 0.025f);
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> sh_brush;
    dc_target_->CreateSolidColorBrush(Argb(0x000000, alpha), &sh_brush);
    D2D1_ROUNDED_RECT sh_rr = D2D1::RoundedRect(
        D2D1::RectF(pad - expand * 0.5f, pad + 2.0f, pad + card_w + expand * 0.5f,
                    pad + card_h + expand + 2.0f),
        radius + 2.0f, radius + 2.0f);
    dc_target_->FillRoundedRectangle(sh_rr, sh_brush.Get());
  }

  // Sanctuary gradient surface
  D2D1_GRADIENT_STOP stops[3];
  if (model.is_dark) {
    stops[0] = {0.0f, Argb(0x071411, 0.96f)};
    stops[1] = {0.55f, Argb(0x0E2A23, 0.96f)};
    stops[2] = {1.0f, Argb(0x153D33, 0.96f)};
  } else {
    stops[0] = {0.0f, Argb(0xFAF8F2, 0.97f)};
    stops[1] = {0.6f, Argb(0xF3EFE4, 0.97f)};
    stops[2] = {1.0f, Argb(0xEAE4D5, 0.97f)};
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

  // Crisp 1px antique gold hairline border
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> gold_brush;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> border_brush;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> text_primary;
  Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> text_muted;
  dc_target_->CreateSolidColorBrush(
      Argb(model.is_dark ? 0xD8B467 : 0xB8913E, 1.0f), &gold_brush);
  dc_target_->CreateSolidColorBrush(
      Argb(0xD8B467, model.is_dark ? 0.55f : 0.45f), &border_brush);
  dc_target_->CreateSolidColorBrush(
      Argb(model.is_dark ? 0xF7F1E3 : 0x0E2620, 1.0f), &text_primary);
  dc_target_->CreateSolidColorBrush(
      Argb(model.is_dark ? 0xB8C7C0 : 0x4C625B, 1.0f), &text_muted);

  dc_target_->DrawRoundedRectangle(card_rr, border_brush.Get(), 1.0f);

  const auto align = model.is_rtl ? DWRITE_TEXT_ALIGNMENT_TRAILING
                                  : DWRITE_TEXT_ALIGNMENT_LEADING;
  const auto dir = model.is_rtl ? DWRITE_READING_DIRECTION_RIGHT_TO_LEFT
                                : DWRITE_READING_DIRECTION_LEFT_TO_RIGHT;
  if (title_format_) {
    title_format_->SetTextAlignment(align);
    title_format_->SetReadingDirection(dir);
  }
  if (subtitle_format_) {
    subtitle_format_->SetTextAlignment(align);
    subtitle_format_->SetReadingDirection(dir);
  }

  const float inner_l = pad + 14.0f;
  const float inner_r = pad + card_w - 14.0f;

  if (visual_state == IslandVisualState::kCompact) {
    float emblem_x = model.is_rtl ? (inner_r - 8.0f) : (inner_l + 8.0f);
    DrawRubElHizb(dc_target_.Get(), emblem_x, pad + card_h * 0.5f, 6.2f,
                  gold_brush.Get());
    std::wstring line = model.prayer_name + L"  \u2022  " + model.countdown;
    D2D1_RECT_F text_rc = model.is_rtl
                              ? D2D1::RectF(inner_l, pad, inner_r - 22.0f, pad + card_h)
                              : D2D1::RectF(inner_l + 22.0f, pad, inner_r, pad + card_h);
    dc_target_->DrawTextW(line.c_str(), static_cast<UINT32>(line.size()),
                          title_format_.Get(), text_rc, text_primary.Get());
  } else if (visual_state == IslandVisualState::kHoverPeek) {
    // Header row: Rub el-Hizb + prayer name & countdown + time
    float emblem_x = model.is_rtl ? (inner_r - 8.0f) : (inner_l + 8.0f);
    DrawRubElHizb(dc_target_.Get(), emblem_x, pad + 20.0f, 6.5f, gold_brush.Get());
    std::wstring head = model.prayer_name + L"  \u2022  " + model.countdown;
    if (!model.time_text.empty()) head += L"  (" + model.time_text + L")";
    D2D1_RECT_F head_rc = model.is_rtl
                              ? D2D1::RectF(inner_l, pad + 6.0f, inner_r - 22.0f, pad + 34.0f)
                              : D2D1::RectF(inner_l + 22.0f, pad + 6.0f, inner_r, pad + 34.0f);
    dc_target_->DrawTextW(head.c_str(), static_cast<UINT32>(head.size()),
                          title_format_.Get(), head_rc, text_primary.Get());

    // Progress track
    float bar_y = pad + 39.0f;
    Microsoft::WRL::ComPtr<ID2D1SolidColorBrush> track_brush;
    dc_target_->CreateSolidColorBrush(Argb(0xD8B467, 0.22f), &track_brush);
    dc_target_->FillRoundedRectangle(
        D2D1::RoundedRect(D2D1::RectF(inner_l, bar_y, inner_r, bar_y + 4.0f), 2, 2),
        track_brush.Get());
    float fill_w = (inner_r - inner_l) * (std::max)(0.05f, (std::min)(1.0f, model.progress));
    D2D1_RECT_F fill_rc = model.is_rtl
                              ? D2D1::RectF(inner_r - fill_w, bar_y, inner_r, bar_y + 4.0f)
                              : D2D1::RectF(inner_l, bar_y, inner_l + fill_w, bar_y + 4.0f);
    dc_target_->FillRoundedRectangle(D2D1::RoundedRect(fill_rc, 2, 2), gold_brush.Get());

    // Quick action pills: +1 Salawat & Open Noorak
    float btn_y = pad + card_h - 32.0f;
    float half = (inner_r - inner_l - 8.0f) * 0.5f;
    out_buttons->push_back({D2D1::RectF(inner_l, btn_y, inner_l + half, btn_y + 24.0f),
                            "open_app", model.open_app_label, false, false});
    out_buttons->push_back(
        {D2D1::RectF(inner_l + half + 8.0f, btn_y, inner_r, btn_y + 24.0f),
         "salawat_plus_one", model.salawat_label, true, false});
  } else if (visual_state == IslandVisualState::kAlert) {
    // Live Adhan equalizer or Rub el-Hizb emblem
    float icon_x = model.is_rtl ? (inner_r - 12.0f) : (inner_l + 4.0f);
    if (model.alert_type == "adhan") {
      DrawEqualizer(dc_target_.Get(), model.is_rtl ? (inner_r - 22.0f) : inner_l,
                    pad + 28.0f, 1.0f, anim_phase, gold_brush.Get());
    } else {
      DrawRubElHizb(dc_target_.Get(), icon_x + 4.0f, pad + 26.0f, 7.2f, gold_brush.Get());
    }

    D2D1_RECT_F title_rc =
        model.is_rtl ? D2D1::RectF(inner_l, pad + 10.0f, inner_r - 30.0f, pad + 34.0f)
                     : D2D1::RectF(inner_l + 30.0f, pad + 10.0f, inner_r, pad + 34.0f);
    dc_target_->DrawTextW(model.alert_title.c_str(),
                          static_cast<UINT32>(model.alert_title.size()),
                          title_format_.Get(), title_rc, text_primary.Get());

    D2D1_RECT_F sub_rc =
        model.is_rtl ? D2D1::RectF(inner_l, pad + 34.0f, inner_r - 30.0f, pad + 54.0f)
                     : D2D1::RectF(inner_l + 30.0f, pad + 34.0f, inner_r, pad + 54.0f);
    dc_target_->DrawTextW(model.alert_subtitle.c_str(),
                          static_cast<UINT32>(model.alert_subtitle.size()),
                          subtitle_format_.Get(), sub_rc, text_muted.Get());

    bool has_primary = !model.primary_action.empty() && !model.primary_label.empty();
    bool has_secondary = !model.secondary_action.empty() && !model.secondary_label.empty();
    float btn_y = pad + card_h - 36.0f;
    if (has_primary && has_secondary) {
      float half = (inner_r - inner_l - 10.0f) * 0.5f;
      bool primary_danger = (model.primary_action == "stop_adhan");
      out_buttons->push_back(
          {D2D1::RectF(inner_l, btn_y, inner_l + half, btn_y + 26.0f),
           model.secondary_action, model.secondary_label, false, false});
      out_buttons->push_back(
          {D2D1::RectF(inner_l + half + 10.0f, btn_y, inner_r, btn_y + 26.0f),
           model.primary_action, model.primary_label, true, primary_danger});
    } else if (has_primary) {
      out_buttons->push_back(
          {D2D1::RectF(inner_l, btn_y, inner_r, btn_y + 26.0f),
           model.primary_action, model.primary_label, true,
           model.primary_action == "stop_adhan"});
    }
  }

  for (size_t i = 0; i < out_buttons->size(); ++i) {
    DrawButton(dc_target_.Get(), (*out_buttons)[i],
               static_cast<int>(i) == hovered_button_index, model.is_dark,
               dpi_scale, button_format_.Get());
  }

  dc_target_->EndDraw();
}

void NoorakIslandRenderer::DrawRubElHizb(ID2D1RenderTarget* rt, float cx,
                                         float cy, float radius,
                                         ID2D1Brush* brush) {
  D2D1_RECT_F sq = D2D1::RectF(cx - radius, cy - radius, cx + radius, cy + radius);
  rt->DrawRectangle(sq, brush, 1.2f);
  D2D1_MATRIX_3X2_F prev;
  rt->GetTransform(&prev);
  rt->SetTransform(D2D1::Matrix3x2F::Rotation(45.0f, D2D1::Point2F(cx, cy)) * prev);
  rt->DrawRectangle(sq, brush, 1.2f);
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
                                      IDWriteTextFormat* fmt) {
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

  D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(btn.rect, 11.0f, 11.0f);
  rt->FillRoundedRectangle(rr, fill.Get());
  rt->DrawRoundedRectangle(rr, stroke.Get(), 0.9f);
  if (fmt) {
    rt->DrawTextW(btn.label.c_str(), static_cast<UINT32>(btn.label.size()), fmt,
                  btn.rect, txt.Get());
  }
}

}  // namespace noorak
