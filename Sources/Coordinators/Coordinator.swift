//
//  Coordinator.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 13/4/26.
//

import Combine

/// Protocol defining a coordinator that manages a navigation flow.
///
/// Refines `AnyCoordinator` with a typed `Result` emitted when the flow
/// completes. Concrete coordinators should subclass `BaseCoordinator<Result>`
/// rather than adopting this protocol directly.
public protocol Coordinator: AnyCoordinator {
    associatedtype Result

    /// Publisher that emits the coordinator's result when it finishes.
    var onFinish: PassthroughSubject<Result, Never> { get }
}
