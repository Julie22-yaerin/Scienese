import Foundation

public final class ExpansionEngine {
    public var rules: [NotationRule]
    public var memos: [FormulaMemo]
    public var settings: AppSettings

    private static let leadingWrapperChars: Set<Character> = ["(", "\"", "'", "“", "‘"]
    private static let trailingPunctuationChars: Set<Character> = [",", ".", ";", ":", "!", "?", ")", "\"", "'", "”", "’"]

    public init(
        rules: [NotationRule] = DefaultNotations.builtInRules,
        memos: [FormulaMemo] = DefaultFormulaMemos.all,
        settings: AppSettings = AppSettings()
    ) {
        self.rules = rules
        self.memos = memos
        self.settings = settings
    }

    public func suggestMemos(for rawPrefix: String, limit: Int = 4) -> [FormulaMemo] {
        guard settings.isEnabled && settings.enableFormulaSuggestions else { return [] }
        let prefix = rawPrefix.trimmingCharacters(in: .whitespaces)
        guard prefix.count >= 2 else { return [] }

        let lowerPrefix = prefix.lowercased()
        let active = memos.filter(\.isEnabled)

        var exactCase: [FormulaMemo] = []
        var triggerPrefix: [FormulaMemo] = []
        var formulaPrefix: [FormulaMemo] = []

        for memo in active {
            if memo.trigger == prefix {
                exactCase.append(memo)
            } else if memo.trigger.lowercased() == lowerPrefix {
                exactCase.append(memo)
            } else if memo.trigger.lowercased().hasPrefix(lowerPrefix) {
                triggerPrefix.append(memo)
            } else {
                let compactFormula = memo.formula.replacingOccurrences(of: " ", with: "").lowercased()
                if compactFormula.hasPrefix(lowerPrefix) {
                    formulaPrefix.append(memo)
                }
            }
        }

        var combined: [FormulaMemo] = []
        var seen = Set<UUID>()
        for list in [exactCase, triggerPrefix, formulaPrefix] {
            for memo in list where !seen.contains(memo.id) {
                seen.insert(memo.id)
                combined.append(memo)
                if combined.count >= limit {
                    return combined
                }
            }
        }
        return combined
    }

    public func match(token rawToken: String) -> ExpansionMatch? {
        guard settings.isEnabled else { return nil }
        guard !rawToken.isEmpty else { return nil }

        // 1. Exact rule match on raw token first (preserves triggers with punctuation like <=>, ->, !=)
        if let rule = findMatchingRule(for: rawToken) {
            guard rule.replacement != rawToken else { return nil }
            return ExpansionMatch(
                original: rawToken,
                replacement: rule.replacement,
                sourceKind: rule.category.rawValue
            )
        }

        // 2. Peel outer prose punctuation (e.g., "H2SO4," -> "H₂SO₄,", "(A2SO4)" -> "(A₂SO₄)")
        let (prefix, core, suffix) = peelOuterPunctuation(rawToken)
        guard !core.isEmpty else { return nil }

        // Check exact rule on peeled core if punctuation was stripped
        if !prefix.isEmpty || !suffix.isEmpty {
            if let rule = findMatchingRule(for: core) {
                let finalText = prefix + rule.replacement + suffix
                guard finalText != rawToken else { return nil }
                return ExpansionMatch(
                    original: rawToken,
                    replacement: finalText,
                    sourceKind: rule.category.rawValue
                )
            }
        }

        // 3. Auto-format chemical formulas, ions, hydrates, isotopes, and scientific scripts
        if settings.autoFormatFormulas {
            // If trailing "." was peeled from a hydrate like "CuSO4.5H2O.", core is "CuSO4.5H2O"
            if let formatted = ChemicalFormatter.format(core, mode: settings.formulaMode) {
                let finalText = prefix + formatted + suffix
                guard finalText != rawToken else { return nil }
                return ExpansionMatch(
                    original: rawToken,
                    replacement: finalText,
                    sourceKind: "Chemical Formula"
                )
            }
        }

        return nil
    }

    private func findMatchingRule(for token: String) -> NotationRule? {
        // Prefer user/non-built-in rules first so users can override defaults
        let activeRules = rules.filter(\.isEnabled)
        if let customMatch = activeRules.first(where: { !$0.isBuiltIn && matchesRule($0, token: token) }) {
            return customMatch
        }
        return activeRules.first(where: { $0.isBuiltIn && matchesRule($0, token: token) })
    }

    private func matchesRule(_ rule: NotationRule, token: String) -> Bool {
        if rule.caseSensitive {
            return rule.trigger == token
        }
        return rule.trigger.compare(token, options: .caseInsensitive) == .orderedSame
    }

    private func peelOuterPunctuation(_ token: String) -> (prefix: String, core: String, suffix: String) {
        var chars = Array(token)
        var prefix = ""
        var suffix = ""

        // Keep leading "(" only if not part of a formula like "(NH4)2SO4" (i.e. if balanced with trailing ")")
        while let first = chars.first, Self.leadingWrapperChars.contains(first) {
            if first == "(" {
                // Only peel "(" if the token ends with ")" AND isn't followed by a stoichiometric digit inside
                if chars.last == ")" && !token.contains(")(") {
                    prefix.append(chars.removeFirst())
                    suffix = String(chars.removeLast()) + suffix
                } else {
                    break
                }
            } else {
                prefix.append(chars.removeFirst())
            }
        }

        // Peel trailing prose punctuation, but preserve state symbols like "(aq)", "(s)", "(l)", "(g)"
        while let last = chars.last, Self.trailingPunctuationChars.contains(last) {
            let current = String(chars)
            if last == ")", PeriodicTable.stateSuffixes.contains(where: { current.hasSuffix($0) }) {
                break
            }
            // Also keep ")" if "(" exists inside current token (e.g., "Ca(OH)2" doesn't end in ")", "Al2(SO4)3" doesn't end in ")")
            if last == ")" && current.contains("(") {
                break
            }
            suffix = String(chars.removeLast()) + suffix
        }

        return (prefix, String(chars), suffix)
    }
}
