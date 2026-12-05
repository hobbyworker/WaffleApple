//
//  LayoutRunner.swift
//  WaffleKit — Presentation
//
//  Runs a layout shortcut — global hotkey or a key in the panel — after the permission check.
//

import Domain

@MainActor
public final class LayoutRunner {
    private let applyLayout: ApplyLayoutShortcutUseCase
    private let accessibility: AccessibilityMonitor
    private let feedback: FailureFeedback
    /// Where each run is written. Set by the composition root.
    public var developerLog: DeveloperLogWriter?

    public init(applyLayout: ApplyLayoutShortcutUseCase, accessibility: AccessibilityMonitor, feedback: FailureFeedback) {
        self.applyLayout = applyLayout
        self.accessibility = accessibility
        self.feedback = feedback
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
        case .placed: break
        case .noWindow, .failed: feedback.sayNo()
        }
    }
}
