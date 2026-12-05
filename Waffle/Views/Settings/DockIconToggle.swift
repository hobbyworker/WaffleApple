//
//  DockIconToggle.swift
//  Waffle — Views / Settings
//
//  A menu-bar (accessory) app by default; this opts into a Dock icon and app menu.
//  The kept choice changes, then the activation policy follows it live; the app applies the
//  kept choice again at launch.
//

import Presentation
import SwiftUI

struct DockIconToggle: View {
    @Bindable var interface: InterfaceSettingsViewModel

    var body: some View {
        // The view model keeps the choice and shows or hides the Dock icon at once.
        Toggle("Show icon in Dock", isOn: $interface.showsDockIcon)
    }
}
