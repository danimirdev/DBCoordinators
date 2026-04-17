//
//  SwiftUINavigationContext.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import SwiftUI

/// Navigation façade a coordinator uses to mutate a `NavigationState`.
///
/// Note: does **not** conform to the Core `NavigationContext` protocol because
/// that protocol uses `push(_: AnyObject)` — SwiftUI views are value types, so
/// a typed-destination API is preferred. Coordinator *decision logic* (event
/// sinks, `BaseCoordinator.finish`, children) remains unchanged — only the
/// presentation-layer API differs (FR-003, plan §"Summary").
@MainActor
public final class SwiftUINavigationContext {

    public let state: NavigationState
    public let registry: DestinationRegistry

    public init(state: NavigationState, registry: DestinationRegistry) {
        self.state = state
        self.registry = registry
    }

    // MARK: - Stack navigation (FR-004)

    public func push<D: NavigationDestination>(_ destination: D) {
        state.appendPath(AnyNavigationDestination(destination))
    }

    public func pop() {
        state.popLast()
    }

    public func popToRoot() {
        state.clearPath()
    }

    /// Atomically replaces the stack contents so SwiftUI animates a single
    /// transition (FR-011, SC-006).
    public func replacePath(_ destinations: [any NavigationDestination]) {
        state.setPath(destinations.map { AnyNavigationDestination($0) })
    }

    // MARK: - Modal presentation (FR-005, FR-013)

    /// Presents a modal. Returns `.failure(.alreadyPresented)` when another
    /// modal is already active — the reject rule (clarification Q1).
    @discardableResult
    public func present(_ request: ModalRequest) -> Result<Void, ModalPresentationError> {
        state.setActiveModal(request)
    }

    /// Dismisses the active modal (if any) and fires its `onDismiss` callback.
    public func dismissModal() {
        guard let previous = state.clearActiveModal() else { return }
        previous.onDismiss?()
    }

    // MARK: - Child coordinator composition (FR-007, FR-008)

    /// Retains a child coordinator for the duration of its flow.
    public func addChild(_ child: AnyObject) {
        state.addChild(child)
    }

    /// Releases a child coordinator previously added via `addChild(_:)`.
    public func removeChild(_ child: AnyObject) {
        state.removeChild(child)
    }
}
