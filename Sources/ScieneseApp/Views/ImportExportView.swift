import AppKit
import ScieneseCore
import SwiftUI
import UniformTypeIdentifiers

struct ImportExportView: View {
    @EnvironmentObject var appState: AppState
    @State private var importText: String = """
    # Paste chemical notations (JSON, CSV, or 'trigger -> replacement')
    # Examples:
    eq2 -> ⇌ # Equilibrium arrow
    pKw -> pK_w
    dG -> ΔG
    """
    @State private var statusBanner: String?
    @State private var isErrorBanner: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let statusBanner {
                    HStack {
                        Image(systemName: isErrorBanner ? "xmark.octagon.fill" : "checkmark.circle.fill")
                            .foregroundStyle(isErrorBanner ? .red : .green)
                        Text(statusBanner)
                        Spacer()
                        Button("Dismiss") { self.statusBanner = nil }
                            .buttonStyle(.borderless)
                    }
                    .padding(12)
                    .background((isErrorBanner ? Color.red : Color.green).opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                curatedPacksSection
                pasteAndFileImportSection
                exportSection
            }
            .padding(20)
        }
        .navigationTitle("Import & Packs")
    }

    private var curatedPacksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Curated Chemistry Packs", systemImage: "shippingbox.fill")
                .font(.headline)
            Text("One-click import additional specialized chemical notation sets into your active dictionary.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 270), spacing: 12)], spacing: 12) {
                ForEach(DefaultNotations.curatedPacks) { pack in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(pack.name)
                                .font(.headline)
                            Spacer()
                            Text("\(pack.rules.count) rules")
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.accentColor.opacity(0.15))
                                .clipShape(Capsule())
                        }

                        Text(pack.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(pack.rules.prefix(5)) { rule in
                                    Text("\(rule.trigger) → \(rule.replacement)")
                                        .font(.system(.caption, design: .monospaced))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(Color(nsColor: .textBackgroundColor))
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                }
                            }
                        }

                        HStack {
                            Spacer()
                            Button("Import Pack") {
                                let count = appState.importPack(pack)
                                isErrorBanner = false
                                statusBanner = "Imported \(count) rules from '\(pack.name)'."
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                    }
                    .padding(14)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var pasteAndFileImportSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Import Custom Notations (JSON, CSV, or Text)", systemImage: "square.and.arrow.down")
                    .font(.headline)
                Spacer()
                Button("Choose File...") {
                    chooseFileToImport()
                }
                .buttonStyle(.bordered)
            }

            Text("Supported formats: JSON pack/array/dictionary, CSV (`trigger,replacement`), or lines like `eq -> ⇌`.")
                .font(.caption)
                .foregroundStyle(.secondary)

            TextEditor(text: $importText)
                .font(.system(.body, design: .monospaced))
                .frame(height: 140)
                .padding(6)
                .background(Color(nsColor: .textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                )

            HStack {
                Spacer()
                Button("Import Pasted Rules") {
                    importFromText(importText)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(16)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var exportSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Label("Export Your Notation Library", systemImage: "square.and.arrow.up")
                    .font(.headline)
                Text("Save all \(appState.rules.count) active and custom rules as a shareable `.json` pack.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Export JSON Pack...") {
                exportRulesToFile()
            }
            .buttonStyle(.bordered)
        }
        .padding(16)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func importFromText(_ text: String) {
        do {
            let parsed = try NotationImporter.parse(text: text)
            let count = appState.importRules(parsed)
            isErrorBanner = false
            statusBanner = "Successfully imported \(count) notation rule(s)."
        } catch {
            isErrorBanner = true
            statusBanner = error.localizedDescription
        }
    }

    private func chooseFileToImport() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.json, .commaSeparatedText, .plainText]

        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try Data(contentsOf: url)
                let parsed = try NotationImporter.parse(data: data)
                let count = appState.importRules(parsed)
                isErrorBanner = false
                statusBanner = "Imported \(count) rule(s) from \(url.lastPathComponent)."
            } catch {
                isErrorBanner = true
                statusBanner = "Import failed: \(error.localizedDescription)"
            }
        }
    }

    private func exportRulesToFile() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "scienese-notations.json"
        panel.allowedContentTypes = [.json]

        if panel.runModal() == .OK, let url = panel.url {
            do {
                let data = try NotationImporter.exportJSON(rules: appState.rules)
                try data.write(to: url, options: .atomic)
                isErrorBanner = false
                statusBanner = "Exported \(appState.rules.count) rules to \(url.lastPathComponent)."
            } catch {
                isErrorBanner = true
                statusBanner = "Export failed: \(error.localizedDescription)"
            }
        }
    }
}
