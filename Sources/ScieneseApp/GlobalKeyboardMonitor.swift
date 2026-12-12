import AppKit
import ApplicationServices
import Carbon.HIToolbox
import Foundation
import ScieneseCore

final class GlobalKeyboardMonitor {
    static let syntheticEventMarker: Int64 = 0x53434945 // "SCIE"

    private let engine: ExpansionEngine
    private let onConversion: @MainActor (String, String, String, String) -> Void
    private let onStatusChange: @MainActor (Bool, String) -> Void

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let injectionQueue = DispatchQueue(label: "com.scienese.text-injection", qos: .userInteractive)

    private var currentToken: String = ""
    private var activeSuggestion: FormulaMemo?
    private var lastUndo: (original: String, replacementCount: Int, hasTrailingDelimiter: Bool, timestamp: Date)?

    init(
        engine: ExpansionEngine,
        onConversion: @escaping @MainActor (String, String, String, String) -> Void,
        onStatusChange: @escaping @MainActor (Bool, String) -> Void
    ) {
        self.engine = engine
        self.onConversion = onConversion
        self.onStatusChange = onStatusChange
    }

    deinit {
        stop()
    }

    static func isAccessibilityTrusted(prompt: Bool) -> Bool {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [key: prompt] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    @discardableResult
    func start() -> Bool {
        if eventTap != nil {
            return true
        }

        guard Self.isAccessibilityTrusted(prompt: false) else {
            Task { @MainActor in
                onStatusChange(false, "Accessibility permission required for system-wide auto-replace")
            }
            return false
        }

        let mask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.leftMouseDown.rawValue) |
            (1 << CGEventType.rightMouseDown.rawValue) |
            (1 << CGEventType.otherMouseDown.rawValue)

        let selfPtr = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { proxy, type, event, userInfo in
                guard let userInfo else { return Unmanaged.passUnretained(event) }
                let monitor = Unmanaged<GlobalKeyboardMonitor>.fromOpaque(userInfo).takeUnretainedValue()
                return monitor.handleEvent(proxy: proxy, type: type, event: event)
            },
            userInfo: selfPtr
        ) else {
            Task { @MainActor in
                onStatusChange(false, "Could not create keyboard event tap")
            }
            return false
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        self.eventTap = tap
        self.runLoopSource = source

        Task { @MainActor in
            onStatusChange(true, "System-wide auto-replace active")
        }
        return true
    }

