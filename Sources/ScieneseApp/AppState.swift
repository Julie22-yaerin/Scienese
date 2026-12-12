import AppKit
import Combine
import Foundation
import ScieneseCore

@MainActor
final class AppState: ObservableObject {
    @Published var rules: [NotationRule] = [] {
        didSet {
            engine.rules = rules
            saveRules()
        }
    }

    @Published var memos: [FormulaMemo] = [] {
        didSet {
            engine.memos = memos
            saveMemos()
        }
    }

    @Published var settings: AppSettings = AppSettings() {
        didSet {
            engine.settings = settings
            saveSettings()
            onSettingsChanged?(settings)
        }
    }

    @Published var history: [ConversionEvent] = [] {
        didSet {
            saveHistory()
        }
    }

    @Published var accessibilityGranted: Bool = false
    @Published var isTapRunning: Bool = false
    @Published var tapStatusMessage: String = "Checking permissions..."
    @Published var sandboxText: String = ""

    let engine: ExpansionEngine
    var onSettingsChanged: ((AppSettings) -> Void)?

    private let appSupportURL: URL
    private let rulesURL: URL
    private let memosURL: URL
    private let settingsURL: URL
    private let historyURL: URL
    private var permissionTimer: Timer?

    init() {
        let baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        self.appSupportURL = baseDir.appendingPathComponent("Scienese", isDirectory: true)
        self.rulesURL = appSupportURL.appendingPathComponent("rules.json")
        self.memosURL = appSupportURL.appendingPathComponent("memos.json")
        self.settingsURL = appSupportURL.appendingPathComponent("settings.json")
        self.historyURL = appSupportURL.appendingPathComponent("history.json")

        try? FileManager.default.createDirectory(at: appSupportURL, withIntermediateDirectories: true)

        let loadedSettings = Self.loadJSON(AppSettings.self, from: settingsURL) ?? AppSettings()
        let loadedRules = Self.loadJSON([NotationRule].self, from: rulesURL) ?? DefaultNotations.builtInRules
        let loadedMemos = Self.loadJSON([FormulaMemo].self, from: memosURL) ?? DefaultFormulaMemos.all
        let loadedHistory = Self.loadJSON([ConversionEvent].self, from: historyURL) ?? []

        self.engine = ExpansionEngine(rules: loadedRules, memos: loadedMemos, settings: loadedSettings)
        self.settings = loadedSettings
        self.rules = loadedRules
        self.memos = loadedMemos
        self.history = loadedHistory
        self.accessibilityGranted = GlobalKeyboardMonitor.isAccessibilityTrusted(prompt: false)
    }

    func startPermissionPolling() {
        refreshAccessibilityStatus()
        permissionTimer?.invalidate()
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            guard let strongSelf = self else { return }
            Task { @MainActor in
                strongSelf.refreshAccessibilityStatus()
            }
        }
    }

    func refreshAccessibilityStatus() {
        let trusted = GlobalKeyboardMonitor.isAccessibilityTrusted(prompt: false)
        if trusted != accessibilityGranted {
            accessibilityGranted = trusted
        }
    }

    func requestAccessibilityPrompt() {
        _ = GlobalKeyboardMonitor.isAccessibilityTrusted(prompt: true)
        refreshAccessibilityStatus()
    }

    func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Notation Rules
    func addRule(_ rule: NotationRule) {
        rules.insert(rule, at: 0)
    }

    func updateRule(_ rule: NotationRule) {
        if let idx = rules.firstIndex(where: { $0.id == rule.id }) {
            rules[idx] = rule
        }
    }

    func deleteRule(id: UUID) {
        rules.removeAll { $0.id == id }
    }

    func toggleRule(id: UUID) {
        if let idx = rules.firstIndex(where: { $0.id == id }) {
            rules[idx].isEnabled.toggle()
        }
    }

    @discardableResult
    func importRules(_ incoming: [NotationRule], replaceDuplicates: Bool = true) -> Int {
        var addedCount = 0
        for var item in incoming {
            item.isBuiltIn = false
            if let existingIndex = rules.firstIndex(where: { $0.trigger == item.trigger }) {
                if replaceDuplicates {
                    rules[existingIndex].replacement = item.replacement
                    rules[existingIndex].category = item.category
                    rules[existingIndex].description = item.description
                    rules[existingIndex].isEnabled = true
                    addedCount += 1
                }
            } else {
                rules.insert(item, at: 0)
                addedCount += 1
            }
        }
        return addedCount
    }

    @discardableResult
    func importPack(_ pack: NotationPack) -> Int {
        importRules(pack.rules, replaceDuplicates: true)
    }

    func resetBuiltInRules() {
        let customRules = rules.filter { !$0.isBuiltIn }
        rules = customRules + DefaultNotations.builtInRules
    }

    // MARK: - Formula Memos
    func addMemo(_ memo: FormulaMemo) {
        memos.insert(memo, at: 0)
    }

    func updateMemo(_ memo: FormulaMemo) {
        if let idx = memos.firstIndex(where: { $0.id == memo.id }) {
            memos[idx] = memo
        }
    }

    func deleteMemo(id: UUID) {
        memos.removeAll { $0.id == id }
    }

    func toggleMemo(id: UUID) {
        if let idx = memos.firstIndex(where: { $0.id == id }) {
            memos[idx].isEnabled.toggle()
        }
    }

    func resetBuiltInMemos() {
        let customMemos = memos.filter { !$0.isBuiltIn }
        memos = customMemos + DefaultFormulaMemos.all
    }

    // MARK: - History & Pasteboard
    func recordConversion(source: String, output: String, kind: String, appName: String) {
        let event = ConversionEvent(
            sourceText: source,
            outputText: output,
            sourceKind: kind,
            appName: appName
        )
        history.insert(event, at: 0)
        if history.count > 200 {
            history = Array(history.prefix(200))
        }
    }

    func clearHistory() {
        history.removeAll()
    }

    func copyToPasteboard(_ text: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
    }

    private func saveRules() { Self.saveJSON(rules, to: rulesURL) }
    private func saveMemos() { Self.saveJSON(memos, to: memosURL) }
    private func saveSettings() { Self.saveJSON(settings, to: settingsURL) }
    private func saveHistory() { Self.saveJSON(history, to: historyURL) }

    private static func loadJSON<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private static func saveJSON<T: Encodable>(_ value: T, to url: URL) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted]
        if let data = try? encoder.encode(value) {
            try? data.write(to: url, options: .atomic)
        }
    }
}
