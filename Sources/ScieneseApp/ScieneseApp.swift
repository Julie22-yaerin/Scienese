import AppKit
import Combine
import ScieneseCore
import SwiftUI

@main
struct ScieneseApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState()
    @StateObject private var coordinator = MonitorCoordinator()

    var body: some Scene {
        Window("Scienese Studio", id: "studio") {
            MainStudioView(onRestartMonitor: {
                coordinator.restart(with: appState)
            })
            .environmentObject(appState)
            .onAppear {
                coordinator.attach(to: appState)
                appState.startPermissionPolling()
            }
        }
        .defaultSize(width: 960, height: 640)

        MenuBarExtra {
            MenuBarContentView(onRestartMonitor: {
                coordinator.restart(with: appState)
            })
            .environmentObject(appState)
        } label: {
            Label("Scienese", systemImage: "atom")
        }
        .menuBarExtraStyle(.window)
    }
}

@MainActor
final class MonitorCoordinator: ObservableObject {
    private var monitor: GlobalKeyboardMonitor?
    private var cancellables = Set<AnyCancellable>()
    private var attached = false

    func attach(to appState: AppState) {
        guard !attached else { return }
        attached = true

        let monitor = GlobalKeyboardMonitor(
            engine: appState.engine,
            onConversion: { [weak appState] source, output, kind, appName in
                appState?.recordConversion(source: source, output: output, kind: kind, appName: appName)
            },
            onStatusChange: { [weak appState] running, message in
                appState?.isTapRunning = running
                appState?.tapStatusMessage = message
            }
        )
        self.monitor = monitor

        appState.$accessibilityGranted
            .removeDuplicates()
            .sink { [weak self, weak appState] trusted in
                guard let self, let appState else { return }
                if trusted && appState.settings.isEnabled {
                    _ = self.monitor?.start()
                } else if !trusted {
                    self.monitor?.stop()
                }
            }
            .store(in: &cancellables)

        appState.onSettingsChanged = { [weak self, weak appState] newSettings in
            guard let self, let appState else { return }
            if newSettings.isEnabled && appState.accessibilityGranted {
                _ = self.monitor?.start()
            } else if !newSettings.isEnabled {
                self.monitor?.stop()
            }
        }

        if appState.accessibilityGranted && appState.settings.isEnabled {
            _ = monitor.start()
        }
    }

    func restart(with appState: AppState) {
        monitor?.stop()
        if appState.accessibilityGranted && appState.settings.isEnabled {
            _ = monitor?.start()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep running in the menu bar so system-wide typing support stays active
        false
    }
}
