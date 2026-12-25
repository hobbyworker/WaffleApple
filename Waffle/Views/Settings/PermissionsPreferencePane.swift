//
//  PermissionsPreferencePane.swift
//  Waffle — Views / Settings
//
//  Settings ▸ Permissions. The grant is polled while the pane is on screen.
//

import Presentation
import SwiftUI

struct PermissionsPreferencePane: View {
    let accessibility: AccessibilityMonitor
    let appName: String

    var body: some View {
        Form {
            Section {
                if accessibility.isTrusted {
                    Label("\(AccessibilityPermission.name) permission granted", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                } else {
                    HStack {
                        Label("\(AccessibilityPermission.name) Permission Required", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        Spacer()
                        Button("Open Privacy Settings") { accessibility.requestAccess() }
                    }
                    Text(verbatim: AccessibilityPermission.howToAllow(appName: appName))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } header: {
                // Already localized — the name comes from the running macOS, not a key.
                Text(verbatim: AccessibilityPermission.name)
            } footer: {
                Text("\(appName) uses it only to read and change where windows are and how big they are.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .onAppear { accessibility.beginWatching() }
        .onDisappear { accessibility.endWatching() }
    }
}
