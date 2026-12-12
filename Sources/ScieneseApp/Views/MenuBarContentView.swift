import AppKit
import ScieneseCore
import SwiftUI

struct MenuBarContentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.openWindow) private var openWindow

    var onRestartMonitor: () -> Void

    private let quickCopySymbols: [(title: String, value: String)] = [
        ("⇌", "⇌"), ("↑", "↑"), ("↓", "↓"), ("→", "→"),
        ("ΔH", "ΔH"), ("kJ·mol⁻¹", "kJ·mol⁻¹"), ("[SO₄]²⁻", "[SO₄]²⁻"), ("°C", "°C"),
        ("√", "√"), ("±", "±"), ("π", "π"), ("Ω", "Ω")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Scienese")
                        .font(.headline)
                    Text(statusSubtitle)
                        .font(.caption)
                        .foregroundStyle(appState.isTapRunning && appState.settings.isEnabled ? .green : .secondary)
                }
                Spacer()
                Toggle("", isOn: $appState.settings.isEnabled)
                    .labelsHidden()
                    .toggleStyle(.switch)
            }

            if !appState.accessibilityGranted {
                Button("Enable Accessibility Permission...") {
                    appState.requestAccessibilityPrompt()
                    appState.openAccessibilitySettings()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            } else if !appState.isTapRunning {
                Button("Start System-Wide Listener") {
                    onRestartMonitor()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }

            Divider()

            Text("Quick Copy Chemistry Symbols")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: 6)], spacing: 6) {
                ForEach(quickCopySymbols, id: \.title) { item in
                    Button(item.title) {
                        appState.copyToPasteboard(item.value)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            if !appState.history.isEmpty {
                Divider()
                Text("Recent")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                ForEach(appState.history.prefix(3)) { event in
                    HStack {
                        Text("\(event.sourceText) → \(event.outputText)")
                            .font(.caption)
                            .lineLimit(1)
                        Spacer()
                        Button("Copy") {
                            appState.copyToPasteboard(event.outputText)
                        }
                        .buttonStyle(.borderless)
                        .font(.caption)
                    }
                }
            }

            Divider()

            HStack {
                Button("Open Scienese Studio") {
                    openWindow(id: "studio")
                    NSApp.activate(ignoringOtherApps: true)
                }
                Spacer()
                Button("Quit") {
                    NSApp.terminate(nil)
                }
            }
        }
        .padding(12)
        .frame(width: 290)
    }

    private var statusSubtitle: String {
        if !appState.settings.isEnabled { return "Paused" }
        if !appState.accessibilityGranted { return "Needs Accessibility Permission" }
        return appState.isTapRunning ? "Active System-Wide" : "Listener Idle"
    }
}
