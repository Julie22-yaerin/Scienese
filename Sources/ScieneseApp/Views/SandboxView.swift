import AppKit
import ScieneseCore
import SwiftUI

struct SandboxView: View {
    @EnvironmentObject var appState: AppState
    @State private var lastConversion: String = "Type A2SO4, [SO4]2-, eq, evap, cryst, kJ/mol, x^2, or m/s2 + Space — or type PV + Tab!"
    @State private var singleTokenInput: String = "A2SO4"
    @State private var activeSuggestions: [FormulaMemo] = []
    @State private var activePrefix: String = ""
    @State private var pendingInsertFormula: FormulaMemo?

    private let quickSymbols: [(label: String, symbol: String)] = [
        ("⇌ Equilibrium", "⇌"),
        ("↑ Evaporate / Gas", "↑"),
        ("↓ Crystallize / Ppt", "↓"),
        ("→ Reaction", "→"),
        ("ΔH Enthalpy", "ΔH"),
        ("kJ·mol⁻¹ Energy", "kJ·mol⁻¹"),
        ("[SO₄]²⁻ Sulfate Group", "[SO₄]²⁻"),
        ("°C Celsius", "°C"),
        ("± Plus/Minus", "±"),
        ("√ Root", "√"),
        ("π Pi", "π"),
        ("Ω Ohm", "Ω")
    ]

    private let samplePrompts: [String] = [
        "A2SO4",
        "[SO4]2-",
        "Al2(SO4)3",
        "CuSO4.5H2O",
        "Fe^3+",
        "<=>",
        "evap",
        "cryst",
        "kJ/mol",
        "x^2",
        "sqrt",
        "m/s2",
        "ohm"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerCard

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Live Chemistry, Math & Physics Typing Pad", systemImage: "keyboard")
                            .font(.headline)
                        Spacer()
                        Button("Try PV + Tab Demo") {
                            appState.sandboxText = "PV"
                            activePrefix = "PV"
                            activeSuggestions = appState.engine.suggestMemos(for: "PV")
                        }
                        .buttonStyle(.bordered)
                        Button("Load Sample Equations") {
                            appState.sandboxText = "2H₂ + O₂ → 2H₂O\nCH₃COOH(aq) + H₂O(l) ⇌ CH₃COO⁻(aq) + H₃O⁺(aq)\nΔH = -285.8 kJ·mol⁻¹   (H₂O ↓ / CO₂ ↑)\nPV = nRT   |   F = ma   |   a² + b² = c²\n"
                        }
                        .buttonStyle(.bordered)
                        Button("Copy") {
                            appState.copyToPasteboard(appState.sandboxText)
                        }
                        .buttonStyle(.borderedProminent)
                        Button("Clear") {
                            appState.sandboxText = ""
                            activeSuggestions = []
                            activePrefix = ""
                        }
                        .buttonStyle(.bordered)
                    }

