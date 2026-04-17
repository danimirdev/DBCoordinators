//
//  ScreenModule.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import Combine

/// Protocol representing a self-contained screen module that pairs
/// a displayable screen with a typed event stream.
///
/// The coordinator subscribes to `onEventSubject` to react to events
/// emitted by the screen (e.g., user actions, completion signals).
public protocol ScreenModule {

    associatedtype Event

    var screen: AnyObject { get }

    var onEventSubject: PassthroughSubject<Event, Never> { get }
}
