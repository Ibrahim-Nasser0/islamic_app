#include "flutter_window.h"

#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"

namespace {
std::string GetStringArg(const flutter::EncodableMap& map, const char* key,
                         const std::string& fallback = "") {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end() && std::holds_alternative<std::string>(it->second)) {
    return std::get<std::string>(it->second);
  }
  return fallback;
}

bool GetBoolArg(const flutter::EncodableMap& map, const char* key,
                bool fallback = false) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end() && std::holds_alternative<bool>(it->second)) {
    return std::get<bool>(it->second);
  }
  return fallback;
}

double GetDoubleArg(const flutter::EncodableMap& map, const char* key,
                    double fallback = 0.0) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it == map.end()) return fallback;
  if (std::holds_alternative<double>(it->second)) {
    return std::get<double>(it->second);
  }
  if (std::holds_alternative<int>(it->second)) {
    return static_cast<double>(std::get<int>(it->second));
  }
  return fallback;
}

int GetIntArg(const flutter::EncodableMap& map, const char* key,
              int fallback = 0) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end() && std::holds_alternative<int>(it->second)) {
    return std::get<int>(it->second);
  }
  return fallback;
}
}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetupIslandChannel();
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() { this->Show(); });
  flutter_controller_->ForceRedraw();
  return true;
}

