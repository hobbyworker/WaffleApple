//
//  SystemBeep.swift
//  Waffle — Views
//
//  How the app says no: the system's alert sound, as any Mac app does.
//

import AppKit
import Presentation

final class SystemBeep: FailureFeedback {
    func sayNo() {
        NSSound.beep()
    }
}
