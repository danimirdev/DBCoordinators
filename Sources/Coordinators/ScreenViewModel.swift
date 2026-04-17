//
//  ScreenViewModel.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

/// Protocol for the logic layer of a screen.
///
/// - `ViewModelEvent` corresponds to the parent `ScreenModule`'s `Event` type.
///   The ViewModel emits navigation-relevant events via the module's `onEventSubject`.
/// - `UIInteractionEvent` represents user interactions received from the view.
public protocol ScreenViewModel {

    associatedtype ViewModelEvent

    associatedtype UIInteractionEvent: Sendable

    func onViewEvent(_ event: ViewEvent<UIInteractionEvent>) async
}
