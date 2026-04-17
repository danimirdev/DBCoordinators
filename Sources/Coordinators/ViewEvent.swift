//
//  ViewEvent.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

/// Wrapper enum distinguishing screen lifecycle events from user interaction events.
public enum ViewEvent<UIInteractionEvent: Sendable>: Sendable {
    /// A screen lifecycle event (load, appear).
    case screen(ScreenEvent)
    /// A user interaction event from the view layer.
    case interaction(UIInteractionEvent)
}
