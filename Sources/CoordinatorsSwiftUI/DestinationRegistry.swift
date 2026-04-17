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

    private var builders: [ObjectIdentifier: Builder] = [:]

    public init() {}

    public func register<D: NavigationDestination, V: View>(
        _ destinationType: D.Type,
        @ViewBuilder view: @escaping (D) -> V
    ) {
        let key = ObjectIdentifier(destinationType)
        if builders[key] != nil {
            assertionFailure("Duplicate registration for destination type \(destinationType)")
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

    /// Test-only reset. Available only in DEBUG to keep production callers
    /// from accidentally clearing registrations.
    #if DEBUG
    internal func reset() {
        builders.removeAll()
    }
    #endif
}
