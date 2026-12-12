import Foundation

public enum ChemicalFormatter {
    private static let polyatomicChargeBaseMap: [(suffix: String, chargeDigits: String, sign: Character)] = [
        ("Cr2O7", "2", "-"),
        ("C2O4", "2", "-"),
        ("S2O3", "2", "-"),
        ("S4O6", "2", "-"),
        ("HPO4", "2", "-"),
        ("H2PO4", "1", "-"),
        ("SO4", "2", "-"),
        ("SO3", "2", "-"),
        ("CO3", "2", "-"),
        ("PO4", "3", "-"),
        ("PO3", "3", "-"),
        ("CrO4", "2", "-"),
        ("SiO3", "2", "-"),
        ("AsO4", "3", "-"),
        ("BO3", "3", "-"),
        ("Fe(CN)6", "3", "-"),
        ("Fe(CN)6", "4", "-")
    ]

    public static func format(_ rawToken: String, mode: FormulaMode = .smartGeneral) -> String? {
        let token = rawToken.trimmingCharacters(in: .whitespaces)
        guard !token.isEmpty else { return nil }

        // Ignore URLs, emails, paths, hashtags, or tokens with underscores/slashes unless explicit _
        if token.contains("://") || token.contains("@") || token.contains("/") || token.contains("\\") {
            return nil
        }

        // Handle explicit isotope notation like ^14C, ^235U, ^14_6C
        if token.hasPrefix("^"), let isotope = formatIsotope(token, mode: mode), isotope != token {
            return isotope
        }

        // Handle explicit scientific/unit superscripts & subscripts like 10^-5, m^2, cm^3, K_a, K_sp
        if let sci = formatScientificScript(token), sci != token {
            return sci
        }

        // Handle hydrates / adducts separated by `.` or `*` (e.g., CuSO4.5H2O, Na2CO3*10H2O)
        if token.contains(".") || token.contains("*") {
            if let hydrate = formatHydrate(token, mode: mode), hydrate != token {
                return hydrate
            }
            return nil
        }

        if let formatted = formatSingleSpecies(token, mode: mode), formatted != token {
            return formatted
        }

        return nil
    }

    private static func formatIsotope(_ token: String, mode: FormulaMode) -> String? {
        // Format: ^<massDigits>(_<atomicDigits>)?<Element>
        var index = token.index(after: token.startIndex)
        var massDigits = ""
        while index < token.endIndex, token[index].isNumber {
            massDigits.append(token[index])
            index = token.index(after: index)
        }
        guard !massDigits.isEmpty else { return nil }

        var atomicDigits = ""
        if index < token.endIndex, token[index] == "_" {
            index = token.index(after: index)
            while index < token.endIndex, token[index].isNumber {
                atomicDigits.append(token[index])
                index = token.index(after: index)
            }
            guard !atomicDigits.isEmpty else { return nil }
        }

        let remainder = String(token[index...])
        guard !remainder.isEmpty else { return nil }

        // Remainder should be an element or formula/ion
        let formattedRemainder: String
        if PeriodicTable.elements.contains(remainder) {
            formattedRemainder = remainder
        } else if let species = formatSingleSpecies(remainder, mode: mode) {
            formattedRemainder = species
        } else {
            return nil
        }

        let supMass = UnicodeScriptMap.toSuperscriptDigits(massDigits)
        let subAtomic = atomicDigits.isEmpty ? "" : UnicodeScriptMap.toSubscriptDigits(atomicDigits)
        return supMass + subAtomic + formattedRemainder
    }