                    SandboxTextView(
                        text: $appState.sandboxText,
                        engine: appState.engine,
                        pendingMemoInsertion: $pendingInsertFormula,
                        onConverted: { source, output, kind in
                            lastConversion = "Converted '\(source)' → '\(output)' (\(kind))"
                            appState.recordConversion(
                                source: source,
                                output: output,
                                kind: kind,
                                appName: "Scienese Sandbox"
                            )
                        },
                        onPrefixChanged: { prefix, suggestions in
                            activePrefix = prefix
                            activeSuggestions = suggestions
                        }
                    )
                    .frame(minHeight: 180, maxHeight: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.secondary.opacity(0.25), lineWidth: 1)
                    )

                    if let primary = activeSuggestions.first {
                        suggestionBar(primary: primary)
                    }

                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.tint)
                        Text(lastConversion)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                }
                .padding(16)
                .background(Color(nsColor: .controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                HStack(alignment: .top, spacing: 16) {
                    instantTesterCard
                    quickInsertCard
                }
            }
            .padding(20)
        }
        .navigationTitle("Live Pad")
    }

    private func suggestionBar(primary: FormulaMemo) -> some View {
        HStack(spacing: 10) {
            Text("⇥ Hit Tab")
                .font(.caption.weight(.bold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            Button {
                pendingInsertFormula = primary
            } label: {
                HStack(spacing: 6) {
                    Text(primary.formula)
                        .font(.headline)
                    Text("• \(primary.title) (\(primary.subject.rawValue))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            ForEach(activeSuggestions.dropFirst()) { alt in
                Button(alt.formula) {
                    pendingInsertFormula = alt
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.accentColor.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 9))
        .overlay(
            RoundedRectangle(cornerRadius: 9)
                .stroke(Color.accentColor.opacity(0.25), lineWidth: 1)
        )
    }

    private var headerCard: some View {
        HStack(spacing: 14) {
            Image(systemName: appState.isTapRunning ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
                .font(.title2)
                .foregroundStyle(appState.isTapRunning ? .green : .orange)

            VStack(alignment: .leading, spacing: 4) {
                Text(appState.isTapRunning ? "System-Wide Typing Support Active" : "System-Wide Typing Needs Accessibility Permission")
                    .font(.headline)
                Text(appState.isTapRunning
                     ? "Type Chemistry, Math, or Physics notations + Space (e.g. A2SO4, evap, cryst, kJ/mol, x^2, m/s2), or type PV + Tab for formula autocomplete."
                     : "The Live Pad below works immediately. To auto-format and Tab-complete inside Notes, Word, Docs, or Safari, grant Accessibility permission in Settings.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if !appState.isTapRunning {
                Button("Grant Permission") {
                    appState.requestAccessibilityPrompt()
                    appState.openAccessibilitySettings()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(appState.isTapRunning ? Color.green.opacity(0.10) : Color.orange.opacity(0.12))
        )
    }

    private var instantTesterCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Instant Token Preview", systemImage: "wand.and.stars")
                .font(.headline)

            TextField("Type formula or notation (e.g. A2SO4, [SO4]2-, m/s2)", text: $singleTokenInput)
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))

            let preview = appState.engine.match(token: singleTokenInput)
            let memoPreview = appState.engine.suggestMemos(for: singleTokenInput, limit: 1).first

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Space:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(preview?.replacement ?? singleTokenInput)
                        .font(.title3.weight(.semibold))
                        .textSelection(.enabled)
                    Spacer()
                    if let preview {
                        Text(preview.sourceKind)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.accentColor.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }

                if let memoPreview {
                    HStack {
                        Text("Tab ⇥:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(memoPreview.formula)
                            .font(.headline)
                        Spacer()
                        Text("\(memoPreview.subject.rawValue) Memo")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.purple.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(10)
            .background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text("Tap a sample to preview:")
                .font(.caption)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 6)], spacing: 6) {
                ForEach(samplePrompts, id: \.self) { sample in
                    Button(sample) {
                        singleTokenInput = sample
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .font(.system(.caption, design: .monospaced))
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var quickInsertCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Quick Symbol Insert / Copy", systemImage: "square.grid.2x2")
                .font(.headline)

            Text("Click any Chemistry, Math, or Physics symbol to append it and copy to clipboard.")
                .font(.caption)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 135), spacing: 8)], spacing: 8) {
                ForEach(quickSymbols, id: \.label) { item in
                    Button {
                        appState.sandboxText.append(item.symbol + " ")
                        appState.copyToPasteboard(item.symbol)
                        lastConversion = "Inserted & copied '\(item.symbol)'"
                    } label: {
                        HStack {
                            Text(item.symbol)
                                .font(.body.weight(.semibold))
                            Text(item.label.dropFirst(item.symbol.count + 1))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            Spacer()
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct SandboxTextView: NSViewRepresentable {
    @Binding var text: String
    let engine: ExpansionEngine
    @Binding var pendingMemoInsertion: FormulaMemo?
    let onConverted: (String, String, String) -> Void
    let onPrefixChanged: (String, [FormulaMemo]) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .noBorder

        let textView = NSTextView()
        textView.isRichText = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.font = NSFont.systemFont(ofSize: 17)
        textView.textContainerInset = NSSize(width: 10, height: 10)
        textView.allowsUndo = true
        textView.delegate = context.coordinator
        textView.string = text
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]

        scrollView.documentView = textView
        context.coordinator.textView = textView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? NSTextView else { return }
        if textView.string != text {
            let selected = textView.selectedRange()
            textView.string = text
            let clampedLoc = min(selected.location, (text as NSString).length)
            textView.setSelectedRange(NSRange(location: clampedLoc, length: 0))
        }
        if let memo = pendingMemoInsertion {
            DispatchQueue.main.async {
                context.coordinator.insertMemo(memo, into: textView)
                self.pendingMemoInsertion = nil
            }
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: SandboxTextView
        weak var textView: NSTextView?

        init(_ parent: SandboxTextView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
            updatePrefixSuggestions(in: textView)
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            updatePrefixSuggestions(in: textView)
        }

        private func currentWordRange(in textView: NSTextView) -> (range: NSRange, word: String)? {
            let nsString = textView.string as NSString
            let cursor = textView.selectedRange().location
            guard cursor > 0, cursor <= nsString.length else { return nil }

            var wordStart = cursor
            while wordStart > 0 {
                let ch = nsString.character(at: wordStart - 1)
                if let scalar = UnicodeScalar(ch), CharacterSet.whitespacesAndNewlines.contains(scalar) {
                    break
                }
                wordStart -= 1
            }

            let range = NSRange(location: wordStart, length: cursor - wordStart)
            guard range.length > 0 else { return nil }
            return (range, nsString.substring(with: range))
        }

        private func updatePrefixSuggestions(in textView: NSTextView) {
            guard let (_, word) = currentWordRange(in: textView) else {
                parent.onPrefixChanged("", [])
                return
            }
            let suggestions = parent.engine.suggestMemos(for: word)
            parent.onPrefixChanged(word, suggestions)
        }

        func insertMemo(_ memo: FormulaMemo, into textView: NSTextView) {
            let replaceRange: NSRange
            let sourceWord: String
            if let current = currentWordRange(in: textView) {
                replaceRange = current.range
                sourceWord = current.word
            } else {
                let cursor = textView.selectedRange().location
                replaceRange = NSRange(location: cursor, length: 0)
                sourceWord = memo.trigger
            }

            if textView.shouldChangeText(in: replaceRange, replacementString: memo.formula) {
                textView.textStorage?.replaceCharacters(in: replaceRange, with: memo.formula)
                textView.didChangeText()
                let newCursor = replaceRange.location + (memo.formula as NSString).length
                textView.setSelectedRange(NSRange(location: newCursor, length: 0))
                parent.text = textView.string
                parent.onPrefixChanged("", [])
                parent.onConverted(sourceWord, memo.formula, "Formula Memo (\(memo.subject.rawValue))")
            }
        }

        func textView(
            _ textView: NSTextView,
            shouldChangeTextIn affectedCharRange: NSRange,
            replacementString: String?
        ) -> Bool {
            guard let replacement = replacementString else { return true }

            let isSpace = replacement == " "
            let isReturn = replacement == "\n"
            let isTab = replacement == "\t"
            let settings = parent.engine.settings

            // Tab accepts active Formula Memo suggestion first
            if isTab, settings.isEnabled, settings.enableFormulaSuggestions,
               let current = currentWordRange(in: textView),
               let topMemo = parent.engine.suggestMemos(for: current.word, limit: 1).first {
                insertMemo(topMemo, into: textView)
                return false
            }

            let shouldTrigger =
                (isSpace && settings.triggerOnSpace) ||
                (isReturn && settings.triggerOnReturn) ||
                (isTab && settings.triggerOnTab)

            guard shouldTrigger, settings.isEnabled else { return true }

            let nsString = textView.string as NSString
            let cursor = affectedCharRange.location
            guard cursor > 0, cursor <= nsString.length else { return true }

            var wordStart = cursor
            while wordStart > 0 {
                let ch = nsString.character(at: wordStart - 1)
                if let scalar = UnicodeScalar(ch), CharacterSet.whitespacesAndNewlines.contains(scalar) {
                    break
                }
                wordStart -= 1
            }

            let wordRange = NSRange(location: wordStart, length: cursor - wordStart)
            guard wordRange.length > 0 else { return true }

            let token = nsString.substring(with: wordRange)
            guard let match = parent.engine.match(token: token) else { return true }

            let fullReplacement = match.replacement + replacement
            let replaceRange = NSRange(location: wordStart, length: (cursor - wordStart) + affectedCharRange.length)

            if textView.shouldChangeText(in: replaceRange, replacementString: fullReplacement) {
                textView.textStorage?.replaceCharacters(in: replaceRange, with: fullReplacement)
                textView.didChangeText()
                let newCursor = wordStart + (fullReplacement as NSString).length
                textView.setSelectedRange(NSRange(location: newCursor, length: 0))
                parent.text = textView.string
                parent.onPrefixChanged("", [])
                parent.onConverted(match.original, match.replacement, match.sourceKind)
            }
            return false
        }
    }
}
