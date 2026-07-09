//
//  DestinationRegistry.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

import SwiftUI

/// Maps typed destinations to SwiftUI view builders.
///
/// Consumers register each `NavigationDestination` type with the view that
/// should render it. The registry is consulted by `NavigationHost` when
/// building the navigation stack (FR-012).
@MainActor
public final class DestinationRegistry {

    public typealias Builder = (any NavigationDestination) -> AnyView

    /// Policy applied when `register(_:view:)` is called for a type that
    /// already has a builder.
    public enum DuplicatePolicy: Sendable {
        /// `assertionFailure` in DEBUG, keep the existing builder in release.
        /// Default — preserves the historical behavior.
        case assert
        /// Silently replace the previous builder. Useful in tests that
        /// re-register destinations between runs.
        case overwrite
        /// Silently keep the existing builder.
        case ignore
    }

    private let duplicatePolicy: DuplicatePolicy
    private var builders: [ObjectIdentifier: Builder] = [:]

    public init(onDuplicate: DuplicatePolicy = .assert) {
        self.duplicatePolicy = onDuplicate
    }

    public func register<D: NavigationDestination, V: View>(
        _ destinationType: D.Type,
        @ViewBuilder view: @escaping (D) -> V
    ) {
        let key = ObjectIdentifier(destinationType)
        if builders[key] != nil {
            switch duplicatePolicy {
            case .assert:
                assertionFailure("Duplicate registration for destination type \(destinationType)")
                return
            case .ignore:
                return
            case .overwrite:
                break
            }
        }
        builders[key] = { destination in
            guard let typed = destination as? D else {
                return AnyView(EmptyView())
            }
            return AnyView(view(typed))
        }
    }

    /// Resolves the view for a destination. Returns `nil` if the destination
    /// type was never registered (caller decides fallback behavior).
    public func resolve(_ destination: any NavigationDestination) -> AnyView? {
        let key = ObjectIdentifier(type(of: destination))
        return builders[key]?(destination)
    }
}
