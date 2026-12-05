//
//  FailureFeedback.swift
//  WaffleKit — Presentation
//
//  How the screens say no. Presentation decides WHEN — a placement that didn't happen, a panel
//  with no screen to stand for; the screens decide HOW.
//

@MainActor
public protocol FailureFeedback: AnyObject {
    /// Something asked for didn't happen.
    func sayNo()
}
