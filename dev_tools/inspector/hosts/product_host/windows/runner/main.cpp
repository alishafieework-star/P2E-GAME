#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"p2e_product_host", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  // Optional development benchmark viewport. Ordinary Inspector launches keep
  // their existing window size. Match client pixels, accounting for DPI/chrome.
  wchar_t benchmark_viewport[32] = {};
  if (::GetEnvironmentVariableW(L"P2E_MOTION_PROFILE_VIEWPORT",
                                benchmark_viewport, 32) > 0 &&
      ::lstrcmpW(benchmark_viewport, L"402x874") == 0) {
    HWND handle = window.GetHandle();
    RECT outer = {};
    RECT client = window.GetClientArea();
    ::GetWindowRect(handle, &outer);
    UINT dpi = ::GetDpiForWindow(handle);
    int target_width = ::MulDiv(402, dpi, 96);
    int target_height = ::MulDiv(874, dpi, 96);
    ::SetWindowPos(handle, nullptr, 0, 0,
                   target_width + (outer.right - outer.left) - client.right,
                   target_height + (outer.bottom - outer.top) - client.bottom,
                   SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE);
  }

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
