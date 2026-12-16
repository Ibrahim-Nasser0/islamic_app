#include "noorak_island_renderer.h"

#include <algorithm>
#include <cmath>

namespace noorak {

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
      D2D1::PixelFormat(DXGI_FORMAT_B8G8R8A8_UNORM, D2D1_ALPHA_MODE_PREMULTIPLIED),
      96.0f, 96.0f);
  if (FAILED(d2d_factory_->CreateDCRenderTarget(&props, dc_target_.GetAddressOf()))) {
    return false;
  }
  dc_target_->CreateSolidColorBrush(IslandColor(0xD8B467, 1.0f), &scratch_brush_);

  LoadBundledFonts();

  dwrite_factory_->CreateTextFormat(ui_font_.c_str(), nullptr, DWRITE_FONT_WEIGHT_BOLD,
                                    DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL,
                                    13.0f, L"ar-EG", &title_format_);
  dwrite_factory_->CreateTextFormat(ui_font_.c_str(), nullptr, DWRITE_FONT_WEIGHT_SEMI_BOLD,
                                    DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL,
                                    11.2f, L"ar-EG", &subtitle_format_);
  dwrite_factory_->CreateTextFormat(ui_font_.c_str(), nullptr, DWRITE_FONT_WEIGHT_BOLD,
                                    DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL,
                                    12.5f, L"en-US", &chrono_format_);
  dwrite_factory_->CreateTextFormat(sacred_font_.c_str(), nullptr, DWRITE_FONT_WEIGHT_NORMAL,
                                    DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL,
                                    15.2f, L"ar-EG", &sacred_body_format_);
  dwrite_factory_->CreateTextFormat(ui_font_.c_str(), nullptr, DWRITE_FONT_WEIGHT_BOLD,
                                    DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL,
                                    11.2f, L"ar-EG", &button_format_);

  if (SUCCEEDED(dwrite_factory_->CreateTypography(&tabular_typography_))) {
    tabular_typography_->AddFontFeature({DWRITE_FONT_FEATURE_TAG_TABULAR_FIGURES, 1});
  }

  for (auto* fmt : {title_format_.Get(), subtitle_format_.Get(),
                    chrono_format_.Get(), button_format_.Get()}) {
    if (fmt) {
      fmt->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_CENTER);
      fmt->SetWordWrapping(DWRITE_WORD_WRAPPING_NO_WRAP);
      ConfigureWrappingEllipsis(fmt);
    }
  }
  if (chrono_format_) chrono_format_->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_CENTER);
  if (button_format_) button_format_->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_CENTER);
  if (sacred_body_format_) {
    sacred_body_format_->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_NEAR);
    sacred_body_format_->SetWordWrapping(DWRITE_WORD_WRAPPING_WRAP);
    sacred_body_format_->SetLineSpacing(DWRITE_LINE_SPACING_METHOD_UNIFORM, 25.5f, 19.0f);
  }

  D2D1_STROKE_STYLE_PROPERTIES sp = D2D1::StrokeStyleProperties(
      D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND,
      D2D1_LINE_JOIN_ROUND);
  d2d_factory_->CreateStrokeStyle(sp, nullptr, 0, &round_stroke_);
  return true;
}

ID2D1SolidColorBrush* NoorakIslandRenderer::Brush(uint32_t hex, float alpha) {
  if (!scratch_brush_) {
    dc_target_->CreateSolidColorBrush(IslandColor(hex, alpha), &scratch_brush_);
  } else {
    scratch_brush_->SetColor(IslandColor(hex, alpha));
  }
  return scratch_brush_.Get();
}

ID2D1LinearGradientBrush* NoorakIslandRenderer::EnsureCardBgBrush(
    float pad, float card_w, float card_h, bool is_dark) {
  if (cached_bg_brush_ && std::fabs(cached_bg_w_ - card_w) < 0.5f &&
      std::fabs(cached_bg_h_ - card_h) < 0.5f && cached_bg_dark_ == is_dark) {
    return cached_bg_brush_.Get();
  }
  cached_bg_brush_.Reset();
  D2D1_GRADIENT_STOP stops[3];
  if (is_dark) {
    stops[0] = {0.0f, IslandColor(0x040D0A, 0.98f)};
    stops[1] = {0.52f, IslandColor(0x091F19, 0.98f)};
    stops[2] = {1.0f, IslandColor(0x103228, 0.98f)};
  } else {
    stops[0] = {0.0f, IslandColor(0xFCF9F2, 0.98f)};
    stops[1] = {0.55f, IslandColor(0xF5EFE1, 0.98f)};
    stops[2] = {1.0f, IslandColor(0xEAE1CC, 0.98f)};
  }
  Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> col;
  if (SUCCEEDED(dc_target_->CreateGradientStopCollection(stops, 3, &col))) {
    dc_target_->CreateLinearGradientBrush(
        D2D1::LinearGradientBrushProperties(D2D1::Point2F(pad, pad),
                                            D2D1::Point2F(pad + card_w, pad + card_h)),
        col.Get(), &cached_bg_brush_);
    cached_bg_w_ = card_w;
    cached_bg_h_ = card_h;
    cached_bg_dark_ = is_dark;
  }
  return cached_bg_brush_.Get();
}

void NoorakIslandRenderer::ConfigureWrappingEllipsis(IDWriteTextFormat* fmt) {
  if (!dwrite_factory_ || !fmt) return;
  Microsoft::WRL::ComPtr<IDWriteInlineObject> ellipsis;
  if (SUCCEEDED(dwrite_factory_->CreateEllipsisTrimmingSign(fmt, &ellipsis))) {
    DWRITE_TRIMMING trimming = {DWRITE_TRIMMING_GRANULARITY_CHARACTER, 0, 0};
    fmt->SetTrimming(&trimming, ellipsis.Get());
  }
}

void NoorakIslandRenderer::LoadBundledFonts() {
  wchar_t exe_path[MAX_PATH] = {};
  if (::GetModuleFileNameW(nullptr, exe_path, MAX_PATH) == 0) return;
  std::wstring dir(exe_path);
  size_t slash = dir.find_last_of(L"\\/");
  if (slash == std::wstring::npos) return;
  dir = dir.substr(0, slash + 1) + L"data\\flutter_assets\\assets\\fonts\\";

  bool cairo_ok = false, amiri_ok = false;
  for (const wchar_t* n : {L"Cairo-Bold.ttf", L"Cairo-SemiBold.ttf", L"Cairo-Medium.ttf"}) {
    std::wstring f = dir + n;
    if (::AddFontResourceExW(f.c_str(), FR_PRIVATE, nullptr) > 0) {
      loaded_font_paths_.push_back(f);
      cairo_ok = true;
    }
  }
  for (const wchar_t* n : {L"Amiri-Regular.ttf", L"Amiri-Bold.ttf"}) {
    std::wstring f = dir + n;
    if (::AddFontResourceExW(f.c_str(), FR_PRIVATE, nullptr) > 0) {
      loaded_font_paths_.push_back(f);
      amiri_ok = true;
    }
  }
  if (cairo_ok) ui_font_ = L"Cairo";
  sacred_font_ = amiri_ok ? L"Amiri" : ui_font_;
}

}  // namespace noorak