    private static func formatScientificScript(_ token: String) -> String? {
        // 10^-5, 10^23, 2.5x10^-3, m^2, cm^3, s^-1, mol^-1, x^2, v^2, r^3, a^n
        if let caretIndex = token.firstIndex(of: "^"), caretIndex > token.startIndex {
            let base = String(token[..<caretIndex])
            let exp = String(token[token.index(after: caretIndex)...])
            guard !exp.isEmpty else { return nil }

            let isNumericBase = Double(base.replacingOccurrences(of: "x10", with: "")) != nil
                || base.hasSuffix("x10")
                || base.hasSuffix("×10")
                || (base.count == 1 && base.first!.isLetter)
                || ["m", "cm", "mm", "km", "dm", "nm", "um", "μm", "s", "ms", "min", "h", "mol", "L", "mL", "M", "K", "g", "kg", "J", "kJ", "Pa", "kPa", "atm", "V", "A", "Hz", "eV", "sin", "cos", "tan", "log"].contains(base)

            if isNumericBase, let sup = UnicodeScriptMap.toSuperscript(exp) {
                return base.replacingOccurrences(of: "x10", with: "×10") + sup
            }
        }

        // Explicit subscript: K_a, K_p, K_sp, x_1, v_0, v_i, m_1, a_n, S_n, E_k, E_p
        if let underIndex = token.firstIndex(of: "_"), underIndex > token.startIndex {
            let base = String(token[..<underIndex])
            let sub = String(token[token.index(after: underIndex)...])
            guard !sub.isEmpty, !base.contains("_"), !sub.contains("_") else { return nil }
            if base.count <= 12,
               base.allSatisfy({ $0.isLetter || $0.isNumber }),
               let subText = UnicodeScriptMap.toSubscript(sub) {
                return base + subText
            }
        }

        return nil
    }

    private static func formatHydrate(_ token: String, mode: FormulaMode) -> String? {
        let separator: Character = token.contains("*") ? "*" : "."
        let parts = token.split(separator: separator, omittingEmptySubsequences: false).map(String.init)
        guard parts.count >= 2, parts.allSatisfy({ !$0.isEmpty }) else { return nil }

        // Avoid transforming decimal numbers or software versions like 3.14 or v2.0
        var formattedParts: [String] = []
        var sawChemicalPart = false

        for part in parts {
            if let formatted = formatSingleSpecies(part, mode: mode) {
                formattedParts.append(formatted)
                sawChemicalPart = true
            } else if isSimpleChemicalUnit(part, mode: mode) {
                formattedParts.append(part)
                sawChemicalPart = true
            } else {
                return nil
            }
        }

        guard sawChemicalPart else { return nil }
        return formattedParts.joined(separator: "\u{00B7}") // ·
    }

    private static func isSimpleChemicalUnit(_ token: String, mode: FormulaMode) -> Bool {
        let (_, body) = splitLeadingDigits(token)
        guard !body.isEmpty else { return false }
        return parseFormulaBody(body, mode: mode) != nil
    }

