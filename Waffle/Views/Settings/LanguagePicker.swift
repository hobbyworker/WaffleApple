//
//  LanguagePicker.swift
//  Waffle — Views / Settings
//
//  In-app UI language. The choice is kept apart from the languages the next launch uses; a change
//  sets those and offers a relaunch, since they are read once, at launch.
//

import AppKit
import Presentation
import SwiftUI

struct LanguagePicker: View {
    let interface: InterfaceSettingsViewModel
    let appName: String

    var body: some View {
        Picker("Language", selection: Binding(get: { interface.languageChoice }, set: choose)) {
            Text("Follow System").tag(UILanguage.system)
            ForEach(UILanguage.codes, id: \.self) { code in
                Text(verbatim: UILanguage.name(of: code)).tag(code)
            }
        }
    }

    /// The view model keeps the choice and says whether to offer a relaunch; this only asks.
    private func choose(_ code: String) {
        guard interface.chooseLanguage(code) else { return }
        // Async so the picker's render cycle ends before the alert blocks it.
        DispatchQueue.main.async { promptRelaunch() }
    }

    private func promptRelaunch() {
        let alert = NSAlert()
        alert.messageText = String(localized: "Language Changed")
        alert.informativeText = String(localized: "\(appName) needs to relaunch to apply the change.")
        alert.addButton(withTitle: String(localized: "Relaunch Now"))
        alert.addButton(withTitle: String(localized: "Later"))

        guard alert.runModal() == .alertFirstButtonReturn else { return }
        Task {
            guard await !interface.relaunch() else { return }
            let failed = NSAlert()
            failed.messageText = RelaunchFailureWords.title(appName: appName)
            failed.informativeText = RelaunchFailureWords.message(appName: appName)
            failed.runModal()
        }
    }
}
