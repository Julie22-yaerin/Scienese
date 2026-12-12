import Foundation

public enum SubjectArea: String, Codable, CaseIterable, Identifiable, Sendable {
    case chemistry = "Chemistry"
    case math = "Math"
    case physics = "Physics"
    case general = "General"

    public var id: String { rawValue }

    public var systemImage: String {
        switch self {
        case .chemistry: return "flask"
        case .math: return "function"
        case .physics: return "atom"
        case .general: return "sparkles"
        }
    }
}

public enum NotationCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case equilibrium = "Equilibrium & Arrows"
    case ions = "Ions & Charges"
    case thermodynamics = "Energy & Phase"
    case math = "Math & Calculus"
    case physics = "Physics & Units"
    case greek = "Greek & Constants"
    case custom = "Custom"

    public var id: String { rawValue }

    public var subject: SubjectArea {
        switch self {
        case .equilibrium, .ions, .thermodynamics: return .chemistry
        case .math: return .math
        case .physics: return .physics
        case .greek, .custom: return .general
        }
    }

    public var systemImage: String {
        switch self {
        case .equilibrium: return "arrow.left.arrow.right"
        case .ions: return "bolt.circle"
        case .thermodynamics: return "flame"
        case .math: return "function"
        case .physics: return "atom"
        case .greek: return "textformat.abc"
        case .custom: return "star"
        }
    }
}

public struct NotationRule: Identifiable, Codable, Equatable, Hashable, Sendable {
    public var id: UUID
    public var trigger: String
    public var replacement: String
    public var category: NotationCategory
    public var description: String
    public var isEnabled: Bool
    public var caseSensitive: Bool
    public var isBuiltIn: Bool

    public init(
        id: UUID = UUID(),
        trigger: String,
        replacement: String,
        category: NotationCategory = .custom,
        description: String = "",
        isEnabled: Bool = true,
        caseSensitive: Bool = true,
        isBuiltIn: Bool = false
    ) {
        self.id = id
        self.trigger = trigger
        self.replacement = replacement
        self.category = category
        self.description = description
        self.isEnabled = isEnabled
        self.caseSensitive = caseSensitive
        self.isBuiltIn = isBuiltIn
    }
}

public struct FormulaMemo: Identifiable, Codable, Equatable, Hashable, Sendable {
    public var id: UUID
    public var trigger: String
    public var formula: String
    public var title: String
    public var subject: SubjectArea
    public var notes: String
    public var isEnabled: Bool
    public var isBuiltIn: Bool

    public init(
        id: UUID = UUID(),
        trigger: String,
        formula: String,
        title: String,
        subject: SubjectArea,
        notes: String = "",
        isEnabled: Bool = true,
        isBuiltIn: Bool = false
    ) {
        self.id = id
        self.trigger = trigger
        self.formula = formula
        self.title = title
        self.subject = subject
        self.notes = notes
        self.isEnabled = isEnabled
        self.isBuiltIn = isBuiltIn
    }
}

public struct NotationPack: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var name: String
    public var summary: String
    public var subject: SubjectArea
    public var author: String
    public var rules: [NotationRule]

    public init(
        id: UUID = UUID(),
        name: String,
        summary: String,
        subject: SubjectArea = .general,
        author: String = "Scienese",
        rules: [NotationRule]
    ) {
        self.id = id
        self.name = name
        self.summary = summary
        self.subject = subject
        self.author = author
        self.rules = rules
    }
}

public enum FormulaMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case smartGeneral = "Smart General (A2SO4 → A₂SO₄)"
    case strictElements = "Strict IUPAC Elements Only"

    public var id: String { rawValue }
}

public struct AppSettings: Codable, Equatable, Sendable {
    public var isEnabled: Bool
    public var autoFormatFormulas: Bool
    public var enableFormulaSuggestions: Bool
    public var formulaMode: FormulaMode
    public var triggerOnSpace: Bool
    public var triggerOnReturn: Bool
    public var triggerOnTab: Bool
    public var undoOnImmediateBackspace: Bool
    public var useClipboardFallback: Bool
    public var excludedBundleIDs: [String]

    public init(
        isEnabled: Bool = true,
        autoFormatFormulas: Bool = true,
        enableFormulaSuggestions: Bool = true,
        formulaMode: FormulaMode = .smartGeneral,
        triggerOnSpace: Bool = true,
        triggerOnReturn: Bool = false,
        triggerOnTab: Bool = false,
        undoOnImmediateBackspace: Bool = true,
        useClipboardFallback: Bool = false,
        excludedBundleIDs: [String] = AppSettings.defaultExcludedBundleIDs
    ) {
        self.isEnabled = isEnabled
        self.autoFormatFormulas = autoFormatFormulas
        self.enableFormulaSuggestions = enableFormulaSuggestions
        self.formulaMode = formulaMode
        self.triggerOnSpace = triggerOnSpace
        self.triggerOnReturn = triggerOnReturn
        self.triggerOnTab = triggerOnTab
        self.undoOnImmediateBackspace = undoOnImmediateBackspace
        self.useClipboardFallback = useClipboardFallback
        self.excludedBundleIDs = excludedBundleIDs
    }

    public static let defaultExcludedBundleIDs: [String] = [
        "com.apple.Terminal",
        "com.googlecode.iterm2",
        "com.microsoft.VSCode",
        "com.apple.dt.Xcode",
        "com.jetbrains.intellij"
    ]
}

public struct ConversionEvent: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var timestamp: Date
    public var sourceText: String
    public var outputText: String
    public var sourceKind: String
    public var appName: String

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        sourceText: String,
        outputText: String,
        sourceKind: String,
        appName: String = "System"
    ) {
        self.id = id
        self.timestamp = timestamp
        self.sourceText = sourceText
        self.outputText = outputText
        self.sourceKind = sourceKind
        self.appName = appName
    }
}

public struct ExpansionMatch: Equatable, Sendable {
    public var original: String
    public var replacement: String
    public var sourceKind: String

    public init(original: String, replacement: String, sourceKind: String) {
        self.original = original
        self.replacement = replacement
        self.sourceKind = sourceKind
    }
}
