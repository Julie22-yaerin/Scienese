import ScieneseCore
import SwiftUI

struct NotationsView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText: String = ""
    @State private var selectedCategory: NotationCategory?
    @State private var showingAddSheet: Bool = false
    @State private var editingRule: NotationRule?

    private var filteredRules: [NotationRule] {
        appState.rules.filter { rule in
            let matchesCategory = selectedCategory == nil || rule.category == selectedCategory
            let matchesSearch = searchText.isEmpty ||
                rule.trigger.localizedCaseInsensitiveContains(searchText) ||
                rule.replacement.localizedCaseInsensitiveContains(searchText) ||
                rule.description.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbarBar
            Divider()
            ruleList
        }
        .navigationTitle("Chemical Notations (\(filteredRules.count))")
        .sheet(isPresented: $showingAddSheet) {
            RuleEditorSheet(rule: nil) { newRule in
                appState.addRule(newRule)
            }
        }
        .sheet(item: $editingRule) { rule in
            RuleEditorSheet(rule: rule) { updated in
                appState.updateRule(updated)
            }
        }
    }

    private var toolbarBar: some View {
        HStack(spacing: 12) {
            TextField("Search triggers or symbols (e.g. <=>, eq, ⇌, deltaH)...", text: $searchText)
                .textFieldStyle(.roundedBorder)

            Picker("Category", selection: $selectedCategory) {
                Text("All Categories").tag(Optional<NotationCategory>.none)
                ForEach(NotationCategory.allCases) { cat in
                    Text(cat.rawValue).tag(Optional(cat))
                }
            }
            .frame(width: 210)

            Button {
                showingAddSheet = true
            } label: {
                Label("Add Rule", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)

            Menu {
                Button("Restore Built-in Defaults") {
                    appState.resetBuiltInRules()
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .menuStyle(.borderlessButton)
            .frame(width: 28)
        }
        .padding(14)
    }

    private var ruleList: some View {
        List {
            ForEach(filteredRules) { rule in
                HStack(spacing: 14) {
                    Toggle("", isOn: Binding(
                        get: { rule.isEnabled },
                        set: { _ in appState.toggleRule(id: rule.id) }
                    ))
                    .labelsHidden()
                    .toggleStyle(.switch)

                    Text(rule.trigger)
                        .font(.system(.body, design: .monospaced).weight(.medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .frame(minWidth: 95, alignment: .leading)

                    Image(systemName: "arrow.right")
                        .foregroundStyle(.secondary)

                    Text(rule.replacement)
                        .font(.title3.weight(.semibold))
                        .frame(minWidth: 65, alignment: .leading)
                        .textSelection(.enabled)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(rule.description.isEmpty ? rule.category.rawValue : rule.description)
                            .font(.body)
                        Text(rule.category.rawValue + (rule.caseSensitive ? "" : " • Case-insensitive"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button("Copy") {
                        appState.copyToPasteboard(rule.replacement)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button("Edit") {
                        editingRule = rule
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button(role: .destructive) {
                        appState.deleteRule(id: rule.id)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                }
                .padding(.vertical, 4)
            }
        }
    }
}

private struct RuleEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let existingRule: NotationRule?
    let onSave: (NotationRule) -> Void

    @State private var trigger: String = ""
    @State private var replacement: String = ""
    @State private var category: NotationCategory = .custom
    @State private var descriptionText: String = ""
    @State private var caseSensitive: Bool = true
    @State private var isEnabled: Bool = true

    init(rule: NotationRule?, onSave: @escaping (NotationRule) -> Void) {
        self.existingRule = rule
        self.onSave = onSave
        _trigger = State(initialValue: rule?.trigger ?? "")
        _replacement = State(initialValue: rule?.replacement ?? "")
        _category = State(initialValue: rule?.category ?? .custom)
        _descriptionText = State(initialValue: rule?.description ?? "")
        _caseSensitive = State(initialValue: rule?.caseSensitive ?? true)
        _isEnabled = State(initialValue: rule?.isEnabled ?? true)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(existingRule == nil ? "Add Chemical Notation Rule" : "Edit Notation Rule")
                .font(.title3.weight(.semibold))

            Form {
                TextField("Trigger text (e.g. <=>, eq, deltaH)", text: $trigger)
                    .font(.system(.body, design: .monospaced))
                TextField("Replacement notation (e.g. ⇌, ΔH)", text: $replacement)
                Picker("Category", selection: $category) {
                    ForEach(NotationCategory.allCases) { cat in
                        Text(cat.rawValue).tag(cat)
                    }
                }
                TextField("Description (optional)", text: $descriptionText)
                Toggle("Case-sensitive trigger", isOn: $caseSensitive)
                Toggle("Enabled", isOn: $isEnabled)
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save Rule") {
                    let rule = NotationRule(
                        id: existingRule?.id ?? UUID(),
                        trigger: trigger.trimmingCharacters(in: .whitespaces),
                        replacement: replacement.trimmingCharacters(in: .whitespaces),
                        category: category,
                        description: descriptionText.trimmingCharacters(in: .whitespaces),
                        isEnabled: isEnabled,
                        caseSensitive: caseSensitive,
                        isBuiltIn: existingRule?.isBuiltIn ?? false
                    )
                    onSave(rule)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .disabled(trigger.trimmingCharacters(in: .whitespaces).isEmpty || replacement.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(20)
        .frame(width: 460, height: 380)
    }
}
