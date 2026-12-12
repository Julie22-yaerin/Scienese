import AppKit
import ScieneseCore
import SwiftUI

@MainActor
final class SuggestionHUDController {
    static let shared = SuggestionHUDController()

    private var panel: NSPanel?

    private init() {}

    func show(memo: FormulaMemo, typedPrefix: String) {
        let view = SuggestionHUDView(memo: memo, typedPrefix: typedPrefix)
        let hosting = NSHostingView(rootView: view)
        let fittingSize = hosting.fittingSize

        let panel = ensurePanel()
        panel.contentView = hosting
        panel.setContentSize(fittingSize)

        if let screen = NSScreen.main ?? NSScreen.screens.first {
            let visible = screen.visibleFrame
            let x = visible.midX - fittingSize.width / 2
            let y = visible.minY + 48
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        }

        panel.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }

    private func ensurePanel() -> NSPanel {
        if let existing = panel {
            return existing
        }

        let created = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 48),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        created.isOpaque = false
        created.backgroundColor = .clear
        created.hasShadow = true
        created.level = .floating
        created.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        created.ignoresMouseEvents = true
        created.hidesOnDeactivate = false
        self.panel = created
        return created
    }
}

private struct SuggestionHUDView: View {
    let memo: FormulaMemo
    let typedPrefix: String

    var body: some View {
        HStack(spacing: 10) {
            Text("⇥ Tab")
                .font(.caption.weight(.bold))
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            Text(memo.formula)
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(.primary)

            Divider()
                .frame(height: 16)

            VStack(alignment: .leading, spacing: 1) {
                Text(memo.title)
                    .font(.caption.weight(.medium))
                Text("\(memo.subject.rawValue) • matched '\(typedPrefix)'")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary.opacity(0.12), lineWidth: 1)
        )
    }
}
