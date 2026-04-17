//
//  ScreenEvent.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

/// Screen lifecycle events representing key moments in a screen's display cycle.
public enum ScreenEvent: Sendable {
    /// The screen has loaded (equivalent to viewDidLoad).
    case onLoad
    /// The screen has appeared (equivalent to viewDidAppear).
    case onAppear
}