    func stop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            if let source = runLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
            }
            CFMachPortInvalidate(tap)
        }
        eventTap = nil
        runLoopSource = nil
        resetBufferAndHUD()

        Task { @MainActor in
            onStatusChange(false, "System-wide listener stopped")
        }
    }

    private func resetBufferAndHUD() {
        currentToken = ""
        activeSuggestion = nil
        lastUndo = nil
        Task { @MainActor in
            SuggestionHUDController.shared.hide()
        }
    }

    private func refreshSuggestionHUD() {
        guard engine.settings.isEnabled && engine.settings.enableFormulaSuggestions else {
            activeSuggestion = nil
            Task { @MainActor in
                SuggestionHUDController.shared.hide()
            }
            return
        }

        if let best = engine.suggestMemos(for: currentToken, limit: 1).first {
            activeSuggestion = best
            let prefix = currentToken
            Task { @MainActor in
                SuggestionHUDController.shared.show(memo: best, typedPrefix: prefix)
            }
        } else {
            activeSuggestion = nil
            Task { @MainActor in
                SuggestionHUDController.shared.hide()
            }
        }
    }

    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            resetBufferAndHUD()
            return Unmanaged.passUnretained(event)
        }

        // Never intercept our own synthetic events
        if event.getIntegerValueField(.eventSourceUserData) == Self.syntheticEventMarker {
            return Unmanaged.passUnretained(event)
        }

        // Mouse clicks reset the typed word buffer
        if type == .leftMouseDown || type == .rightMouseDown || type == .otherMouseDown {
            resetBufferAndHUD()
            return Unmanaged.passUnretained(event)
        }

        guard type == .keyDown else {
            return Unmanaged.passUnretained(event)
        }

        // Respect secure password fields and disabled state
        if !engine.settings.isEnabled || IsSecureEventInputEnabled() {
            resetBufferAndHUD()
            return Unmanaged.passUnretained(event)
        }

        // Ignore excluded apps and Scienese itself (Sandbox handles its own conversion & suggestions)
        let frontApp = NSWorkspace.shared.frontmostApplication
        let frontBundle = frontApp?.bundleIdentifier ?? ""
        if frontBundle == Bundle.main.bundleIdentifier || engine.settings.excludedBundleIDs.contains(frontBundle) {
            resetBufferAndHUD()
            return Unmanaged.passUnretained(event)
        }

        let flags = event.flags
        if flags.contains(.maskCommand) || flags.contains(.maskControl) {
            resetBufferAndHUD()
            return Unmanaged.passUnretained(event)
        }

        let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))

        // Navigation / escape keys reset buffer and hide HUD
        let resetKeys: Set<CGKeyCode> = [
            CGKeyCode(kVK_LeftArrow), CGKeyCode(kVK_RightArrow),
            CGKeyCode(kVK_UpArrow), CGKeyCode(kVK_DownArrow),
            CGKeyCode(kVK_Home), CGKeyCode(kVK_End),
            CGKeyCode(kVK_PageUp), CGKeyCode(kVK_PageDown),
            CGKeyCode(kVK_Escape), CGKeyCode(kVK_ForwardDelete)
        ]
        if resetKeys.contains(keyCode) {
            resetBufferAndHUD()
            return Unmanaged.passUnretained(event)
        }

        // Backspace: undo last expansion immediately or pop last buffered char
        if keyCode == CGKeyCode(kVK_Delete) {
            if engine.settings.undoOnImmediateBackspace,
               let undo = lastUndo,
               Date().timeIntervalSince(undo.timestamp) < 5.0 {
                lastUndo = nil
                currentToken = undo.original
                let deleteCount = undo.replacementCount + (undo.hasTrailingDelimiter ? 1 : 0)
                let originalText = undo.original
                let useClipboard = engine.settings.useClipboardFallback
                injectionQueue.async {
                    Self.performReplacement(
                        backspaceCount: deleteCount,
                        text: originalText,
                        trailingKeyCode: nil,
                        useClipboard: useClipboard
                    )
                }
                refreshSuggestionHUD()
                return nil
            }

            if !currentToken.isEmpty {
                currentToken.removeLast()
            }
            lastUndo = nil
            refreshSuggestionHUD()
            return Unmanaged.passUnretained(event)
        }

        let isSpace = keyCode == CGKeyCode(kVK_Space)
        let isReturn = keyCode == CGKeyCode(kVK_Return) || keyCode == CGKeyCode(kVK_ANSI_KeypadEnter)
        let isTab = keyCode == CGKeyCode(kVK_Tab)

        // 1. Tab accepts an active Formula Memo suggestion (e.g. PV -> PV = nRT)
        if isTab, let suggestion = activeSuggestion, engine.settings.enableFormulaSuggestions, !currentToken.isEmpty {
            let typed = currentToken
            let appName = frontApp?.localizedName ?? "System"
            let useClipboard = engine.settings.useClipboardFallback
            currentToken = ""
            activeSuggestion = nil
            Task { @MainActor in
                SuggestionHUDController.shared.hide()
            }

            lastUndo = (
                original: typed,
                replacementCount: suggestion.formula.count,
                hasTrailingDelimiter: false,
                timestamp: Date()
            )

            injectionQueue.async {
                Self.performReplacement(
                    backspaceCount: typed.count,
                    text: suggestion.formula,
                    trailingKeyCode: nil,
                    useClipboard: useClipboard
                )
            }

            Task { @MainActor in
                onConversion(typed, suggestion.formula, "Formula Memo (\(suggestion.subject.rawValue))", appName)
            }
            return nil
        }

        // 2. Space / Return / Tab auto-converts notations & chemical formulas
        if isSpace || isReturn || isTab {
            let shouldTrigger =
                (isSpace && engine.settings.triggerOnSpace) ||
                (isReturn && engine.settings.triggerOnReturn) ||
                (isTab && engine.settings.triggerOnTab)

            let token = currentToken
            currentToken = ""
            activeSuggestion = nil
            Task { @MainActor in
                SuggestionHUDController.shared.hide()
            }

            if shouldTrigger, !token.isEmpty, let match = engine.match(token: token) {
                let appName = frontApp?.localizedName ?? "System"
                let useClipboard = engine.settings.useClipboardFallback
                lastUndo = (
                    original: match.original,
                    replacementCount: match.replacement.count,
                    hasTrailingDelimiter: true,
                    timestamp: Date()
                )

                injectionQueue.async {
                    Self.performReplacement(
                        backspaceCount: match.original.count,
                        text: match.replacement,
                        trailingKeyCode: keyCode,
                        useClipboard: useClipboard
                    )
                }

                Task { @MainActor in
                    onConversion(match.original, match.replacement, match.sourceKind, appName)
                }
                return nil
            }

            lastUndo = nil
            return Unmanaged.passUnretained(event)
        }

        // Regular character keystroke
        if let typed = extractUnicodeString(from: event), !typed.isEmpty {
            lastUndo = nil
            if typed.rangeOfCharacter(from: .whitespacesAndNewlines) != nil {
                resetBufferAndHUD()
            } else {
                currentToken.append(typed)
                if currentToken.count > 64 {
                    currentToken = String(currentToken.suffix(64))
                }
                refreshSuggestionHUD()
            }
        }

        return Unmanaged.passUnretained(event)
    }

    private func extractUnicodeString(from event: CGEvent) -> String? {
        var length: Int = 0
        var buffer = [UniChar](repeating: 0, count: 8)
        event.keyboardGetUnicodeString(maxStringLength: buffer.count, actualStringLength: &length, unicodeString: &buffer)
        guard length > 0 else { return nil }
        return String(utf16CodeUnits: buffer, count: length)
    }

    private static func performReplacement(
        backspaceCount: Int,
        text: String,
        trailingKeyCode: CGKeyCode?,
        useClipboard: Bool
    ) {
        let source = CGEventSource(stateID: .hidSystemState)

        for _ in 0..<backspaceCount {
            postKey(virtualKey: CGKeyCode(kVK_Delete), source: source)
            usleep(1800)
        }

        if useClipboard {
            pasteViaClipboard(text, source: source)
        } else {
            for scalar in text.unicodeScalars {
                let units = Array(String(scalar).utf16)
                postUnicode(units: units, source: source)
                usleep(1800)
            }
        }

        if let trailingKeyCode {
            usleep(1500)
            postKey(virtualKey: trailingKeyCode, source: source)
        }
    }

    private static func postKey(virtualKey: CGKeyCode, source: CGEventSource?) {
        if let down = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: true) {
            down.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            down.post(tap: .cgSessionEventTap)
        }
        if let up = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: false) {
            up.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            up.post(tap: .cgSessionEventTap)
        }
    }

    private static func postUnicode(units: [UniChar], source: CGEventSource?) {
        var mutableUnits = units
        if let down = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true) {
            down.keyboardSetUnicodeString(stringLength: mutableUnits.count, unicodeString: &mutableUnits)
            down.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            down.post(tap: .cgSessionEventTap)
        }
        if let up = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false) {
            up.keyboardSetUnicodeString(stringLength: mutableUnits.count, unicodeString: &mutableUnits)
            up.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            up.post(tap: .cgSessionEventTap)
        }
    }

    private static func pasteViaClipboard(_ text: String, source: CGEventSource?) {
        let semaphore = DispatchSemaphore(value: 0)
        var savedString: String?

        DispatchQueue.main.async {
            let pb = NSPasteboard.general
            savedString = pb.string(forType: .string)
            pb.clearContents()
            pb.setString(text, forType: .string)
            semaphore.signal()
        }
        semaphore.wait()

        usleep(5000)
        if let down = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: true) {
            down.flags = .maskCommand
            down.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            down.post(tap: .cgSessionEventTap)
        }
        if let up = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: false) {
            up.flags = .maskCommand
            up.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            up.post(tap: .cgSessionEventTap)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            if let savedString {
                let pb = NSPasteboard.general
                pb.clearContents()
                pb.setString(savedString, forType: .string)
            }
        }
    }
}
