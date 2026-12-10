//
//  LayoutRunner.swift
//  WaffleKit — Presentation
//
//  Runs a layout shortcut — global hotkey or a key in the panel — after the permission check, and
//  tells of the window it placed.
//

import Domain

@MainActor
public final class LayoutRunner {
    private let applyLayout: ApplyLayoutShortcutUseCase
    private let accessibility: AccessibilityMonitor
    private let feedback: FailureFeedback
    private let placements: PlacementNotice
    /// Where each run is written. Set by the composition root.
    public var developerLog: DeveloperLogWriter?

    public init(applyLayout: ApplyLayoutShortcutUseCase, accessibility: AccessibilityMonitor, feedback: FailureFeedback,
                placements: PlacementNotice) {
        self.applyLayout = applyLayout
        self.accessibility = accessibility
        self.feedback = feedback
        self.placements = placements
    }

    func run(_ layout: LayoutShortcut) {
        accessibility.refresh()
        guard accessibility.isTrusted else {
            accessibility.presentPermissionWindow()
            return
        }
        let report = applyLayout.execute(layout)
        developerLog? { [.placement(.layoutShortcut, report)] }
        switch report.outcome {
        case .placed: placements.placed()
        case .noWindow, .failed: feedback.sayNo()
        }
    }
}
