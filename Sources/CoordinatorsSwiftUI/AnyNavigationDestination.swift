//
//  AnyNavigationDestination.swift
//  CoordinatorsSwiftUI
//
//  Created by Danimir Bermudez Villasmil on 14/4/26.
//

/// Type-erasing wrapper around a `NavigationDestination`.
///
/// Used internally by `NavigationState.path` to hold a heterogeneous stack of
/// destinations while preserving `Hashable` identity. Exposed publicly so tests
/// can inspect stack contents.
public struct AnyNavigationDestination: Hashable, Sendable {

    public let base: any NavigationDestination

    private let equals: @Sendable (any NavigationDestination) -> Bool
    private let hash: @Sendable (inout Hasher) -> Void
    private let typeIdentifier: ObjectIdentifier

    public init<D: NavigationDestination>(_ base: D) {
        self.base = base
        self.typeIdentifier = ObjectIdentifier(D.self)
        self.equals = { other in
            guard let typed = other as? D else { return false }
            return typed == base
        }
        self.hash = { hasher in
            base.hash(into: &hasher)
        }
    }

    public static func == (lhs: AnyNavigationDestination, rhs: AnyNavigationDestination) -> Bool {
        lhs.typeIdentifier == rhs.typeIdentifier && lhs.equals(rhs.base)
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(typeIdentifier)
        hash(&hasher)
    }
}
