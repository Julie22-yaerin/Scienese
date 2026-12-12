import AppKit
import ScieneseCore
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var newBundleID: String = ""

    var onRestartMonitor: () -> Void

    var body: some View {
        Form {
            Section("System-Wide Typing Permissions") {
                HStack(spacing: 12) {
                    Image(systemName: appState.accessibilityGranted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .font(.title2)
                        .foregroundStyle(appState.accessibilityGranted ? .green : .orange)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(appState.accessibilityGranted ? "Accessibility Permission Granted" : "Accessibility Permission Required")
                            .font(.headline)
                        Text(appState.tapStatusMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if !appState.accessibilityGranted {
                        Button("Request Prompt") {
                            appState.requestAccessibilityPrompt()
                        }
                        .buttonStyle(.bordered)
                    }

                    Button("Open Settings") {
                        appState.openAccessibilitySettings()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Refresh") {
                        appState.refreshAccessibilityStatus()
                        onRestartMonitor()
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.vertical, 4)
            }

            Section("Typing & Expansion Behavior") {
                Toggle("Enable Scienese auto-replacement", isOn: $appState.settings.isEnabled)
                Toggle("Auto-format chemical & scientific formulas (e.g. A2SO4 → A₂SO₄, x^2 → x²)", isOn: $appState.settings.autoFormatFormulas)
                Toggle("Suggest high school Chemistry, Math & Physics formulas (Tab to complete)", isOn: $appState.settings.enableFormulaSuggestions)

                Picker("Formula recognition mode", selection: $appState.settings.formulaMode) {
                    ForEach(FormulaMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }

                Toggle("Trigger conversion on Space", isOn: $appState.settings.triggerOnSpace)
                Toggle("Trigger conversion on Return / Enter", isOn: $appState.settings.triggerOnReturn)
                Toggle("Trigger conversion on Tab", isOn: $appState.settings.triggerOnTab)
                Toggle("Undo last conversion on immediate Backspace", isOn: $appState.settings.undoOnImmediateBackspace)
                Toggle("Use clipboard paste fallback (for non-standard apps)", isOn: $appState.settings.useClipboardFallback)
            }

            Section("Excluded Applications (Bundle IDs)") {
                Text("Scienese will never alter keystrokes inside these apps (useful for terminals and code editors).")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ForEach(appState.settings.excludedBundleIDs, id: \.self) { bundleID in
                    HStack {
                        Text(bundleID)
                            .font(.system(.body, design: .monospaced))
                        Spacer()
                        Button(role: .destructive) {
                            appState.settings.excludedBundleIDs.removeAll { $0 == bundleID }
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .buttonStyle(.borderless)
                    }
                }

                HStack {
                    TextField("Add bundle ID (e.g. com.apple.Terminal)", text: $newBundleID)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(.body, design: .monospaced))
                    Button("Add") {
                        let trimmed = newBundleID.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty, !appState.settings.excludedBundleIDs.contains(trimmed) {
                            appState.settings.excludedBundleIDs.append(trimmed)
                            newBundleID = ""
                        }
                    }
                    .disabled(newBundleID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Button("Restore Default Excluded Apps") {
                    appState.settings.excludedBundleIDs = AppSettings.defaultExcludedBundleIDs
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
    }
}
