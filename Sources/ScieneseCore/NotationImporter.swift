import Foundation

public enum NotationImportError: LocalizedError {
    case emptyInput
    case unrecognizedFormat

    public var errorDescription: String? {
        switch self {
        case .emptyInput:
            return "The imported content is empty."
        case .unrecognizedFormat:
            return "Could not parse any notation rules. Use JSON, CSV (trigger,replacement), or lines like 'trigger -> replacement'."
        }
    }
}

public enum NotationImporter {
    public static func parse(text: String) throws -> [NotationRule] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw NotationImportError.emptyInput }

        if trimmed.hasPrefix("{") || trimmed.hasPrefix("[") {
            if let jsonRules = try? parseJSON(Data(trimmed.utf8)), !jsonRules.isEmpty {
                return jsonRules
            }
        }

        let lineRules = parseLineBased(trimmed)
        if !lineRules.isEmpty {
            return lineRules
        }

        throw NotationImportError.unrecognizedFormat
    }

    public static func parse(data: Data) throws -> [NotationRule] {
        if let jsonRules = try? parseJSON(data), !jsonRules.isEmpty {
            return jsonRules
        }
        if let string = String(data: data, encoding: .utf8) {
            return try parse(text: string)
        }
        throw NotationImportError.unrecognizedFormat
    }

    public static func exportJSON(rules: [NotationRule], packName: String = "Scienese Export") throws -> Data {
        let pack = NotationPack(
            name: packName,
            summary: "Exported chemical notation rules",
            author: "Scienese User",
            rules: rules
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(pack)
    }

    private static func parseJSON(_ data: Data) throws -> [NotationRule] {
        let decoder = JSONDecoder()
        if let pack = try? decoder.decode(NotationPack.self, from: data) {
            return pack.rules.map { rule in
                var copy = rule
                copy.isBuiltIn = false
                return copy
            }
        }
        if let rules = try? decoder.decode([NotationRule].self, from: data) {
            return rules.map { rule in
                var copy = rule
                copy.isBuiltIn = false
                return copy
            }
        }
        if let dict = try? decoder.decode([String: String].self, from: data) {
            return dict.keys.sorted().compactMap { key in
                let trigger = key.trimmingCharacters(in: .whitespaces)
                let replacement = dict[key]?.trimmingCharacters(in: .whitespaces) ?? ""
                guard !trigger.isEmpty, !replacement.isEmpty else { return nil }
                return NotationRule(trigger: trigger, replacement: replacement, category: .custom)
            }
        }
        throw NotationImportError.unrecognizedFormat
    }

    private static func parseLineBased(_ text: String) -> [NotationRule] {
        var rules: [NotationRule] = []
        let lines = text.components(separatedBy: .newlines)

        for (index, rawLine) in lines.enumerated() {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") || line.hasPrefix("//") {
                continue
            }

            // Skip CSV header row if present
            if index == 0 && line.lowercased().hasPrefix("trigger,") {
                continue
            }

            if let rule = parseArrowOrAssignmentLine(line) {
                rules.append(rule)
                continue
            }

            if let csvRule = parseCSVLine(line) {
                rules.append(csvRule)
            }
        }

        return rules
    }

    private static func parseArrowOrAssignmentLine(_ line: String) -> NotationRule? {
        let delimiters = [" => ", " -> ", "\t", " = "]
        for delimiter in delimiters {
            if let range = line.range(of: delimiter) {
                let trigger = String(line[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                let rest = String(line[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                guard !trigger.isEmpty, !rest.isEmpty else { return nil }

                // Optional inline comment after `#`
                let parts = rest.components(separatedBy: " # ")
                let replacement = parts[0].trimmingCharacters(in: .whitespaces)
                let description = parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespaces) : "Imported rule"
                guard !replacement.isEmpty else { return nil }

                return NotationRule(
                    trigger: trigger,
                    replacement: replacement,
                    category: .custom,
                    description: description
                )
            }
        }
        return nil
    }

    private static func parseCSVLine(_ line: String) -> NotationRule? {
        let fields = splitCSVFields(line)
        guard fields.count >= 2 else { return nil }
        let trigger = fields[0].trimmingCharacters(in: .whitespaces)
        let replacement = fields[1].trimmingCharacters(in: .whitespaces)
        guard !trigger.isEmpty, !replacement.isEmpty else { return nil }

        let category: NotationCategory
        if fields.count >= 3, let parsedCat = NotationCategory(rawValue: fields[2].trimmingCharacters(in: .whitespaces)) {
            category = parsedCat
        } else {
            category = .custom
        }

        let description = fields.count >= 4 ? fields[3].trimmingCharacters(in: .whitespaces) : "Imported CSV rule"
        return NotationRule(
            trigger: trigger,
            replacement: replacement,
            category: category,
            description: description
        )
    }

    private static func splitCSVFields(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false

        for ch in line {
            if ch == "\"" {
                inQuotes.toggle()
            } else if ch == "," && !inQuotes {
                result.append(current)
                current = ""
            } else {
                current.append(ch)
            }
        }
        result.append(current)
        return result
    }
}
