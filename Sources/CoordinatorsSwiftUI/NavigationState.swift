//
//  NavigationState.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import Foundation
import Observation

/// Observable source of truth for a coordinator-driven SwiftUI flow.
///
/// Tests read the public `path`, `activeModal`, and `children` properties
/// directly — no `NavigationHost` needs to be rendered (FR-010, SC-003).
/// Mutations live on the internal API consumed by `SwiftUINavigationContext`
/// and `NavigationHost` so the public surface stays read-only.
@MainActor
@Observable
public final class NavigationState {

    public let rootDestination: AnyNavigationDestination
    public private(set) var path: [AnyNavigationDestination] = []
    public private(set) var activeModal: ModalRequest?
    public private(set) var children: [AnyObject] = []

    /// Claimed by the first `NavigationHost` that mounts this state. Enforces
    /// the duplicate-mount rejection rule (FR-017).
    @ObservationIgnored
    internal var mountToken: UUID?

    public init<D: NavigationDestination>(root: D) {
        self.rootDestination = AnyNavigationDestination(root)
    }

    // MARK: - Internal Mutators (called by SwiftUINavigationContext / NavigationHost)

    internal func setPath(_ newPath: [AnyNavigationDestination]) {
        path = newPath
    }

    internal func appendPath(_ destination: AnyNavigationDestination) {
        path.append(destination)
    }

    internal func popLast() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    internal func clearPath() {
        path.removeAll()
    }

    @discardableResult
    internal func setActiveModal(_ request: ModalRequest) -> Result<Void, ModalPresentationError> {
        guard activeModal == nil else {
            return .failure(.alreadyPresented)
        }
        activeModal = request
        return .success(())
    }

    internal func clearActiveModal() -> ModalRequest? {
        let previous = activeModal
        activeModal = nil
        return previous
    }

    internal func addChild(_ coordinator: AnyObject) {
        children.append(coordinator)
    }

    internal func removeChild(_ coordinator: AnyObject) {
        children.removeAll { $0 === coordinator }
    }
}
