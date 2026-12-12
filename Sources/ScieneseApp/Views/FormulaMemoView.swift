import ScieneseCore
import SwiftUI

struct FormulaMemoView: View {
    @EnvironmentObject var appState: AppState
    @State private var searchText: String = ""
    @State private var selectedSubject: SubjectArea?
    @State private var showingAddSheet: Bool = false
    @State private var editingMemo: FormulaMemo?

    private var filteredMemos: [FormulaMemo] {
        appState.memos.filter { memo in
            let matchesSubject = selectedSubject == nil || memo.subject == selectedSubject
            let matchesSearch = searchText.isEmpty ||
                memo.trigger.localizedCaseInsensitiveContains(searchText) ||
                memo.formula.localizedCaseInsensitiveContains(searchText) ||
                memo.title.localizedCaseInsensitiveContains(searchText) ||
                memo.notes.localizedCaseInsensitiveContains(searchText)
            return matchesSubject && matchesSearch
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider()
            memoList
        }
        .navigationTitle("Formula Memos (\(filteredMemos.count))")
        .sheet(isPresented: $showingAddSheet) {
            MemoEditorSheet(memo: nil) { newMemo in
                appState.addMemo(newMemo)
            }
        }
        .sheet(item: $editingMemo) { memo in
            MemoEditorSheet(memo: memo) { updated in
                appState.updateMemo(updated)
            }
        }
    }

    private var headerBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                TextField("Search formulas (e.g. PV, nRT, KE, quadratic, Ohm)...", text: $searchText)
                    .textFieldStyle(.roundedBorder)

                Picker("Subject", selection: $selectedSubject) {
                    Text("All Subjects").tag(Optional<SubjectArea>.none)
                    ForEach([SubjectArea.chemistry, .math, .physics], id: \.self) { subject in
                        Text(subject.rawValue).tag(Optional(subject))
                    }
                }
                .frame(width: 170)

                Button {
                    showingAddSheet = true
                } label: {
                    Label("Add Formula", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)

                Menu {
                    Button("Restore Default High School Formulas") {
                        appState.resetBuiltInMemos()
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .menuStyle(.borderlessButton)
                .frame(width: 28)
            }

            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(.yellow)
                Text("Type any trigger prefix (for example `PV` or `KE` or `a2+b2`) and press **Tab ⇥** to autocomplete the full formula.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
    }

    private var memoList: some View {
        List {
            ForEach(filteredMemos) { memo in
                HStack(spacing: 14) {
                    Toggle("", isOn: Binding(
                        get: { memo.isEnabled },
                        set: { _ in appState.toggleMemo(id: memo.id) }
                    ))
                    .labelsHidden()
                    .toggleStyle(.switch)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(memo.trigger)
                                .font(.system(.callout, design: .monospaced).weight(.semibold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(Color.accentColor.opacity(0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 5))

                            Text("⇥ Tab")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Text(memo.subject.rawValue)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(width: 120, alignment: .leading)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(memo.formula)
                            .font(.title3.weight(.semibold))
                            .textSelection(.enabled)
                        HStack(spacing: 6) {
                            Text(memo.title)
                                .font(.subheadline.weight(.medium))
                            if !memo.notes.isEmpty {
                                Text("• \(memo.notes)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    }

                    Spacer()

                    Button("Copy") {
                        appState.copyToPasteboard(memo.formula)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button("Edit") {
                        editingMemo = memo
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button(role: .destructive) {
                        appState.deleteMemo(id: memo.id)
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

private struct MemoEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let existingMemo: FormulaMemo?
    let onSave: (FormulaMemo) -> Void

    @State private var trigger: String
    @State private var formula: String
    @State private var title: String
    @State private var subject: SubjectArea
    @State private var notes: String
    @State private var isEnabled: Bool

    init(memo: FormulaMemo?, onSave: @escaping (FormulaMemo) -> Void) {
        self.existingMemo = memo
        self.onSave = onSave
        _trigger = State(initialValue: memo?.trigger ?? "")
        _formula = State(initialValue: memo?.formula ?? "")
        _title = State(initialValue: memo?.title ?? "")
        _subject = State(initialValue: memo?.subject ?? .chemistry)
        _notes = State(initialValue: memo?.notes ?? "")
        _isEnabled = State(initialValue: memo?.isEnabled ?? true)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(existingMemo == nil ? "Add Formula Memo" : "Edit Formula Memo")
                .font(.title3.weight(.semibold))

            Form {
                TextField("Type trigger prefix (e.g. PV)", text: $trigger)
                    .font(.system(.body, design: .monospaced))
                TextField("Full formula (e.g. PV = nRT)", text: $formula)
                TextField("Formula name (e.g. Ideal Gas Law)", text: $title)
                Picker("Subject", selection: $subject) {
                    ForEach([SubjectArea.chemistry, .math, .physics], id: \.self) { sub in
                        Text(sub.rawValue).tag(sub)
                    }
                }
                TextField("Notes (optional)", text: $notes)
                Toggle("Enabled", isOn: $isEnabled)
            }
            .formStyle(.grouped)

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save Formula") {
                    let item = FormulaMemo(
                        id: existingMemo?.id ?? UUID(),
                        trigger: trigger.trimmingCharacters(in: .whitespaces),
                        formula: formula.trimmingCharacters(in: .whitespaces),
                        title: title.trimmingCharacters(in: .whitespaces),
                        subject: subject,
                        notes: notes.trimmingCharacters(in: .whitespaces),
                        isEnabled: isEnabled,
                        isBuiltIn: existingMemo?.isBuiltIn ?? false
                    )
                    onSave(item)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .disabled(
                    trigger.trimmingCharacters(in: .whitespaces).isEmpty ||
                    formula.trimmingCharacters(in: .whitespaces).isEmpty ||
                    title.trimmingCharacters(in: .whitespaces).isEmpty
                )
            }
        }
        .padding(20)
        .frame(width: 470, height: 390)
    }
}
