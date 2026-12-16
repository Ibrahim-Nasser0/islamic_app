#include "flutter_window.h"

#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"
#include "island/noorak_island_channel_codec.h"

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

  flutter_controller_->engine()->SetNextFrameCallback([this]() { this->Show(); });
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
          const auto mode_str = noorak::GetStringArg(*args, "mode", "always_open");
          const auto pos_str = noorak::GetStringArg(*args, "position", "top_center");
          const auto mode =
              (mode_str == "off")
                  ? noorak::IslandMode::kOff
                  : (mode_str == "alerts_only"
                         ? noorak::IslandMode::kAlertsOnly
                         : (mode_str == "always_compact"
                                ? noorak::IslandMode::kAlwaysCompact
                                : noorak::IslandMode::kAlwaysOpen));
          const auto pos =
              (pos_str == "top_right")
                  ? noorak::IslandPosition::kTopRight
                  : (pos_str == "top_left" ? noorak::IslandPosition::kTopLeft
                                           : noorak::IslandPosition::kTopCenter);
          island_window_->Configure(
              mode, pos,
              static_cast<float>(noorak::GetDoubleArg(*args, "customXRatio", -1.0)),
              noorak::GetBoolArg(*args, "hideInFullscreen", true),
              noorak::GetBoolArg(*args, "idleDimEnabled", true),
              noorak::GetBoolArg(*args, "hotkeysEnabled", true),
              noorak::GetBoolArg(*args, "isDark", true),
              noorak::GetBoolArg(*args, "isRtl", true),
              noorak::GetBoolArg(*args, "isMinimized", false),
              noorak::GetBoolArg(*args, "isExpanded",
                                 mode == noorak::IslandMode::kAlwaysOpen),
              noorak::GetBoolArg(*args, "autoOpenAzkar", true));
        } else if (call.method_name() == "updateCompact" && args) {
          island_window_->ApplyCompactState(noorak::DecodeCompactPatch(*args));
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
              noorak::GetStringArg(*args, "alertType", "info"),
              noorak::Utf8ToWide(noorak::GetStringArg(*args, "title")),
              noorak::Utf8ToWide(noorak::GetStringArg(*args, "subtitle")),
              noorak::GetStringArg(*args, "primaryAction"),
              noorak::Utf8ToWide(noorak::GetStringArg(*args, "primaryLabel")),
              noorak::GetStringArg(*args, "secondaryAction"),
              noorak::Utf8ToWide(noorak::GetStringArg(*args, "secondaryLabel")),
              noorak::GetIntArg(*args, "autoDismissMs", 10000), meta);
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
      if ((wparam == PBT_APMRESUMEAUTOMATIC || wparam == PBT_APMRESUMESUSPEND) &&
          island_channel_) {
        island_channel_->InvokeMethod("onSystemResume", nullptr);
      }
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
