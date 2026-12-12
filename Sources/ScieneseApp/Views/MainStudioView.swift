import SwiftUI

enum StudioTab: String, CaseIterable, Identifiable {
    case sandbox = "Live Pad"
    case formulas = "Formula Memos"
    case notations = "Notations"
    case importExport = "Import & Packs"
    case activity = "Activity"
    case settings = "Settings"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .sandbox: return "keyboard"
        case .formulas: return "list.bullet.rectangle"
        case .notations: return "atom"
        case .importExport: return "shippingbox"
        case .activity: return "clock.arrow.circlepath"
        case .settings: return "gearshape"
        }
    }
}

struct MainStudioView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab: StudioTab = .sandbox

    var onRestartMonitor: () -> Void

    var body: some View {
        NavigationSplitView {
            List(StudioTab.allCases, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.systemImage)
                    .tag(tab)
            }
            .navigationSplitViewColumnWidth(min: 185, ideal: 205)
            .safeAreaInset(edge: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    Divider()
                    HStack(spacing: 8) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 9, height: 9)
                        Text(statusLabel)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Toggle("", isOn: $appState.settings.isEnabled)
                            .labelsHidden()
                            .toggleStyle(.switch)
                            .controlSize(.small)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
            }
        } detail: {
            switch selectedTab {
            case .sandbox:
                SandboxView()
            case .formulas:
                FormulaMemoView()
            case .notations:
                NotationsView()
            case .importExport:
                ImportExportView()
            case .activity:
                ActivityHistoryView()
            case .settings:
                SettingsView(onRestartMonitor: onRestartMonitor)
            }
        }
        .frame(minWidth: 860, minHeight: 580)
    }

    private var statusColor: Color {
        if !appState.settings.isEnabled { return .gray }
        return appState.isTapRunning ? .green : .orange
    }

    private var statusLabel: String {
        if !appState.settings.isEnabled { return "Paused" }
        return appState.isTapRunning ? "Active" : "Needs Permission"
    }
}