void FlutterWindow::SetupIslandChannel() {
  island_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "com.ibrahimnasser.noorak/windows_island",
          &flutter::StandardMethodCodec::GetInstance());

  island_window_ = std::make_unique<noorak::NoorakIslandWindow>(
      [this](const std::string& action,
             const std::map<std::string, std::string>& meta) {
        if (!island_channel_) return;
        flutter::EncodableMap payload;
        payload[flutter::EncodableValue("action")] =
            flutter::EncodableValue(action);
        for (const auto& kv : meta) {
          payload[flutter::EncodableValue(kv.first)] =
              flutter::EncodableValue(kv.second);
        }
        island_channel_->InvokeMethod(
            "onIslandAction",
            std::make_unique<flutter::EncodableValue>(payload));
      });
  island_window_->Create(::GetModuleHandle(nullptr));

  island_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (!island_window_) {
          result->Success();
          return;
        }
        const auto* args =
            std::get_if<flutter::EncodableMap>(call.arguments());

        if (call.method_name() == "configure" && args) {
          auto mode_str = GetStringArg(*args, "mode", "always_compact");
          auto pos_str = GetStringArg(*args, "position", "top_center");
          auto mode = (mode_str == "off")
                          ? noorak::IslandMode::kOff
                          : (mode_str == "alerts_only"
                                 ? noorak::IslandMode::kAlertsOnly
                                 : noorak::IslandMode::kAlwaysCompact);
          auto pos = (pos_str == "top_right")
                         ? noorak::IslandPosition::kTopRight
                         : (pos_str == "top_left"
                                ? noorak::IslandPosition::kTopLeft
                                : noorak::IslandPosition::kTopCenter);
          island_window_->Configure(
              mode, pos,
              static_cast<float>(GetDoubleArg(*args, "customXRatio", -1.0)),
              GetBoolArg(*args, "hideInFullscreen", true),
              GetBoolArg(*args, "idleDimEnabled", true),
              GetBoolArg(*args, "hotkeysEnabled", true),
              GetBoolArg(*args, "isDark", true),
              GetBoolArg(*args, "isRtl", true),
              GetBoolArg(*args, "isMinimized", false));
        } else if (call.method_name() == "updateCompact" && args) {
          noorak::IslandModel patch;
          patch.prayer_name = noorak::Utf8ToWide(GetStringArg(*args, "prayerName"));
          patch.countdown = noorak::Utf8ToWide(GetStringArg(*args, "countdown"));
          patch.time_text = noorak::Utf8ToWide(GetStringArg(*args, "timeText"));
          patch.progress = static_cast<float>(GetDoubleArg(*args, "progress", 0.0));
          patch.open_app_label = noorak::Utf8ToWide(GetStringArg(*args, "openAppLabel"));
          patch.salawat_label = noorak::Utf8ToWide(GetStringArg(*args, "salawatLabel"));
          patch.pre_adhan_active = GetBoolArg(*args, "preAdhanActive", false);
          patch.pre_adhan_label = noorak::Utf8ToWide(GetStringArg(*args, "preAdhanLabel"));
          patch.prayer_grace_active = GetBoolArg(*args, "prayerGraceActive", false);
          patch.prayer_grace_title = noorak::Utf8ToWide(GetStringArg(*args, "prayerGraceTitle"));
          patch.prayer_grace_action_label = noorak::Utf8ToWide(GetStringArg(*args, "prayerGraceActionLabel"));
          patch.grace_date_key = GetStringArg(*args, "graceDateKey");
          patch.grace_prayer_key = GetStringArg(*args, "gracePrayerKey");
          patch.focus_active = GetBoolArg(*args, "focusActive", false);
          patch.focus_label = noorak::Utf8ToWide(GetStringArg(*args, "focusLabel"));
          patch.focus_progress = static_cast<float>(GetDoubleArg(*args, "focusProgress", 0.0));
          patch.focus_btn_label = noorak::Utf8ToWide(GetStringArg(*args, "focusBtnLabel"));
          patch.dnd_active = GetBoolArg(*args, "dndActive", false);
          patch.dnd_label = noorak::Utf8ToWide(GetStringArg(*args, "dndLabel"));
          patch.seasonal_banner = noorak::Utf8ToWide(GetStringArg(*args, "seasonalBanner"));
          patch.tasbeeh_formula = noorak::Utf8ToWide(GetStringArg(*args, "tasbeehFormula"));
          patch.tasbeeh_count_text = noorak::Utf8ToWide(GetStringArg(*args, "tasbeehCountText"));
          patch.tasbeeh_progress = static_cast<float>(GetDoubleArg(*args, "tasbeehProgress", 0.0));
          patch.tasbeeh_action_label = noorak::Utf8ToWide(GetStringArg(*args, "tasbeehActionLabel"));
          patch.azkar_active = GetBoolArg(*args, "azkarActive", false);
          patch.azkar_header = noorak::Utf8ToWide(GetStringArg(*args, "azkarHeader"));
          patch.azkar_text = noorak::Utf8ToWide(GetStringArg(*args, "azkarText"));
          patch.compact_azkar_snippet = noorak::Utf8ToWide(GetStringArg(*args, "compactAzkarSnippet"));
          patch.azkar_action_label = noorak::Utf8ToWide(GetStringArg(*args, "azkarActionLabel"));
          patch.azkar_skip_label = noorak::Utf8ToWide(GetStringArg(*args, "azkarSkipLabel"));
          patch.azkar_progress = static_cast<float>(GetDoubleArg(*args, "azkarProgress", 0.0));
          patch.wird_title = noorak::Utf8ToWide(GetStringArg(*args, "wirdTitle"));
          patch.wird_text = noorak::Utf8ToWide(GetStringArg(*args, "wirdText"));
          patch.wird_done = GetBoolArg(*args, "wirdDone", false);
          patch.wird_action_label = noorak::Utf8ToWide(GetStringArg(*args, "wirdActionLabel"));
          patch.audio_playing = GetBoolArg(*args, "audioPlaying", false);
          patch.audio_title = noorak::Utf8ToWide(GetStringArg(*args, "audioTitle"));
          island_window_->ApplyCompactState(patch);
        } else if (call.method_name() == "showAlert" && args) {
          std::map<std::string, std::string> meta;
          for (const auto& kv : *args) {
            if (std::holds_alternative<std::string>(kv.first) &&
                std::holds_alternative<std::string>(kv.second)) {
              meta[std::get<std::string>(kv.first)] =
                  std::get<std::string>(kv.second);
            }
          }
          island_window_->ShowAlert(
              GetStringArg(*args, "alertType", "info"),
              noorak::Utf8ToWide(GetStringArg(*args, "title")),
              noorak::Utf8ToWide(GetStringArg(*args, "subtitle")),
              GetStringArg(*args, "primaryAction"),
              noorak::Utf8ToWide(GetStringArg(*args, "primaryLabel")),
              GetStringArg(*args, "secondaryAction"),
              noorak::Utf8ToWide(GetStringArg(*args, "secondaryLabel")),
              GetIntArg(*args, "autoDismissMs", 10000), meta);
        } else if (call.method_name() == "dismissAlert") {
          island_window_->DismissAlert();
        } else if (call.method_name() == "hide") {
          island_window_->Hide();
        }
        result->Success();
      });
}

void FlutterWindow::OnDestroy() {
  if (island_window_) {
    island_window_->Destroy();
    island_window_.reset();
  }
  island_channel_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }
  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      if (flutter_controller_ && flutter_controller_->engine()) {
        flutter_controller_->engine()->ReloadSystemFonts();
      }
      break;
    case WM_POWERBROADCAST:
      if ((wparam == PBT_APMRESUMEAUTOMATIC ||
           wparam == PBT_APMRESUMESUSPEND) &&
          island_channel_) {
        island_channel_->InvokeMethod("onSystemResume", nullptr);
      }
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
