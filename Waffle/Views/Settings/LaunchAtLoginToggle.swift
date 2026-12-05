//
//  LaunchAtLoginToggle.swift
//  Waffle — Views / Settings
//
//  Login-item toggle. The system is the source of truth, not a stored setting: a refused
//  change snaps the toggle back to what it holds (`AppSettingsViewModel`).
//

import Presentation
import SwiftUI

struct LaunchAtLoginToggle: View {
    let settings: AppSettingsViewModel

    @State private var isEnabled: Bool

    init(settings: AppSettingsViewModel) {
        self.settings = settings
        _isEnabled = State(initialValue: settings.launchesAtLogin)
    }

    var body: some View {
        Toggle("Launch at login", isOn: $isEnabled)
            .onChange(of: isEnabled) { _, newValue in
                if !settings.setLaunchesAtLogin(newValue) {
                    isEnabled = settings.launchesAtLogin
                }
            }
    }
}
