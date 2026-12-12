import ScieneseCore
import SwiftUI

struct ActivityHistoryView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Recent Auto-Conversions")
                        .font(.headline)
                    Text("\(appState.history.count) recorded transformations across Sandbox & macOS apps")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Clear History", role: .destructive) {
                    appState.clearHistory()
                }
                .buttonStyle(.bordered)
                .disabled(appState.history.isEmpty)
            }
            .padding(16)

            Divider()

            if appState.history.isEmpty {
                VStack(spacing: 10) {
                    Spacer()
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("No conversions yet")
                        .font(.headline)
                    Text("Try typing `A2SO4 ` or `<=> ` in the Live Chemistry Pad or any macOS app.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                List(appState.history) { item in
                    HStack(spacing: 12) {
                        Text(item.sourceText)
                            .font(.system(.body, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 90, alignment: .leading)

                        Image(systemName: "arrow.right")
                            .foregroundStyle(.secondary)

                        Text(item.outputText)
                            .font(.title3.weight(.semibold))
                            .frame(minWidth: 100, alignment: .leading)
                            .textSelection(.enabled)

                        Spacer()

                        Text(item.sourceKind)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.accentColor.opacity(0.12))
                            .clipShape(Capsule())

                        Text(item.appName)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(item.timestamp, style: .time)
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)

                        Button("Copy") {
                            appState.copyToPasteboard(item.outputText)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    .padding(.vertical, 3)
                }
            }
        }
        .navigationTitle("Activity")
    }
}