    private static func formatSingleSpecies(_ token: String, mode: FormulaMode) -> String? {
        // Exclude known tech/paper-size tokens
        if PeriodicTable.excludedTokensUppercase.contains(token.uppercased()) {
            return nil
        }

        // Peel off optional state suffix like (aq), (s), (l), (g), (cr)
        var core = token
        var stateSuffix = ""
        for suffix in PeriodicTable.stateSuffixes {
            if core.hasSuffix(suffix), core.count > suffix.count {
                core = String(core.dropLast(suffix.count))
                stateSuffix = suffix
                break
            }
        }

        // Handle explicit charge via `^`, e.g. SO4^2-, Fe^3+, [Fe(CN)6]^3-, NH4^+
        if let caretIndex = core.lastIndex(of: "^"), caretIndex > core.startIndex {
            let basePart = String(core[..<caretIndex])
            let chargePart = String(core[core.index(after: caretIndex)...])
            guard isValidChargeExpression(chargePart),
                  let supCharge = UnicodeScriptMap.toSuperscript(chargePart) else {
                return nil
            }

            let formattedBase: String
            if let f = formatNeutralFormula(basePart, mode: mode, allowSingleElementWithoutDigits: true) {
                formattedBase = f
            } else {
                return nil
            }
            return formattedBase + supCharge + stateSuffix
        }

        // Handle trailing + or - without caret, e.g. H+, OH-, NH4+, Fe3+, Ca2+, SO42-, CO32-
        if let lastChar = core.last, lastChar == "+" || lastChar == "-" {
            let withoutSign = String(core.dropLast())
            guard !withoutSign.isEmpty else { return nil }

            // Electron e-
            if core == "e-" {
                return "e\u{207B}" + stateSuffix
            }

            // Check multi-charge polyatomic suffixes (e.g. SO42-, CO32-, PO43-, Cr2O72-)
            for entry in polyatomicChargeBaseMap {
                if lastChar == entry.sign, withoutSign.hasSuffix(entry.suffix + entry.chargeDigits) {
                    let prefixEnd = withoutSign.index(withoutSign.endIndex, offsetBy: -entry.chargeDigits.count)
                    let baseFormula = String(withoutSign[..<prefixEnd])
                    if let formattedBase = formatNeutralFormula(baseFormula, mode: mode, allowSingleElementWithoutDigits: true) {
                        let sup = UnicodeScriptMap.toSuperscriptDigits(entry.chargeDigits) + String(UnicodeScriptMap.superscriptMap[lastChar]!)
                        return formattedBase + sup + stateSuffix
                    }
                }
            }

            // Check single-element oxidation state like Fe3+, Ca2+, Al3+, Cu2+, O2-, S2-, N3-
            if let chargeSplit = splitSingleElementCharge(withoutSign) {
                let (element, chargeDigit) = chargeSplit
                if PeriodicTable.elements.contains(element) {
                    let sup = UnicodeScriptMap.toSuperscriptDigits(chargeDigit) + String(UnicodeScriptMap.superscriptMap[lastChar]!)
                    return element + sup + stateSuffix
                }
            }

            // Check coordination complex charge like [Cu(NH3)4]2+ or [Fe(CN)6]3-
            if let bracketSplit = splitBracketedComplexCharge(withoutSign),
               let formattedBase = formatNeutralFormula(bracketSplit.base, mode: mode, allowSingleElementWithoutDigits: true) {
                let sup = UnicodeScriptMap.toSuperscriptDigits(bracketSplit.chargeDigits) + String(UnicodeScriptMap.superscriptMap[lastChar]!)
                return formattedBase + sup + stateSuffix
            }

            // General ion ending in + or - (e.g. H+, Na+, Cl-, OH-, NH4+, H3O+, NO3-, MnO4-, CH3COO-)
            if let formattedBase = formatNeutralFormula(withoutSign, mode: mode, allowSingleElementWithoutDigits: true),
               let supSign = UnicodeScriptMap.superscriptMap[lastChar] {
                return formattedBase + String(supSign) + stateSuffix
            }

            return nil
        }

        // Neutral chemical formula (with optional leading stoichiometric coefficient, e.g. 2H2O, A2SO4)
        if let formatted = formatNeutralFormula(core, mode: mode, allowSingleElementWithoutDigits: false) {
            return formatted + stateSuffix
        }

        return nil
    }

    private static func isValidChargeExpression(_ text: String) -> Bool {
        guard !text.isEmpty else { return false }
        if text == "+" || text == "-" { return true }
        if text.allSatisfy(\.isNumber) { return true }
        let last = text.last!
        guard last == "+" || last == "-" else { return false }
        let digits = text.dropLast()
        return !digits.isEmpty && digits.allSatisfy(\.isNumber)
    }

    private static func splitSingleElementCharge(_ text: String) -> (String, String)? {
        guard let last = text.last, last.isNumber, last != "0" && last != "1" else { return nil }
        let prefix = String(text.dropLast())
        // Single element: 1 uppercase + 0 or 1 lowercase
        guard !prefix.isEmpty, prefix.count <= 2 else { return nil }
        let chars = Array(prefix)
        guard chars[0].isUppercase else { return nil }
        if chars.count == 2 && !chars[1].isLowercase { return nil }
        return (prefix, String(last))
    }

    private static func splitBracketedComplexCharge(_ text: String) -> (base: String, chargeDigits: String)? {
        guard let closeBracketIdx = text.lastIndex(of: "]") else { return nil }
        let afterBracket = text[text.index(after: closeBracketIdx)...]
        guard !afterBracket.isEmpty, afterBracket.allSatisfy(\.isNumber) else { return nil }
        let base = String(text[...closeBracketIdx])
        return (base, String(afterBracket))
    }

    private static func splitLeadingDigits(_ token: String) -> (String, String) {
        var idx = token.startIndex
        while idx < token.endIndex, token[idx].isNumber {
            idx = token.index(after: idx)
        }
        return (String(token[..<idx]), String(token[idx...]))
    }

