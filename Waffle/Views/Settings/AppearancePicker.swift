//
//  AppearancePicker.swift
//  Waffle — Views / Settings
//
//  Light/Dark/System for the app's own windows. Switching is live, no relaunch.
//

import AppKit
import Presentation
import SwiftUI

extension AppearanceMode {
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }

    /// `.preferredColorScheme` only reaches SwiftUI scenes; AppKit-owned windows
    /// (the grid panel, the permission window) need this instead.
    var nsAppearance: NSAppearance? {
        switch self {
        case .system: return nil
        case .light:  return NSAppearance(named: .aqua)
        case .dark:   return NSAppearance(named: .darkAqua)
        }
    }
}

struct AppearancePicker: View {
    @Bindable var interface: InterfaceSettingsViewModel

    var body: some View {
        Picker("Appearance", selection: $interface.appearance) {
            Text("Follow System").tag(AppearanceMode.system)
            Text("Light").tag(AppearanceMode.light)
            Text("Dark").tag(AppearanceMode.dark)
        }
    }
}
