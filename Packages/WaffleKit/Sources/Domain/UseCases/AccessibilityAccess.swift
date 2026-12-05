//
//  AccessibilityAccess.swift
//  WaffleKit — Domain / UseCases
//
//  The Accessibility permission — what moving other apps' windows takes. macOS says nothing when
//  it is granted or taken away, so it is asked again whenever that may have happened.
//

@MainActor
public final class AccessibilityAccess {
    private let permission: AccessibilityPermissionGateway

    public init(permission: AccessibilityPermissionGateway) {
        self.permission = permission
    }

    public func isTrusted() -> Bool {
        permission.isTrusted()
    }

    /// The place in System Settings where it is granted.
    public func openSystemSettings() {
        permission.openSystemSettings()
    }

    /// Calls `mayHaveChanged` whenever the grant may have changed — each time the app comes
    /// forward, as it does on the way back from System Settings.
    public func watchForChanges(_ mayHaveChanged: @escaping @MainActor () -> Void) {
        permission.watchForChanges(mayHaveChanged)
    }
}