    private static func formatNeutralFormula(
        _ token: String,
        mode: FormulaMode,
        allowSingleElementWithoutDigits: Bool
    ) -> String? {
        let (leadingDigits, body) = splitLeadingDigits(token)
        guard !body.isEmpty else { return nil }

        guard let parsed = parseFormulaBody(body, mode: mode) else {
            return nil
        }

        // Prevent single-letter/single-element false positives unless explicitly allowed (e.g. ions like H+, Fe3+)
        if parsed.elementCount == 1 && !parsed.hasGroupings {
            if allowSingleElementWithoutDigits {
                // Single element like H+ or Cl- must be a real periodic element
                guard parsed.allElementsArePeriodic else { return nil }
            } else {
                // Neutral single-element molecule like O2, H2, Cl2, O3, S8, C60
                guard PeriodicTable.elementalMolecules.contains(body) else {
                    return nil
                }
            }
        }

        // In Smart General mode, ensure multi-segment formulas aren't random non-chemical tokens:
        // Require at least one real IUPAC element OR subscript digits with valid element casing (e.g. A2SO4 has S, O)
        if mode == .smartGeneral && parsed.elementCount >= 2 {
            if parsed.realElementCount == 0 && !parsed.hasSubscriptDigits {
                return nil
            }
        }

        return leadingDigits + parsed.formatted
    }

    private struct ParseResult {
        var formatted: String
        var elementCount: Int
        var realElementCount: Int
        var hasGroupings: Bool
        var hasSubscriptDigits: Bool
        var allElementsArePeriodic: Bool
    }

    private static func parseFormulaBody(_ body: String, mode: FormulaMode) -> ParseResult? {
        var index = body.startIndex

        func parseSegment(stopAt closingChar: Character?) -> ParseResult? {
            var out = ""
            var elementCount = 0
            var realElementCount = 0
            var hasGroupings = false
            var hasSubscriptDigits = false
            var allPeriodic = true

            while index < body.endIndex {
                let ch = body[index]
                if let closing = closingChar, ch == closing {
                    break
                }

                if ch == "(" || ch == "[" {
                    let expectedClose: Character = (ch == "(") ? ")" : "]"
                    index = body.index(after: index)
                    guard let inner = parseSegment(stopAt: expectedClose),
                          index < body.endIndex,
                          body[index] == expectedClose,
                          inner.elementCount > 0 else {
                        return nil
                    }
                    index = body.index(after: index)

                    var digits = ""
                    while index < body.endIndex, body[index].isNumber {
                        digits.append(body[index])
                        index = body.index(after: index)
                    }

                    out.append(ch)
                    out.append(inner.formatted)
                    out.append(expectedClose)
                    if !digits.isEmpty {
                        out.append(UnicodeScriptMap.toSubscriptDigits(digits))
                        hasSubscriptDigits = true
                    }

                    elementCount += inner.elementCount
                    realElementCount += inner.realElementCount
                    hasGroupings = true
                    hasSubscriptDigits = hasSubscriptDigits || inner.hasSubscriptDigits
                    allPeriodic = allPeriodic && inner.allElementsArePeriodic
                } else if ch.isUppercase && ch.isASCII {
                    var symbol = String(ch)
                    index = body.index(after: index)
                    if index < body.endIndex, body[index].isLowercase, body[index].isASCII {
                        symbol.append(body[index])
                        index = body.index(after: index)
                    }

                    let isPeriodic = PeriodicTable.elements.contains(symbol)
                    if mode == .strictElements && !isPeriodic {
                        return nil
                    }

                    var digits = ""
                    while index < body.endIndex, body[index].isNumber {
                        digits.append(body[index])
                        index = body.index(after: index)
                    }

                    out.append(symbol)
                    if !digits.isEmpty {
                        out.append(UnicodeScriptMap.toSubscriptDigits(digits))
                        hasSubscriptDigits = true
                    }

                    elementCount += 1
                    if isPeriodic { realElementCount += 1 }
                    allPeriodic = allPeriodic && isPeriodic
                } else {
                    // Invalid character inside chemical formula
                    return nil
                }
            }

            if closingChar == nil && index != body.endIndex {
                return nil
            }
            guard elementCount > 0 else { return nil }

            return ParseResult(
                formatted: out,
                elementCount: elementCount,
                realElementCount: realElementCount,
                hasGroupings: hasGroupings,
                hasSubscriptDigits: hasSubscriptDigits,
                allElementsArePeriodic: allPeriodic
            )
        }

        return parseSegment(stopAt: nil)
    }
}
