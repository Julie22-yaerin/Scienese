import Foundation

public enum UnicodeScriptMap {
    public static let subscriptMap: [Character: Character] = [
        "0": "\u{2080}", // ₀
        "1": "\u{2081}", // ₁
        "2": "\u{2082}", // ₂
        "3": "\u{2083}", // ₃
        "4": "\u{2084}", // ₄
        "5": "\u{2085}", // ₅
        "6": "\u{2086}", // ₆
        "7": "\u{2087}", // ₇
        "8": "\u{2088}", // ₈
        "9": "\u{2089}", // ₉
        "+": "\u{208A}", // ₊
        "-": "\u{208B}", // ₋
        "=": "\u{208C}", // ₌
        "(": "\u{208D}", // ₍
        ")": "\u{208E}", // ₎
        "a": "\u{2090}", // ₐ
        "e": "\u{2091}", // ₑ
        "o": "\u{2092}", // ₒ
        "x": "\u{2093}", // ₓ
        "h": "\u{2095}", // ₕ
        "k": "\u{2096}", // ₖ
        "l": "\u{2097}", // ₗ
        "m": "\u{2098}", // ₘ
        "n": "\u{2099}", // ₙ
        "p": "\u{209A}", // ₚ
        "s": "\u{209B}", // ₛ
        "t": "\u{209C}", // ₜ
        "i": "\u{1D62}", // ᵢ
        "r": "\u{1D63}", // ᵣ
        "u": "\u{1D64}", // ᵤ
        "v": "\u{1D65}", // ᵥ
        "j": "\u{2C7C}"  // ⱼ
    ]

    public static let superscriptMap: [Character: Character] = [
        "0": "\u{2070}", // ⁰
        "1": "\u{00B9}", // ¹
        "2": "\u{00B2}", // ²
        "3": "\u{00B3}", // ³
        "4": "\u{2074}", // ⁴
        "5": "\u{2075}", // ⁵
        "6": "\u{2076}", // ⁶
        "7": "\u{2077}", // ⁷
        "8": "\u{2078}", // ⁸
        "9": "\u{2079}", // ⁹
        "+": "\u{207A}", // ⁺
        "-": "\u{207B}", // ⁻
        "=": "\u{207C}", // ⁼
        "(": "\u{207D}", // ⁽
        ")": "\u{207E}", // ⁾
        "n": "\u{207F}", // ⁿ
        "i": "\u{2071}", // ⁱ
        "o": "\u{1D52}"  // ᵒ
    ]

    public static func toSubscript(_ text: String) -> String? {
        var result = ""
        for ch in text {
            guard let mapped = subscriptMap[ch] else { return nil }
            result.append(mapped)
        }
        return result
    }

    public static func toSubscriptDigits(_ digits: String) -> String {
        String(digits.map { subscriptMap[$0] ?? $0 })
    }

    public static func toSuperscript(_ text: String) -> String? {
        var result = ""
        for ch in text {
            guard let mapped = superscriptMap[ch] else { return nil }
            result.append(mapped)
        }
        return result
    }

    public static func toSuperscriptDigits(_ text: String) -> String {
        String(text.map { superscriptMap[$0] ?? $0 })
    }
}
